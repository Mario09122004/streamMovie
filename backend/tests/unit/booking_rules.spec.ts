import { test } from '@japa/runner'
import {
  assertCancellable,
  assertEntryWindow,
  assertSeatLimit,
  assertShowtimeNotStarted,
  overlaps,
} from '#core/domain/services/booking_rules'

const at = (time: string) => new Date(`2030-01-01T${time}:00Z`)

test.group('Reglas de reserva', () => {
  test('no se reserva una función que ya empezó', ({ assert }) => {
    assert.throws(() => assertShowtimeNotStarted(at('18:00'), at('18:00')))
    assert.doesNotThrow(() => assertShowtimeNotStarted(at('18:00'), at('17:59')))
  })

  test('solo se cancela un boleto confirmado de una función futura', ({ assert }) => {
    assert.doesNotThrow(() => assertCancellable('confirmed', at('18:00'), at('12:00')))
    assert.throws(() => assertCancellable('validated', at('18:00'), at('12:00')))
    assert.throws(() => assertCancellable('confirmed', at('18:00'), at('19:00')))
  })

  test('máximo 10 asientos por persona y función', ({ assert }) => {
    assert.doesNotThrow(() => assertSeatLimit(4, 6))
    assert.throws(() => assertSeatLimit(4, 7))
  })

  test('la entrada abre una hora antes y cierra al terminar', ({ assert }) => {
    const check = (now: string) => () => assertEntryWindow(at('18:00'), 120, at(now))
    assert.throws(check('16:59'))
    assert.doesNotThrow(check('17:00'))
    assert.doesNotThrow(check('20:00'))
    assert.throws(check('20:01'))
  })

  test('detecta funciones solapadas y permite las consecutivas', ({ assert }) => {
    assert.isTrue(overlaps(at('18:00'), 120, at('19:00'), 90))
    assert.isTrue(overlaps(at('19:00'), 90, at('18:00'), 120))
    assert.isFalse(overlaps(at('18:00'), 120, at('20:00'), 90))
  })
})
