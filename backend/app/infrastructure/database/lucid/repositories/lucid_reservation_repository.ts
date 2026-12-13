import { randomBytes } from 'node:crypto'
import { DateTime } from 'luxon'
import db from '@adonisjs/lucid/services/db'
import Showtime from '#models/showtime'
import Seat from '#models/seat'
import Reservation from '#models/reservation'
import ReservationSeat from '#models/reservation_seat'
import Notification from '#models/notification'
import { DomainError } from '#core/domain/errors/domain_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import { SeatAlreadyReservedError } from '#core/domain/errors/seat_already_reserved_error'
import type { ReservationEntity } from '#core/domain/entities/booking_entity'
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

export class LucidReservationRepository implements ReservationRepositoryPort {
  async findByUserId(userId: number): Promise<ReservationEntity[]> {
    const rows = await Reservation.query()
      .where('userId', userId)
      .preload('showtime', (sq) => sq.preload('movie').preload('room', (rq) => rq.preload('cinema')))
      .preload('reservationSeats', (rsq) => rsq.preload('seat'))
      .orderBy('createdAt', 'desc')

    return rows.map(toReservationEntity)
  }

  async createBooking(
    userId: number,
    showtimeId: number,
    seatIds: number[]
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

        const code = `MOV-${randomBytes(3).toString('hex').toUpperCase()}`
        const reservation = await Reservation.create(
          {
            userId,
            showtimeId: showtime.id,
            reservationCode: code,
            totalAmount: Number((showtime.price * seats.length).toFixed(2)),
            status: 'confirmed',
          },
          { client: trx }
        )

        await ReservationSeat.createMany(
          seats.map((seat) => ({
            reservationId: reservation.id,
            showtimeId: showtime.id,
            seatId: seat.id,
            price: showtime.price,
          })),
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

      await created.load('showtime', (sq) => sq.preload('movie').preload('room', (rq) => rq.preload('cinema')))
      await created.load('reservationSeats', (rsq) => rsq.preload('seat'))
      return toReservationEntity(created)
    } catch (error: unknown) {
      const err = error as { code?: string; errno?: number }
      if (err.code === 'ER_DUP_ENTRY' || err.errno === 1062) {
        throw new SeatAlreadyReservedError()
      }
      throw error
    }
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
        await reservation.load('showtime')
        assertCancellable(reservation.status, reservation.showtime.startsAt.toJSDate())
        reservation.status = 'cancelled'
        await reservation.useTransaction(trx).save()
        await ReservationSeat.query({ client: trx }).where('reservationId', reservation.id).delete()
      }
      return reservation
    })

    if (!cancelled) return null
    await cancelled.load('showtime', (sq) => sq.preload('movie').preload('room', (rq) => rq.preload('cinema')))
    await cancelled.load('reservationSeats', (q) => q.preload('seat'))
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

      await reservation.load('showtime', (sq) => sq.preload('movie'))
      const { startsAt, movie } = reservation.showtime
      assertEntryWindow(startsAt.toJSDate(), movie.durationMinutes)

      reservation.status = 'validated'
      reservation.validatedAt = DateTime.now()
      reservation.validatedBy = adminUserId
      await reservation.useTransaction(trx).save()

      await reservation.load('user')
      await reservation.load('showtime', (sq) =>
        sq.preload('movie').preload('room', (rq) => rq.preload('cinema'))
      )
      await reservation.load('reservationSeats', (q) => q.preload('seat'))

      return { outcome: 'validated', reservation: toReservationEntity(reservation) }
    })
  }
}
