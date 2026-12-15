import { randomBytes } from 'node:crypto'
import { DateTime } from 'luxon'
import db from '@adonisjs/lucid/services/db'
import Showtime from '#models/showtime'
import Seat from '#models/seat'
import Reservation from '#models/reservation'
import ReservationSeat from '#models/reservation_seat'
import ReservationSnack from '#models/reservation_snack'
import Snack from '#models/snack'
import Cinema from '#models/cinema'
import type { TransactionClientContract } from '@adonisjs/lucid/types/database'
import Notification from '#models/notification'
import Coupon from '#models/coupon'
import CouponRedemption from '#models/coupon_redemption'
import { DomainError } from '#core/domain/errors/domain_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import { SeatAlreadyReservedError } from '#core/domain/errors/seat_already_reserved_error'
import type {
  ReservationEntity,
  SnackEntity,
  SnackOrder,
} from '#core/domain/entities/booking_entity'
import type {
  ReservationRepositoryPort,
  TicketValidationAttempt,
} from '#core/application/ports/repositories/reservation_repository_port'
import {
  assertCancellable,
  assertEntryWindow,
  assertSeatLimit,
  assertShowtimeNotStarted,
} from '#core/domain/services/booking_rules'
import { toReservationEntity } from '#infrastructure/database/lucid/repositories/lucid_booking_mappers'

/** El precio sale del catálogo, nunca del cliente. */
async function priceSnacks(snacks: SnackOrder[], trx: TransactionClientContract) {
  const catalog = await Snack.query({ client: trx })
    .whereIn(
      'id',
      snacks.map((s) => s.snackId)
    )
    .where('isActive', true)
  return snacks.map(({ snackId, quantity }) => {
    const snack = catalog.find((s) => s.id === snackId)
    if (!snack) {
      throw new DomainError('Un producto de dulcería ya no está disponible.', 'INVALID_SNACKS', 400)
    }
    return { snackId, quantity, unitPrice: snack.price }
  })
}

const totalOf = (lines: { quantity: number; unitPrice: number }[]) =>
  lines.reduce((sum, l) => sum + l.unitPrice * l.quantity, 0)

const newCode = () => `MOV-${randomBytes(3).toString('hex').toUpperCase()}`

async function applyCoupon(couponCode: string | null, userId: number, subtotal: number, trx: TransactionClientContract) {
  if (!couponCode) return { code: null, amount: 0 }
  const normalized = couponCode.trim().toUpperCase()
  const coupon = await Coupon.query({ client: trx }).where('code', normalized).forUpdate().first()
  const now = DateTime.now()
  if (!coupon || !coupon.isActive || (coupon.startsAt && coupon.startsAt > now) || (coupon.expiresAt && coupon.expiresAt < now) || (coupon.maxUses !== null && coupon.usedCount >= coupon.maxUses) || subtotal < coupon.minimumPurchase) {
    throw new DomainError('El cupón no es válido para esta compra.', 'INVALID_COUPON', 400)
  }
  const alreadyUsed = await CouponRedemption.query({ client: trx }).where('couponId', coupon.id).where('userId', userId).first()
  if (alreadyUsed) throw new DomainError('Este cupón ya fue utilizado.', 'COUPON_ALREADY_USED', 400)
  const amount = coupon.type === 'percentage' ? subtotal * (coupon.value / 100) : coupon.value
  return { coupon, code: coupon.code, amount: Math.min(subtotal, Number(amount.toFixed(2))) }
}

export class LucidReservationRepository implements ReservationRepositoryPort {
  async findActiveSnacks(): Promise<SnackEntity[]> {
    const rows = await Snack.query().where('isActive', true).orderBy('id', 'asc')
    return rows.map(({ id, name, description, price }) => ({ id, name, description, price }))
  }

  async findByUserId(userId: number): Promise<ReservationEntity[]> {
    const rows = await Reservation.query()
      .where('userId', userId)
      .preload('showtime', (sq) =>
        sq.preload('movie').preload('room', (rq) => rq.preload('cinema'))
      )
      .preload('reservationSeats', (rsq) => rsq.preload('seat'))
      .preload('reservationSnacks', (q) => q.preload('snack'))
      .preload('cinema')
      .orderBy('createdAt', 'desc')

    return rows.map(toReservationEntity)
  }

