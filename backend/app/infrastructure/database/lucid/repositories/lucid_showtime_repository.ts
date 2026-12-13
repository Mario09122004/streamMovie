import { DateTime } from 'luxon'
import db from '@adonisjs/lucid/services/db'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { overlaps } from '#core/domain/services/booking_rules'
import Cinema from '#models/cinema'
import Room from '#models/room'
import Seat from '#models/seat'
import Showtime from '#models/showtime'
import Movie from '#models/movie'
import ReservationSeat from '#models/reservation_seat'
import type {
  CinemaEntity,
  RoomEntity,
  SeatType,
  ShowtimeEntity,
  ShowtimeSeatsEntity,
} from '#core/domain/entities/cinema_entity'
import type {
  CreateCinemaInput,
  CreateRoomInput,
  CreateShowtimeInput,
  ShowtimeFilterCriteria,
  ShowtimeRepositoryPort,
} from '#core/application/ports/repositories/showtime_repository_port'
import {
  toCinemaEntity,
  toRoomEntity,
  toSeatEntity,
  toShowtimeEntity,
} from '#infrastructure/database/lucid/repositories/lucid_booking_mappers'

export class LucidShowtimeRepository implements ShowtimeRepositoryPort {
  async listCinemas(): Promise<CinemaEntity[]> {
    const cinemas = await Cinema.query()
      .where('isActive', true)
      .preload('rooms', (q) => q.orderBy('name', 'asc'))
      .orderBy('name', 'asc')
    return cinemas.map(toCinemaEntity)
  }

  async findCinemaById(cinemaId: number): Promise<CinemaEntity | null> {
    const cinema = await Cinema.query().where('id', cinemaId).preload('rooms').first()
    return cinema ? toCinemaEntity(cinema) : null
  }

  async createCinema(input: CreateCinemaInput): Promise<CinemaEntity> {
    const cinema = await Cinema.create({
      name: input.name,
      address: input.address,
      city: input.city,
      phone: input.phone ?? null,
      latitude: input.latitude ?? null,
      longitude: input.longitude ?? null,
      isActive: true,
    })
    return toCinemaEntity(cinema)
  }

  async createRoomWithSeats(input: CreateRoomInput): Promise<RoomEntity | null> {
    const cinema = await Cinema.find(input.cinemaId)
    if (!cinema) return null

    const seats: Array<{
      rowLabel: string
      seatNumber: number
      seatCode: string
      seatType: SeatType
    }> = []

    for (let r = 0; r < input.totalRows; r++) {
      const rowLabel = String.fromCharCode(65 + r)
      for (let num = 1; num <= input.seatsPerRow; num++) {
        const seatType: SeatType =
          input.roomType === 'vip' || r === input.totalRows - 1
            ? 'vip'
            : r === 0 && num <= 2
              ? 'accessible'
              : 'standard'
        seats.push({ rowLabel, seatNumber: num, seatCode: `${rowLabel}${num}`, seatType })
      }
    }

    // Sala y butacas juntas: un fallo no deja una sala sin asientos.
    const room = await db.transaction(async (trx) => {
      const created = await Room.create(input, { client: trx })
      await Seat.createMany(
        seats.map((seat) => ({ ...seat, roomId: created.id })),
        { client: trx }
      )
      return created
    })
    return toRoomEntity(room)
  }

  async listShowtimes(criteria: ShowtimeFilterCriteria): Promise<ShowtimeEntity[]> {
    const query = Showtime.query()
      .where('isActive', true)
      .preload('movie')
      .preload('room', (q) => q.preload('cinema'))
      .orderBy('startsAt', 'asc')

    if (criteria.movieId) query.where('movieId', criteria.movieId)
    if (criteria.cinemaId) {
      query.whereHas('room', (q) => q.where('cinemaId', criteria.cinemaId!))
    }
    if (criteria.date) {
      const start = DateTime.fromISO(criteria.date).startOf('day').toSQL()!
      const end = DateTime.fromISO(criteria.date).endOf('day').toSQL()!
      query.whereBetween('startsAt', [start, end])
    } else {
      query.where('startsAt', '>=', DateTime.now().minus({ hours: 2 }).toSQL()!)
    }

    const rows = await query
    return rows.map(toShowtimeEntity)
  }

  async findShowtimeWithSeats(showtimeId: number): Promise<ShowtimeSeatsEntity | null> {
    const showtime = await Showtime.query()
      .where('id', showtimeId)
      .preload('movie')
      .preload('room', (rq) =>
        rq.preload('cinema').preload('seats', (sq) => sq.orderBy('rowLabel', 'asc').orderBy('seatNumber', 'asc'))
      )
      .first()
    if (!showtime) return null

    const occupied = await ReservationSeat.query().where('showtimeId', showtime.id).select('seatId')
    const occupiedSet = new Set(occupied.map((row) => row.seatId))

    return {
      ...toShowtimeEntity(showtime),
      seats: showtime.room.seats.map((s) => toSeatEntity(s, occupiedSet.has(s.id))),
    }
  }

  async createShowtime(input: CreateShowtimeInput): Promise<ShowtimeEntity | null> {
    const [movie, room] = await Promise.all([Movie.find(input.movieId), Room.find(input.roomId)])
    if (!movie || !room) return null

    const startsAt = DateTime.fromISO(input.startsAt)
    const sqlFormat = 'yyyy-MM-dd HH:mm:ss'

    const showtime = await db.transaction(async (trx) => {
      // El bloqueo de la sala evita que dos altas simultáneas se solapen.
      await Room.query({ client: trx }).where('id', room.id).forUpdate().firstOrFail()

      // Margen de un día; el solape exacto se decide en `overlaps`.
      const nearby = await Showtime.query({ client: trx })
        .where('roomId', room.id)
        .where('isActive', true)
        .whereBetween('startsAt', [
          startsAt.minus({ days: 1 }).toFormat(sqlFormat),
          startsAt.plus({ days: 1 }).toFormat(sqlFormat),
        ])
        .preload('movie')
      const busy = nearby.some((other) =>
        overlaps(
          startsAt.toJSDate(),
          movie.durationMinutes,
          other.startsAt.toJSDate(),
          other.movie.durationMinutes
        )
      )
      if (busy) throw new ConflictError('La sala ya tiene una función en ese horario.')

      return Showtime.create(
        {
          movieId: movie.id,
          roomId: room.id,
          startsAt,
          language: input.language,
          format: input.format,
          price: input.price,
          isActive: true,
        },
        { client: trx }
      )
    })
    await showtime.load('movie')
    await showtime.load('room', (q) => q.preload('cinema'))
    return toShowtimeEntity(showtime)
  }
}
