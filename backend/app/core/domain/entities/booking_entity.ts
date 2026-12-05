import type { ShowtimeEntity } from '#core/domain/entities/cinema_entity'

export type ReservationStatus = 'confirmed' | 'cancelled' | 'validated'

export interface ReservationSeatItem {
  id: number
  seatId: number
  seatCode: string
  price: number
}

export interface ReservationEntity {
  id: number
  userId: number
  showtimeId: number
  reservationCode: string
  totalAmount: number
  status: ReservationStatus
  createdAt: string
  validatedAt?: string | null
  validatedBy?: number | null
  holderName?: string
  showtime?: ShowtimeEntity
  seats: ReservationSeatItem[]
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
