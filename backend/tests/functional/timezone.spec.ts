// En las pruebas, leer directo de un await es más claro.
/* eslint-disable @unicorn/no-await-expression-member */
import { test } from '@japa/runner'
import { DateTime } from 'luxon'
import Event from '#models/event'
import Notification from '#models/notification'
import { LucidEventRepository } from '#infrastructure/database/lucid/repositories/lucid_event_repository'
import { LucidSocialRepository } from '#infrastructure/database/lucid/repositories/lucid_social_repository'

const events = new LucidEventRepository()
const social = new LucidSocialRepository()

test.group('Zonas horarias (requiere MySQL)', () => {
  test('un evento se lee con el mismo instante con que se guardó', async ({ assert, cleanup }) => {
    const when = '2031-05-04T01:30:00.000Z'
    const created = await events.create({
      title: 'Prueba de zona',
      description: 'Prueba de zona',
      eventType: 'special',
      eventDate: when,
      price: 0,
      isActive: false,
    })
    cleanup(async () => void (await Event.query().where('id', created.id).delete()))

    const read = await events.findById(created.id)
    assert.equal(DateTime.fromISO(read!.eventDate).toUTC().toISO(), when)
  })

  test('un recordatorio se entrega cuando vence, no antes', async ({ assert, cleanup }) => {
    const remind = (title: string, minutes: number) =>
      social.createNotification({
        userId: null,
        title,
        message: 'Prueba de zona',
        type: 'release',
        scheduledFor: DateTime.now().plus({ minutes }).toISO()!,
        isDelivered: false,
      })
    const due = await remind('vencido', -5)
    const later = await remind('futuro', 60)
    cleanup(
      async () => void (await Notification.query().whereIn('id', [due.id, later.id]).delete())
    )

    await social.activateDueNotifications(0)

    assert.isTrue((await Notification.findOrFail(due.id)).isDelivered)
    assert.isFalse((await Notification.findOrFail(later.id)).isDelivered)
  })
})
