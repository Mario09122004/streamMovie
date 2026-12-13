import { DateTime } from 'luxon'
import Cinema from '#models/cinema'
import Event from '#models/event'
import Movie from '#models/movie'
import Notification from '#models/notification'
import Room from '#models/room'
import Showtime from '#models/showtime'
import type { MovieEntity } from '#core/domain/entities/movie_entity'
import type { ShowtimeFormat, ShowtimeLanguage } from '#core/domain/entities/cinema_entity'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { overlaps } from '#core/domain/services/booking_rules'
import type { ShowtimeRepositoryPort } from '#core/application/ports/repositories/showtime_repository_port'
import type { EventRepositoryPort } from '#core/application/ports/repositories/event_repository_port'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'
import { CINEMA_SEED_CONFIGS } from '#infrastructure/bootstrap/fallback_seed_data'

const FORMAT_BY_ROOM: Record<string, ShowtimeFormat> = {
  'standard': '2D',
  'vip': 'VIP',
  'imax': 'IMAX',
  '3d': '3D',
}
const PRICE_BY_FORMAT: Record<ShowtimeFormat, number> = {
  '2D': 85,
  '3D': 115,
  'IMAX': 155,
  'VIP': 185,
}

export class OperationsSeeder {
  constructor(
    private readonly showtimes: ShowtimeRepositoryPort,
    private readonly events: EventRepositoryPort,
    private readonly social: SocialRepositoryPort
  ) {}

  async seedIfEmpty(movies: MovieEntity[], demoUserId: number | null): Promise<void> {
    const cinemaRow = await Cinema.query().count('* as total').first()
    if (Number(cinemaRow?.$extras.total ?? 0) > 0) return

    const rooms = await this.seedCinemasAndRooms()
    await this.seedShowtimes(movies, rooms)
    await this.seedEventsAndNotifications(movies, demoUserId)
  }

  async ensureDefaultEvents(): Promise<void> {
    const existing = await Event.query()
    const existingTypes = new Set(existing.map((e) => e.eventType))
    if (existingTypes.size >= 4) return

    const cinemas = await Cinema.query().orderBy('id', 'asc')
    if (cinemas.length === 0) return
    const movies = await Movie.query().orderBy('id', 'asc').limit(6)
    await this.createMissingCategoryEvents(cinemas, movies, existingTypes)
  }

