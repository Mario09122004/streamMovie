import { test } from '@japa/runner'
import { DateTime } from 'luxon'
import Cinema from '#models/cinema'
import Movie from '#models/movie'
import User from '#models/user'
import { appContainer } from '#infrastructure/container/app_container'
import { createReservationValidator } from '#validators/booking_validator'
import { DomainError } from '#core/domain/errors/domain_error'
import { LucidShowtimeRepository } from '#infrastructure/database/lucid/repositories/lucid_showtime_repository'

const showtimes = new LucidShowtimeRepository()

test.group('Dulcería (requiere MySQL)', () => {
  test('el servidor suma la dulcería al total y la entrega se ve al validar', async ({
    assert,
    cleanup,
  }) => {
    const tag = `snack-${Date.now()}`
    const movie = await Movie.create({
      title: tag,
      synopsis: 'x',
      classification: 'A',
      durationMinutes: 90,
      releaseDate: DateTime.now(),
      releaseYear: 2026,
      status: 'now_playing',
    })
    const cinema = await Cinema.create({ name: tag, address: 'x', city: 'x' })
    const room = await showtimes.createRoomWithSeats({
      cinemaId: cinema.id,
      name: 'S1',
      roomType: 'standard',
      totalRows: 1,
      seatsPerRow: 4,
    })
    const showtime = await showtimes.createShowtime({
      movieId: movie.id,
      roomId: room!.id,
      // Dentro de la ventana de entrada, para poder validar el boleto.
      startsAt: DateTime.now().plus({ minutes: 30 }).toISO()!,
      language: 'SUB',
      format: '2D',
      price: 85,
    })
    const user = await User.create({ email: `${tag}@example.test`, password: 'x', role: 'user' })
    cleanup(async () => {
      await movie.delete()
      await cinema.delete()
      await user.delete()
    })
    const seats = (await showtimes.findShowtimeWithSeats(showtime!.id))!.seats
    const [popcorn, soda] = await appContainer.listSnacks.execute()

    await assert.rejects(
      () =>
        appContainer.createReservation.execute(
          user.id,
          showtime!.id,
          [seats[0].id],
          [{ snackId: 999_999, quantity: 1 }]
        ),
      DomainError as any
    )

    const booked = await appContainer.createReservation.execute(
      user.id,
      showtime!.id,
      [seats[0].id],
      [
        { snackId: popcorn.id, quantity: 1 },
        { snackId: soda.id, quantity: 2 },
      ]
    )
    assert.equal(booked.totalAmount, 85 + popcorn.price + soda.price * 2)

    const ticket = await appContainer.validateTicket.execute(booked.reservationCode, user.id)
    assert.sameMembers(ticket.snacks, [`1 × ${popcorn.name}`, `2 × ${soda.name}`])
  })

  test('un pedido sin boleto se cobra, se entrega y se puede cancelar', async ({
    assert,
    cleanup,
  }) => {
    const tag = `solo-${Date.now()}`
    const cinema = await Cinema.create({ name: tag, address: 'x', city: 'x' })
    const user = await User.create({ email: `${tag}@example.test`, password: 'x', role: 'user' })
    cleanup(async () => {
      await user.delete()
      await cinema.delete()
    })
    const [popcorn] = await appContainer.listSnacks.execute()
    const order = [{ snackId: popcorn.id, quantity: 2 }]

    const first = await appContainer.createSnackOrder.execute(user.id, cinema.id, order)
    assert.isNull(first.showtimeId)
    assert.equal(first.totalAmount, popcorn.price * 2)
    assert.equal(first.pickupCinemaName, tag)

    const cancelled = await appContainer.cancelReservation.execute(user.id, first.id)
    assert.equal(cancelled.status, 'cancelled')

    const second = await appContainer.createSnackOrder.execute(user.id, cinema.id, order)
    const ticket = await appContainer.validateTicket.execute(second.reservationCode, user.id)
    assert.equal(ticket.cinemaName, tag)
    assert.deepEqual(ticket.snacks, [`2 × ${popcorn.name}`])
    await assert.rejects(() => appContainer.validateTicket.execute(second.reservationCode, user.id))
  })

  test('el validador rechaza cantidades inválidas y productos repetidos', async ({ assert }) => {
    const order = (snacks: unknown) =>
      createReservationValidator.validate({ showtimeId: 1, seatIds: [1], snacks })

    for (const snacks of [
      [{ snackId: 1, quantity: 0 }],
      [{ snackId: 1, quantity: 11 }],
      [{ snackId: 1, quantity: 1.5 }],
      [
        { snackId: 1, quantity: 1 },
        { snackId: 1, quantity: 2 },
      ],
    ]) {
      await assert.rejects(() => order(snacks))
    }
  })
})
