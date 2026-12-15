import type {
  ReservationEntity,
  SnackEntity,
  SnackOrder,
} from '#core/domain/entities/booking_entity'

export type TicketValidationAttempt =
  | { outcome: 'not_found' }
  | { outcome: 'cancelled' }
  | { outcome: 'already_validated'; validatedAt: string | null }
  | { outcome: 'validated'; reservation: ReservationEntity }

export interface ReservationRepositoryPort {
  findByUserId(userId: number): Promise<ReservationEntity[]>
  findActiveSnacks(): Promise<SnackEntity[]>
  createSnackOrder(
    userId: number,
    cinemaId: number,
    snacks: SnackOrder[],
    discountPercentage?: number | null,
    couponCode?: string | null
  ): Promise<ReservationEntity>
  createBooking(
    userId: number,
    showtimeId: number,
    seatIds: number[],
    snacks?: SnackOrder[],
    discountPercentage?: number | null,
    couponCode?: string | null
  ): Promise<ReservationEntity>
  cancelBooking(userId: number, reservationId: number): Promise<ReservationEntity | null>
  validateByCode(reservationCode: string, adminUserId: number): Promise<TicketValidationAttempt>
}