  async ensureShowtimesForActiveMovies(windowDays = 5): Promise<number> {
    const cinemas = await Cinema.query().orderBy('id', 'asc')
    const preferredCinemaIds = cinemas
      .filter((c) => c.name.includes('Paseo Durango') || c.name.includes('Centro Histórico'))
      .map((c) => c.id)

    const roomQuery = Room.query().orderBy('id', 'asc')
    const allRooms = await roomQuery
    if (allRooms.length === 0) return 0
    // Las demás sucursales solo reciben lo que ya no cabe en las preferidas.
    const isPreferred = (room: Room) => preferredCinemaIds.includes(room.cinemaId)
    const preferred = allRooms.filter(isPreferred)
    const rooms = preferred.length > 0 ? preferred : allRooms
    const spare = preferred.length > 0 ? allRooms.filter((room) => !isPreferred(room)) : []

    const activeMovies = await Movie.query().where('status', 'now_playing').orderBy('id', 'asc')
    if (activeMovies.length === 0) return 0

    const now = DateTime.now()
    const todayStart = now.startOf('day')
    const nowCutoff = now.minus({ hours: 1 })
    const windowEnd = todayStart.plus({ days: windowDays })

    const existingRows = await Showtime.query()
      .where('isActive', true)
      .where('startsAt', '>=', todayStart.toSQL()!)
      .where('startsAt', '<', windowEnd.toSQL()!)
      .preload('movie')

    // Ocupación en memoria: sin ella, con las salas llenas se intentaría cada hueco en la BD.
    const busy = existingRows.map((row) => ({
      roomId: row.roomId,
      start: row.startsAt.toJSDate(),
      minutes: row.movie.durationMinutes,
    }))

    const slotsByMovieDay = new Map<string, Set<string>>()
    for (const row of existingRows) {
      if (!row.startsAt) continue
      const dateKey = row.startsAt.toISODate()
      if (!dateKey) continue
      if (dateKey === todayStart.toISODate() && row.startsAt < nowCutoff) continue
      const mapKey = `${row.movieId}_${dateKey}`
      const set = slotsByMovieDay.get(mapKey) ?? new Set<string>()
      set.add(row.startsAt.toFormat('HH:mm'))
      slotsByMovieDay.set(mapKey, set)
    }

    const slots = [
      { hour: 14, minute: 30 },
      { hour: 17, minute: 15 },
      { hour: 20, minute: 0 },
      { hour: 22, minute: 15 },
    ]
    let created = 0
    const targetPerDay = 2
    for (let dayOffset = 0; dayOffset < windowDays; dayOffset++) {
      const dayDate = todayStart.plus({ days: dayOffset })
      const dateKey = dayDate.toISODate()!
      // Primero una función por película y luego la segunda: las salas no alcanzan para todo.
      for (let target = 1; target <= targetPerDay; target++) {
        for (const [idx, movie] of activeMovies.entries()) {
          const mapKey = `${movie.id}_${dateKey}`
          const daySet = slotsByMovieDay.get(mapKey) ?? new Set<string>()
          if (daySet.size >= target) continue

          for (let s = 0; s < slots.length && daySet.size < target; s++) {
            const slot = slots[(idx + dayOffset + s) % slots.length]
            const startsAtDt = dayDate.set(slot)
            if (dayOffset === 0 && startsAtDt < nowCutoff) continue

            const slotKey = startsAtDt.toFormat('HH:mm')
            if (daySet.has(slotKey)) continue

            const showtime = {
              movieId: movie.id,
              startsAt: startsAtDt.toISO()!,
              language: (idx + dayOffset + s) % 2 === 0 ? ('SUB' as const) : ('DOB' as const),
            }
            const start = startsAtDt.toJSDate()
            const free = (room: Room) =>
              !busy.some(
                (b) =>
                  b.roomId === room.id && overlaps(start, movie.durationMinutes, b.start, b.minutes)
              )
            const roomId =
              (await this.scheduleInFreeRoom(rooms.filter(free), idx + dayOffset + s, showtime)) ??
              (await this.scheduleInFreeRoom(spare.filter(free), idx + dayOffset + s, showtime))
            if (roomId === null) continue
            busy.push({ roomId, start, minutes: movie.durationMinutes })
            daySet.add(slotKey)
            slotsByMovieDay.set(mapKey, daySet)
            created++
          }
        }
      }
    }
    return created
  }

  private async seedCinemasAndRooms() {
    const rooms: Array<{ id: number; cinemaId: number; roomType: string }> = []
    for (const config of CINEMA_SEED_CONFIGS) {
      const cinema = await this.showtimes.createCinema(config)
      for (const roomCfg of config.rooms) {
        const room = await this.showtimes.createRoomWithSeats({
          cinemaId: cinema.id,
          name: roomCfg.name,
          roomType: roomCfg.roomType,
          totalRows: 6,
          seatsPerRow: 8,
        })
        if (room) rooms.push({ id: room.id, cinemaId: cinema.id, roomType: room.roomType })
      }
    }
    return rooms
  }

  private async seedShowtimes(
    movies: MovieEntity[],
    rooms: Array<{ id: number; cinemaId: number; roomType: string }>
  ): Promise<void> {
    const nowPlaying = movies.filter((m) => m.status === 'now_playing')
    const slots = [
      { hour: 14, minute: 30 },
      { hour: 17, minute: 15 },
      { hour: 20, minute: 0 },
      { hour: 22, minute: 15 },
    ]
    for (let day = 0; day <= 3; day++) {
      const baseDay = DateTime.now().startOf('day').plus({ days: day })
      for (let i = 0; i < Math.min(nowPlaying.length, 6); i++) {
        const slot = slots[(i + day) % slots.length]
        await this.scheduleInFreeRoom(rooms, i + day, {
          movieId: nowPlaying[i].id,
          startsAt: baseDay.set(slot).toISO()!,
          language: i % 2 === 0 ? 'SUB' : 'DOB',
        })
      }
    }
  }

  /** Empieza por la sala sugerida y prueba las demás si está ocupada. */
  private async scheduleInFreeRoom(
    rooms: Array<{ id: number; roomType: string }>,
    preferred: number,
    showtime: { movieId: number; startsAt: string; language: ShowtimeLanguage }
  ): Promise<number | null> {
    for (let r = 0; r < rooms.length; r++) {
      const room = rooms[(preferred + r) % rooms.length]
      const format = FORMAT_BY_ROOM[room.roomType] ?? '2D'
      try {
        await this.showtimes.createShowtime({
          ...showtime,
          roomId: room.id,
          format,
          price: PRICE_BY_FORMAT[format],
        })
        return room.id
      } catch (error) {
        if (!(error instanceof ConflictError)) throw error
      }
    }
    return null
  }

