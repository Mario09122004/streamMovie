import vine from '@vinejs/vine'
import { isoDateTime } from '#validators/iso_date_time'

export const createFavoriteValidator = vine.compile(
  vine.object({
    movieId: vine.number().positive(),
  })
)

export const createReviewValidator = vine.compile(
  vine.object({
    movieId: vine.number().positive(),
    rating: vine.number().min(1).max(5),
    comment: vine.string().trim().minLength(3).maxLength(1000),
  })
)

export const updateReviewValidator = vine.compile(
  vine.object({
    rating: vine.number().min(1).max(5),
    comment: vine.string().trim().minLength(3).maxLength(1000),
  })
)

const snackList = () =>
  vine
    .array(
      vine.object({
        snackId: vine.number().positive().withoutDecimals(),
        quantity: vine.number().min(1).max(10).withoutDecimals(),
      })
    )
    .maxLength(20)
    .distinct('snackId')

export const createSnackOrderValidator = vine.compile(
  vine.object({
    cinemaId: vine.number().positive(),
    snacks: snackList().minLength(1),
    couponCode: vine.string().trim().maxLength(32).nullable().optional(),
  })
)

export const createReservationValidator = vine.compile(
  vine.object({
    showtimeId: vine.number().positive(),
    seatIds: vine.array(vine.number().positive()).minLength(1).maxLength(10),
    snacks: snackList().optional(),
    couponCode: vine.string().trim().maxLength(32).nullable().optional(),
  })
)

export const createCinemaValidator = vine.compile(
  vine.object({
    name: vine.string().trim().minLength(2).maxLength(150),
    address: vine.string().trim().minLength(4).maxLength(255),
    city: vine.string().trim().minLength(2).maxLength(100),
    phone: vine.string().trim().maxLength(30).nullable().optional(),
  })
)

export const createRoomValidator = vine.compile(
  vine.object({
    cinemaId: vine.number().positive(),
    name: vine.string().trim().minLength(2).maxLength(100),
    roomType: vine.enum(['standard', 'vip', 'imax', '3d'] as const),
    totalRows: vine.number().min(1).max(12).optional(),
    seatsPerRow: vine.number().min(2).max(16).optional(),
  })
)

export const createShowtimeValidator = vine.compile(
  vine.object({
    movieId: vine.number().positive(),
    roomId: vine.number().positive(),
    startsAt: isoDateTime(),
    language: vine.enum(['SUB', 'DOB'] as const),
    format: vine.enum(['2D', '3D', 'IMAX', 'VIP'] as const),
    price: vine.number().positive(),
  })
)
