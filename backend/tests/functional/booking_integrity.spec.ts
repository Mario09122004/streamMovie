// En las pruebas, leer directo de un await es más claro.
/* eslint-disable @unicorn/no-await-expression-member */
import { test } from '@japa/runner'
import { DateTime } from 'luxon'
import Cinema from '#models/cinema'
import Movie from '#models/movie'
import Reservation from '#models/reservation'
import Showtime from '#models/showtime'
import User from '#models/user'
import { LucidMovieRepository } from '#infrastructure/database/lucid/repositories/lucid_movie_repository'
import { LucidReservationRepository } from '#infrastructure/database/lucid/repositories/lucid_reservation_repository'
import { LucidShowtimeRepository } from '#infrastructure/database/lucid/repositories/lucid_showtime_repository'

const reservations = new LucidReservationRepository()
const showtimes = new LucidShowtimeRepository()
const movies = new LucidMovieRepository()

// Cada prueba crea sus datos y los borra al final: no toca los que ya existan.
test.group('Integridad de reservas (requiere MySQL)', (group) => {
  let movie: Movie
  let cinema: Cinema
  let users: User[]
  let roomId: number
  let seatIds: number[]

  group.each.setup(async () => {
    const tag = `test-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`
    movie = await Movie.create({
      title: tag,
      synopsis: 'Prueba',
      classification: 'B',
      durationMinutes: 120,
      releaseDate: DateTime.now(),
      releaseYear: DateTime.now().year,
      tmdbRating: 0,
      status: 'now_playing',
      isFeatured: false,
    })
    cinema = await Cinema.create({ name: tag, address: tag, city: 'Durango', isActive: true })
    const room = await showtimes.createRoomWithSeats({
      cinemaId: cinema.id,
      name: 'Sala 1',
      roomType: 'standard',
      totalRows: 3,
      seatsPerRow: 8,
    })
    roomId = room!.id
    users = await User.createMany(
      [1, 2].map((n) => ({
        email: `${tag}-${n}@example.test`,
        password: 'x',
        role: 'user' as const,
      }))
    )
    const first = await schedule(DateTime.now().plus({ days: 2 }))
    seatIds = (await showtimes.findShowtimeWithSeats(first.id))!.seats.map((s) => s.id)

    return async () => {
      await movie.delete()
      await cinema.delete()
      for (const user of users) await user.delete()
    }
  })

  async function schedule(startsAt: DateTime) {
    const created = await showtimes.createShowtime({
      movieId: movie.id,
      roomId,
      startsAt: startsAt.toISO()!,
      language: 'SUB',
      format: '2D',
      price: 85,
    })
    return created!
  }

  const showtimeId = async () => (await Showtime.findByOrFail('movieId', movie.id)).id

  test('dos compras simultáneas del mismo asiento: solo una gana', async ({ assert }) => {
    const id = await showtimeId()
    const results = await Promise.allSettled(
      users.map((u) => reservations.createBooking(u.id, id, [seatIds[0]]))
    )
    assert.lengthOf(
      results.filter((r) => r.status === 'fulfilled'),
      1
    )
    const lost = results.find((r) => r.status === 'rejected') as PromiseRejectedResult
    assert.equal(lost.reason.code, 'SEAT_ALREADY_RESERVED')
  })

  test('el cupo por persona aguanta compras simultáneas', async ({ assert }) => {
    const id = await showtimeId()
    const results = await Promise.allSettled([
      reservations.createBooking(users[0].id, id, seatIds.slice(0, 6)),
      reservations.createBooking(users[0].id, id, seatIds.slice(6, 12)),
    ])
    assert.lengthOf(
      results.filter((r) => r.status === 'fulfilled'),
      1
    )
  })

  test('cancelar libera el asiento', async ({ assert }) => {
    const id = await showtimeId()
    const booked = await reservations.createBooking(users[0].id, id, [seatIds[0]])
    const cancelled = await reservations.cancelBooking(users[0].id, booked.id)
    assert.equal(cancelled!.status, 'cancelled')
    await reservations.createBooking(users[1].id, id, [seatIds[0]])
  })

  test('validar antes de hora falla; a la hora pasa y ya no se cancela', async ({ assert }) => {
    const id = await showtimeId()
    const booked = await reservations.createBooking(users[0].id, id, [seatIds[0]])
    const validate = () => reservations.validateByCode(booked.reservationCode, users[1].id)

    await assert.rejects(validate, 'Aún no abre el acceso para esta función.')

    const showtime = await Showtime.findOrFail(id)
    await showtime.merge({ startsAt: DateTime.now().plus({ minutes: 30 }) }).save()
    assert.equal((await validate()).outcome, 'validated')
    await assert.rejects(
      () => reservations.cancelBooking(users[0].id, booked.id),
      'Este boleto ya no se puede cancelar.'
    )
    assert.equal((await Reservation.findOrFail(booked.id)).status, 'validated')
  })

  test('no se reserva una función que ya empezó', async ({ assert }) => {
    const showtime = await Showtime.findByOrFail('movieId', movie.id)
    await showtime.merge({ startsAt: DateTime.now().minus({ minutes: 5 }) }).save()
    await assert.rejects(
      () => reservations.createBooking(users[0].id, showtime.id, [seatIds[0]]),
      'La función ya comenzó o ya terminó.'
    )
  })

  test('rechaza funciones solapadas en la sala y admite consecutivas', async ({ assert }) => {
    const base = DateTime.now().plus({ days: 4 }).startOf('hour')
    await schedule(base)
    await assert.rejects(() => schedule(base.plus({ minutes: 119 })))
    await assert.rejects(() => schedule(base.minus({ minutes: 119 })))
    await schedule(base.plus({ minutes: 120 }))
  })

  test('el filtro por fecha usa el día local del cine', async ({ assert }) => {
    const day = DateTime.now().plus({ days: 6 }).startOf('day')
    const late = await schedule(day.set({ hour: 23 }))
    await schedule(day.plus({ days: 1 }).set({ hour: 1 }))
    const listed = await showtimes.listShowtimes({ movieId: movie.id, date: day.toISODate()! })
    assert.deepEqual(
      listed.map((s) => s.id),
      [late.id]
    )
  })

  test('borrar con reservas archiva y conserva el boleto', async ({ assert }) => {
    const booked = await reservations.createBooking(users[0].id, await showtimeId(), [seatIds[0]])
    assert.equal(await movies.delete(movie.id), 'archived')
    assert.equal((await Movie.findOrFail(movie.id)).status, 'archived')
    assert.isNotNull(await Reservation.find(booked.id))
    assert.isFalse(Boolean((await Showtime.findByOrFail('movieId', movie.id)).isActive))
  })

  test('borrar sin reservas elimina la película', async ({ assert }) => {
    assert.equal(await movies.delete(movie.id), 'deleted')
    assert.isNull(await Movie.find(movie.id))
  })

  test('un usuario normal no entra a las rutas de administración', async ({ client }) => {
    const token = await User.accessTokens.create(users[0])
    const response = await client
      .get('/api/v1/admin/stats')
      .header('Authorization', `Bearer ${token.value!.release()}`)
    response.assertStatus(403)
  })
})
