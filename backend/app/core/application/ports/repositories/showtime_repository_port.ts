import type {
  CinemaEntity,
  RoomEntity,
  RoomType,
  ShowtimeEntity,
  ShowtimeFormat,
  ShowtimeLanguage,
  ShowtimeSeatsEntity,
} from '#core/domain/entities/cinema_entity'

export interface CreateCinemaInput {
  name: string
  address: string
  city: string
  phone?: string | null
  latitude?: number | null
  longitude?: number | null
}

export interface CreateRoomInput {
  cinemaId: number
  name: string
  roomType: RoomType
  totalRows: number
  seatsPerRow: number
}

export interface CreateShowtimeInput {
  movieId: number
  roomId: number
  startsAt: string
  language: ShowtimeLanguage
  format: ShowtimeFormat
  price: number
}

export interface ShowtimeFilterCriteria {
  movieId?: number
  cinemaId?: number
  date?: string
}

export interface ShowtimeRepositoryPort {
  listCinemas(): Promise<CinemaEntity[]>
  findCinemaById(cinemaId: number): Promise<CinemaEntity | null>
  createCinema(input: CreateCinemaInput): Promise<CinemaEntity>
  createRoomWithSeats(input: CreateRoomInput): Promise<RoomEntity | null>
  listShowtimes(criteria: ShowtimeFilterCriteria): Promise<ShowtimeEntity[]>
  findShowtimeWithSeats(showtimeId: number): Promise<ShowtimeSeatsEntity | null>
  createShowtime(input: CreateShowtimeInput): Promise<ShowtimeEntity | null>
}

