// En las pruebas, leer directo de un await es más claro.
/* eslint-disable @unicorn/no-await-expression-member */
import { test } from '@japa/runner'
import { DateTime } from 'luxon'
import Cinema from '#models/cinema'
import Movie from '#models/movie'
import Notification from '#models/notification'
import Room from '#models/room'
import Seat from '#models/seat'
import User from '#models/user'
import { LucidShowtimeRepository } from '#infrastructure/database/lucid/repositories/lucid_showtime_repository'
import { LucidSocialRepository } from '#infrastructure/database/lucid/repositories/lucid_social_repository'
import { createShowtimeValidator } from '#validators/booking_validator'

const social = new LucidSocialRepository()

test.group('Social y datos (requiere MySQL)', () => {
  test('leer un aviso global no lo marca para los demás', async ({ assert, cleanup }) => {
    const users = await User.createMany(
      [1, 2].map((n) => ({
        email: `reads-${Date.now()}-${n}@example.test`,
        password: 'x',
        role: 'user' as const,
      }))
    )
    const notice = await social.createNotification({
      userId: null,
      title: 'Aviso global',
      message: 'Prueba',
      type: 'release',
    })
    cleanup(async () => {
      await Notification.query().where('id', notice.id).delete()
      for (const user of users) await user.delete()
    })
    const isRead = async (user: User) =>
      (await social.listNotifications(user.id)).find((n) => n.id === notice.id)!.isRead

    const before = await social.countUnreadNotifications(users[1].id)
    await social.markNotificationRead(users[0].id, notice.id)
    await social.markNotificationRead(users[0].id, notice.id)
    assert.isTrue(await isRead(users[0]))
    assert.isFalse(await isRead(users[1]))
    assert.equal(await social.countUnreadNotifications(users[1].id), before)

    await social.markAllNotificationsRead(users[1].id)
    assert.equal(await social.countUnreadNotifications(users[1].id), 0)
  })

  test('quitar un favorito solo mira el id de la película', async ({ assert, cleanup }) => {
    const user = await User.create({ email: `fav-${Date.now()}@example.test`, password: 'x' })
    const movie = await Movie.create({
      title: `fav-${Date.now()}`,
      synopsis: 'Prueba',
      classification: 'B',
      durationMinutes: 90,
      releaseDate: DateTime.now(),
      releaseYear: 2030,
      tmdbRating: 0,
      status: 'now_playing',
      isFeatured: false,
    })
    cleanup(async () => {
      await user.delete()
      await movie.delete()
    })
    const favorite = await social.addFavorite(user.id, movie.id)

    if (favorite!.id !== movie.id) {
      assert.isFalse(await social.removeFavorite(user.id, favorite!.id))
    }
    assert.isTrue(await social.removeFavorite(user.id, movie.id))
  })

  test('una sala que falla al crear butacas no queda a medias', async ({ assert, cleanup }) => {
    const cinema = await Cinema.create({ name: `tx-${Date.now()}`, address: 'x', city: 'x' })
    cleanup(async () => void (await cinema.delete()))

    const original = Seat.createMany
    cleanup(() => void (Seat.createMany = original))
    Seat.createMany = async () => {
      throw new Error('fallo al crear butacas')
    }

    await assert.rejects(() =>
      new LucidShowtimeRepository().createRoomWithSeats({
        cinemaId: cinema.id,
        name: 'Sala rota',
        roomType: 'standard',
        totalRows: 1,
        seatsPerRow: 2,
      })
    )
    assert.lengthOf(await Room.query().where('cinemaId', cinema.id), 0)
  })

  test('rechaza fechas que no son ISO 8601', async ({ assert }) => {
    const base = { movieId: 1, roomId: 1, language: 'SUB', format: '2D', price: 1 }
    for (const startsAt of ['abcdefghij', '2030-13-40T10:00:00', '2030-01-01']) {
      await assert.rejects(() => createShowtimeValidator.validate({ ...base, startsAt }))
    }
    await createShowtimeValidator.validate({ ...base, startsAt: '2030-01-01T18:30:00.000' })
  })
})