  private async seedEventsAndNotifications(
    movies: MovieEntity[],
    demoUserId: number | null
  ): Promise<void> {
    const cinemas = await Cinema.query().orderBy('id', 'asc')
    const movieRows = await Movie.query().orderBy('id', 'asc').limit(6)
    await this.createMissingCategoryEvents(cinemas, movieRows, new Set())

    const firstMovie = movies.find((m) => m.status === 'now_playing') ?? movies[0]

    await Notification.createMany([
      {
        userId: null,
        title: 'Nueva cartelera disponible',
        message: `Ya puedes reservar asientos para ${firstMovie?.title ?? 'nuestros estrenos'}.`,
        type: 'release',
        relatedMovieId: firstMovie?.id ?? null,
        isRead: false,
      },
    ])

    if (demoUserId === null) return

    await Notification.create({
      userId: demoUserId,
      title: 'Bienvenido a CineHUB',
      message: 'Explora la cartelera, guarda favoritos y reserva tus boletos.',
      type: 'promo',
      relatedMovieId: null,
      isRead: false,
    })

    if (firstMovie) {
      await this.social.createReview(
        demoUserId,
        firstMovie.id,
        5,
        'Excelente fotografía, sonido envolvente y gran ritmo de principio a fin.'
      )
    }
  }

  private async createMissingCategoryEvents(
    cinemas: Cinema[],
    movies: Movie[],
    existingTypes: Set<string>
  ): Promise<void> {
    const paseoId = cinemas[0]?.id ?? null
    const centroId = cinemas[1]?.id ?? paseoId
    const fallbackImg = 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=1280&q=80'
    const bannerFor = (idx: number) => {
      const url = movies[idx % Math.max(movies.length, 1)]?.backdropUrl
      return url ? url.replace('/t/p/w500/', '/t/p/w1280/') : fallbackImg
    }

    const presets = [
      {
        title: 'Festival Internacional de Cine Fantástico y Sci-Fi',
        description:
          'Tres días de proyecciones IMAX, Q&A con invitados y cortometrajes premiados en Durango.',
        eventType: 'festival' as const,
        cinemaId: paseoId,
        movieId: movies[0]?.id ?? null,
        eventDate: DateTime.now().plus({ days: 5 }).set({ hour: 19, minute: 0 }).toISO()!,
        imageUrl: bannerFor(0),
        price: 220,
      },
      {
        title: 'Preestreno VIP de Medianoche',
        description:
          'Acceso anticipado 48 horas antes del estreno comercial con combo conmemorativo incluido.',
        eventType: 'premiere' as const,
        cinemaId: paseoId,
        movieId: movies[1]?.id ?? movies[0]?.id ?? null,
        eventDate: DateTime.now().plus({ days: 9 }).set({ hour: 23, minute: 30 }).toISO()!,
        imageUrl: bannerFor(1),
        price: 195,
      },
      {
        title: 'Maratón Nocturno de Trilogía Épica',
        description:
          'Más de 7 horas continuas de cine en pantalla gigante con barra libre de café y palomitas.',
        eventType: 'marathon' as const,
        cinemaId: centroId,
        movieId: movies[2]?.id ?? movies[0]?.id ?? null,
        eventDate: DateTime.now().plus({ days: 12 }).set({ hour: 21, minute: 0 }).toISO()!,
        imageUrl: bannerFor(2),
        price: 340,
      },
      {
        title: 'Noche de Cine Clásico en 35mm',
        description:
          'Proyección restaurada en sala histórica con charla introductoria de críticos locales.',
        eventType: 'special' as const,
        cinemaId: centroId,
        movieId: movies[3]?.id ?? movies[0]?.id ?? null,
        eventDate: DateTime.now().plus({ days: 15 }).set({ hour: 18, minute: 30 }).toISO()!,
        imageUrl: bannerFor(3),
        price: 150,
      },
    ]

    for (const preset of presets) {
      if (existingTypes.has(preset.eventType)) continue
      await this.events.create({ ...preset, isActive: true })
    }
  }
}
