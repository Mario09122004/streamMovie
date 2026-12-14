import type { ShowtimeEntity } from '#core/domain/entities/cinema_entity'

export type ReservationStatus = 'confirmed' | 'cancelled' | 'validated'

export interface ReservationSeatItem {
  id: number
  seatId: number
  seatCode: string
  price: number
}

export interface SnackEntity {
  id: number
  name: string
  description: string
  price: number
}

export interface SnackOrder {
  snackId: number
  quantity: number
}

export interface ReservationSnackItem {
  name: string
  quantity: number
  unitPrice: number
}

export interface ReservationEntity {
  id: number
  userId: number
  /** null en un pedido solo de dulcería. */
  showtimeId: number | null
  pickupCinemaName?: string | null
  reservationCode: string
  totalAmount: number
  discountPercentage: number
  discountAmount: number
  status: ReservationStatus
  createdAt: string
  validatedAt?: string | null
  validatedBy?: number | null
  holderName?: string
  showtime?: ShowtimeEntity
  seats: ReservationSeatItem[]
  snacks: ReservationSnackItem[]
}

export interface TicketValidationResultEntity {
  reservationId: number
  reservationCode: string
  status: ReservationStatus
  validatedAt: string
  totalAmount: number
  holderName: string
  movieTitle: string
  posterUrl: string | null
  classification: string
  cinemaName: string
  roomName: string
  format: string
  date: string
  time: string
  seats: string[]
  /** Lo que hay que entregar, p. ej. "2 × Refresco grande". */
  snacks: string[]
}

export interface AdminStatsEntity {
  movies: number
  nowPlaying: number
  upcoming: number
  users: number
  reservations: number
  events: number
  cinemas: number
}