  async createBooking(
    userId: number,
    showtimeId: number,
    seatIds: number[],
    snacks: SnackOrder[] = [],
    discountPercentage: number | null = null,
    couponCode: string | null = null
  ): Promise<ReservationEntity> {
    try {
      const created = await db.transaction(async (trx) => {
        const showtime = await Showtime.query({ client: trx })
          .where('id', showtimeId)
          .where('isActive', true)
          .preload('movie')
          // Serializa las reservas de una misma función (cupo y asientos).
          .forUpdate()
          .first()
        if (!showtime) throw new ResourceNotFoundError('Función no encontrada o inactiva.')
        assertShowtimeNotStarted(showtime.startsAt.toJSDate())

        const owned = await ReservationSeat.query({ client: trx })
          .where('showtimeId', showtime.id)
          .whereHas('reservation', (q) => q.where('userId', userId))
        assertSeatLimit(owned.length, seatIds.length)

        const seats = await Seat.query({ client: trx })
          .whereIn('id', seatIds)
          .where('roomId', showtime.roomId)
        if (seats.length !== seatIds.length) {
          throw new DomainError(
            'Uno o más asientos seleccionados no pertenecen a la sala de la función.',
            'INVALID_SEATS',
            400
          )
        }

        const occupied = await ReservationSeat.query({ client: trx })
          .where('showtimeId', showtime.id)
          .whereIn('seatId', seatIds)
          .forUpdate()
        if (occupied.length > 0) throw new SeatAlreadyReservedError()

        const lines = await priceSnacks(snacks, trx)
        const snacksTotal = totalOf(lines)

        const subtotal = Number((showtime.price * seats.length + snacksTotal).toFixed(2))
        const discountPct = Number(discountPercentage ?? 0)
        const membershipDiscount = subtotal * (discountPct / 100)
        const coupon = await applyCoupon(couponCode, userId, subtotal, trx)
        const discountAmount = Math.min(subtotal, Number((membershipDiscount + coupon.amount).toFixed(2)))
        const totalAmount = Number((subtotal - discountAmount).toFixed(2))

        const code = newCode()
        const reservation = await Reservation.create(
          {
            userId,
            showtimeId: showtime.id,
            reservationCode: code,
            couponCode: coupon.code,
            totalAmount,
            discountPercentage: discountPct,
            discountAmount,
            status: 'confirmed',
          },
          { client: trx }
        )
        if (coupon.coupon) {
          coupon.coupon.usedCount += 1
          await coupon.coupon.useTransaction(trx).save()
          await CouponRedemption.create({ couponId: coupon.coupon.id, userId, reservationId: reservation.id }, { client: trx })
        }

        await ReservationSeat.createMany(
          seats.map((seat) => ({
            reservationId: reservation.id,
            showtimeId: showtime.id,
            seatId: seat.id,
            price: showtime.price,
          })),
          { client: trx }
        )

        await ReservationSnack.createMany(
          lines.map((line) => ({ ...line, reservationId: reservation.id })),
          { client: trx }
        )

        await Notification.create(
          {
            userId,
            title: 'Reservación confirmada',
            message: `Código ${code} para ${showtime.movie?.title ?? 'tu función'} (${seats.map((s) => s.seatCode).join(', ')}).`,
            type: 'reservation',
            relatedMovieId: showtime.movieId,
            isRead: false,
          },
          { client: trx }
        )
        return reservation
      })

      await created.load('showtime', (sq) =>
        sq.preload('movie').preload('room', (rq) => rq.preload('cinema'))
      )
      await created.load('reservationSeats', (rsq) => rsq.preload('seat'))
      await created.load('reservationSnacks', (q) => q.preload('snack'))
      return toReservationEntity(created)
    } catch (error: unknown) {
      const err = error as { code?: string; errno?: number }
      if (err.code === 'ER_DUP_ENTRY' || err.errno === 1062) {
        throw new SeatAlreadyReservedError()
      }
      throw error
    }
  }

