import type { ReservationEntity } from '#core/domain/entities/booking_entity'

export type TicketValidationAttempt =
  | { outcome: 'not_found' }
  | { outcome: 'cancelled' }
  | { outcome: 'already_validated'; validatedAt: string | null }
  | { outcome: 'validated'; reservation: ReservationEntity }

export interface ReservationRepositoryPort {
  findByUserId(userId: number): Promise<ReservationEntity[]>
  createBooking(userId: number, showtimeId: number, seatIds: number[]): Promise<ReservationEntity>
  cancelBooking(userId: number, reservationId: number): Promise<ReservationEntity | null>
  validateByCode(reservationCode: string, adminUserId: number): Promise<TicketValidationAttempt>
}
