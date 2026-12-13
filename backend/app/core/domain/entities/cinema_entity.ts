export type RoomType = 'standard' | 'vip' | 'imax' | '3d'
export type SeatType = 'standard' | 'vip' | 'accessible'
export type ShowtimeLanguage = 'SUB' | 'DOB'
export type ShowtimeFormat = '2D' | '3D' | 'IMAX' | 'VIP'
export type EventType = 'festival' | 'premiere' | 'marathon' | 'special'

export interface CinemaEntity {
  id: number
  name: string
  address: string
  city: string
  phone: string | null
  latitude: number | null
  longitude: number | null
  rooms?: RoomEntity[]
}

export interface RoomEntity {
  id: number
  cinemaId: number
  name: string
  roomType: RoomType
  totalRows: number
  seatsPerRow: number
  cinema?: CinemaEntity
}

export interface SeatEntity {
  id: number
  roomId: number
  rowLabel: string
  seatNumber: number
  seatCode: string
  seatType: SeatType
  isOccupied: boolean
}

export interface ShowtimeEntity {
  id: number
  movieId: number
  roomId: number
  startsAt: string
  date?: string
  time?: string
  language: ShowtimeLanguage
  format: ShowtimeFormat
  price: number
  movieTitle?: string
  moviePosterUrl?: string | null
  movieClassification?: string
  movieDuration?: string
  durationMinutes?: number
  cinemaName?: string
  roomName?: string
  room?: RoomEntity
}

export interface ShowtimeSeatsEntity extends ShowtimeEntity {
  seats: SeatEntity[]
}

export interface CinemaEventEntity {
  id: number
  title: string
  description: string
  eventType: EventType
  cinemaId: number | null
  movieId: number | null
  eventDate: string
  imageUrl: string | null
  price: number
  cinemaName?: string | null
  movieTitle?: string | null
}

