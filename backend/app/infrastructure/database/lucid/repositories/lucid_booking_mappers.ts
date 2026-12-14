import type {
  CinemaEntity,
  CinemaEventEntity,
  RoomEntity,
  SeatEntity,
  ShowtimeEntity,
} from '#core/domain/entities/cinema_entity'
import type { ReservationEntity } from '#core/domain/entities/booking_entity'
import type Cinema from '#models/cinema'
import type Room from '#models/room'
import type Seat from '#models/seat'
import type Showtime from '#models/showtime'
import type Event from '#models/event'
import type Reservation from '#models/reservation'

export const toCinemaEntity = (c: Cinema): CinemaEntity => ({
  id: c.id,
  name: c.name,
  address: c.address,
  city: c.city,
  phone: c.phone,
  latitude: c.latitude,
  longitude: c.longitude,
  rooms: c.rooms ? c.rooms.map(toRoomEntity) : undefined,
})

export const toRoomEntity = (r: Room): RoomEntity => ({
  id: r.id,
  cinemaId: r.cinemaId,
  name: r.name,
  roomType: r.roomType,
  totalRows: r.totalRows,
  seatsPerRow: r.seatsPerRow,
  cinema: r.cinema ? toCinemaEntity(r.cinema) : undefined,
})

export const toSeatEntity = (s: Seat, isOccupied = false): SeatEntity => ({
  id: s.id,
  roomId: s.roomId,
  rowLabel: s.rowLabel,
  seatNumber: s.seatNumber,
  seatCode: s.seatCode,
  seatType: s.seatType,
  isOccupied,
})

export const toShowtimeEntity = (s: Showtime): ShowtimeEntity => {
  const durationMins = s.movie?.durationMinutes
  const formattedDuration =
    typeof durationMins === 'number'
      ? `${Math.floor(durationMins / 60)}h ${String(durationMins % 60).padStart(2, '0')}m`
      : undefined

  return {
    id: s.id,
    movieId: s.movieId,
    roomId: s.roomId,
    startsAt: s.startsAt?.toISO() ?? '',
    date: s.startsAt?.toISODate() ?? undefined,
    time: s.startsAt?.toFormat('HH:mm') ?? undefined,
    language: s.language,
    format: s.format,
    price: s.price,
    movieTitle: s.movie?.title,
    moviePosterUrl: s.movie?.posterUrl,
    movieClassification: s.movie?.classification,
    movieDuration: formattedDuration,
    durationMinutes: durationMins,
    cinemaName: s.room?.cinema?.name,
    roomName: s.room?.name,
    room: s.room ? toRoomEntity(s.room) : undefined,
  }
}

export const toEventEntity = (e: Event): CinemaEventEntity => ({
  id: e.id,
  title: e.title,
  description: e.description,
  eventType: e.eventType,
  cinemaId: e.cinemaId,
  movieId: e.movieId,
  eventDate: e.eventDate?.toISO() ?? '',
  imageUrl: (e.imageUrl ?? e.movie?.backdropUrl)?.replace('/t/p/w500/', '/t/p/w1280/') ?? null,
  price: e.price,
  cinemaName: e.cinema?.name ?? null,
  movieTitle: e.movie?.title ?? null,
})

export const toReservationEntity = (r: Reservation): ReservationEntity => ({
  id: r.id,
  userId: r.userId,
  showtimeId: r.showtimeId,
  pickupCinemaName: r.cinema?.name ?? null,
  reservationCode: r.reservationCode,
  totalAmount: r.totalAmount,
  discountPercentage: r.discountPercentage,
  discountAmount: r.discountAmount,
  status: r.status,
  createdAt: r.createdAt?.toISO() ?? '',
  validatedAt: r.validatedAt?.toISO() ?? null,
  validatedBy: r.validatedBy ?? null,
  holderName: r.user?.fullName ?? undefined,
  showtime: r.showtime ? toShowtimeEntity(r.showtime) : undefined,
  seats: (r.reservationSeats ?? []).map((rs) => ({
    id: rs.id,
    seatId: rs.seatId,
    seatCode: rs.seat?.seatCode ?? '',
    price: rs.price,
  })),
  snacks: (r.reservationSnacks ?? []).map((line) => ({
    name: line.snack?.name ?? '',
    quantity: line.quantity,
    unitPrice: line.unitPrice,
  })),
})