  async createSnackOrder(
    userId: number,
    cinemaId: number,
    snacks: SnackOrder[],
    discountPercentage: number | null = null,
    couponCode: string | null = null
  ): Promise<ReservationEntity> {
    const created = await db.transaction(async (trx) => {
      const cinema = await Cinema.query({ client: trx }).where('id', cinemaId).first()
      if (!cinema) throw new ResourceNotFoundError('Sucursal no encontrada.')

      const lines = await priceSnacks(snacks, trx)
      const subtotal = Number(totalOf(lines).toFixed(2))
      const discountPct = Number(discountPercentage ?? 0)
      const membershipDiscount = subtotal * (discountPct / 100)
      const coupon = await applyCoupon(couponCode, userId, subtotal, trx)
      const discountAmount = Math.min(subtotal, Number((membershipDiscount + coupon.amount).toFixed(2)))
      const totalAmount = Number((subtotal - discountAmount).toFixed(2))
      const code = newCode()
      const reservation = await Reservation.create(
        {
          userId,
          cinemaId,
          showtimeId: null,
          reservationCode: code,
          couponCode: coupon.code,
          totalAmount,
          discountPercentage: discountPct,
          discountAmount,
          status: 'confirmed',
        },
        { client: trx }
      )
      if (coupon.coupon) {
        coupon.coupon.usedCount += 1
        await coupon.coupon.useTransaction(trx).save()
        await CouponRedemption.create({ couponId: coupon.coupon.id, userId, reservationId: reservation.id }, { client: trx })
      }
      await ReservationSnack.createMany(
        lines.map((line) => ({ ...line, reservationId: reservation.id })),
        { client: trx }
      )
      await Notification.create(
        {
          userId,
          title: 'Pedido de dulcería confirmado',
          message: `Código ${code} para recoger en ${cinema.name}.`,
          type: 'reservation',
          isRead: false,
        },
        { client: trx }
      )
      return reservation
    })

    await created.load('cinema')
    await created.load('reservationSnacks', (q) => q.preload('snack'))
    return toReservationEntity(created)
  }

  async cancelBooking(userId: number, reservationId: number): Promise<ReservationEntity | null> {
    const cancelled = await db.transaction(async (trx) => {
      const reservation = await Reservation.query({ client: trx })
        .where('id', reservationId)
        .where('userId', userId)
        .forUpdate()
        .first()
      if (!reservation) return null

      if (reservation.status !== 'cancelled') {
        if (reservation.showtimeId) await reservation.load('showtime')
        assertCancellable(reservation.status, reservation.showtime?.startsAt.toJSDate() ?? null)
        reservation.status = 'cancelled'
        await reservation.useTransaction(trx).save()
        await ReservationSeat.query({ client: trx }).where('reservationId', reservation.id).delete()
      }
      return reservation
    })

    if (!cancelled) return null
    await cancelled.load('showtime', (sq) =>
      sq.preload('movie').preload('room', (rq) => rq.preload('cinema'))
    )
    await cancelled.load('reservationSeats', (q) => q.preload('seat'))
    await cancelled.load('reservationSnacks', (q) => q.preload('snack'))
    await cancelled.load('cinema')
    return toReservationEntity(cancelled)
  }

  async validateByCode(
    reservationCode: string,
    adminUserId: number
  ): Promise<TicketValidationAttempt> {
    return db.transaction(async (trx) => {
      const reservation = await Reservation.query({ client: trx })
        .where('reservationCode', reservationCode)
        .forUpdate()
        .first()

      if (!reservation) return { outcome: 'not_found' }
      if (reservation.status === 'cancelled') return { outcome: 'cancelled' }
      if (reservation.status === 'validated' || reservation.validatedAt !== null) {
        return {
          outcome: 'already_validated',
          validatedAt: reservation.validatedAt?.toISO() ?? null,
        }
      }

      // Un pedido solo de dulcería no tiene función ni horario de entrada.
      if (reservation.showtimeId) {
        await reservation.load('showtime', (sq) => sq.preload('movie'))
        const { startsAt, movie } = reservation.showtime
        assertEntryWindow(startsAt.toJSDate(), movie.durationMinutes)
      }

      reservation.status = 'validated'
      reservation.validatedAt = DateTime.now()
      reservation.validatedBy = adminUserId
      await reservation.useTransaction(trx).save()

      await reservation.load('user')
      await reservation.load('showtime', (sq) =>
        sq.preload('movie').preload('room', (rq) => rq.preload('cinema'))
      )
      await reservation.load('reservationSeats', (q) => q.preload('seat'))
      await reservation.load('reservationSnacks', (q) => q.preload('snack'))
      await reservation.load('cinema')

      return { outcome: 'validated', reservation: toReservationEntity(reservation) }
    })
  }
}
