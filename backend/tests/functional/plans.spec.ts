// En las pruebas, leer directo de un await es más claro.

import { test } from '@japa/runner'
import { DateTime } from 'luxon'
import Cinema from '#models/cinema'
import Movie from '#models/movie'
import Room from '#models/room'
import Showtime from '#models/showtime'
import User from '#models/user'
import { appContainer } from '#infrastructure/container/app_container'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'

test.group('Plan con amigos (requiere MySQL)', () => {
  test('crear, votar, cambiar el voto y avisar una sola vez', async ({ assert, cleanup }) => {
    const stamp = Date.now()
    const [owner, friend] = await User.createMany(
      [1, 2].map((n) => ({
        email: `plan-${stamp}-${n}@example.test`,
        fullName: n === 1 ? 'Ana Dueña' : 'Beto Amigo',
        password: 'x',
        role: 'user' as const,
      }))
    )
    const cinema = await Cinema.create({ name: `Plan ${stamp}`, address: 'x', city: 'x' })
    const room = await Room.create({
      cinemaId: cinema.id,
      name: 'S1',
      roomType: 'standard',
      totalRows: 1,
      seatsPerRow: 1,
    })
    const movie = await Movie.create({
      title: `Plan ${stamp}`,
      synopsis: 'x',
      classification: 'A',
      durationMinutes: 90,
      releaseDate: DateTime.now(),
      releaseYear: 2026,
      status: 'now_playing',
    })
    const showtime = (days: number) =>
      Showtime.create({
        movieId: movie.id,
        roomId: room.id,
        startsAt: DateTime.now().plus({ days }),
        language: 'SUB',
        format: '2D',
        price: 90,
        isActive: true,
      })
    const [first, second, past] = [await showtime(1), await showtime(2), await showtime(-1)]
    cleanup(async () => {
      await movie.delete()
      await cinema.delete()
      await owner.delete()
      await friend.delete()
    })

    await assert.rejects(
      () => appContainer.createPlan.execute(owner.id, [first.id, past.id]),
      ConflictError as any
    )
    const plan = await appContainer.createPlan.execute(owner.id, [first.id, second.id])
    assert.match(plan.code, /^[A-Z2-9]{8}$/)

    const codesOf = async (userId: number) => {
      const mine = await appContainer.listMyPlans.execute(userId)
      return mine.map((p) => p.code)
    }
    assert.deepEqual(await codesOf(owner.id), [plan.code])
    assert.deepEqual(await codesOf(friend.id), [], 'sin votar, el plan ajeno no aparece')

    await appContainer.votePlan.execute(plan.code, friend.id, first.id)
    assert.deepEqual(await codesOf(friend.id), [plan.code])
    const after = await appContainer.votePlan.execute(plan.code, friend.id, second.id)
    assert.deepEqual(
      after.options.map((o) => o.voters),
      [[], ['Beto']]
    )
    assert.equal(after.myShowtimeId, second.id)
    assert.isFalse(after.isOwner)

    const notices = await appContainer.listNotifications.execute(owner.id)
    const mine = (notices.notifications ?? []).filter((n) => n.message.includes(plan.code))
    assert.lengthOf(mine, 1)

    await assert.rejects(
      () => appContainer.votePlan.execute(plan.code, friend.id, past.id),
      ResourceNotFoundError as any
    )
  })
})
