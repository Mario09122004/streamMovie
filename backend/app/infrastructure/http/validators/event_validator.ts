import vine from '@vinejs/vine'
import { isoDateTime } from '#validators/iso_date_time'

export const createEventValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(3).maxLength(200),
    description: vine.string().trim().minLength(5),
    eventType: vine.enum(['festival', 'premiere', 'marathon', 'special'] as const),
    cinemaId: vine.number().positive().nullable().optional(),
    movieId: vine.number().positive().nullable().optional(),
    eventDate: isoDateTime(),
    imageUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    price: vine.number().min(0).optional(),
    isActive: vine.boolean().optional(),
  })
)

export const updateEventValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(3).maxLength(200).optional(),
    description: vine.string().trim().minLength(5).optional(),
    eventType: vine.enum(['festival', 'premiere', 'marathon', 'special'] as const).optional(),
    cinemaId: vine.number().positive().nullable().optional(),
    movieId: vine.number().positive().nullable().optional(),
    eventDate: isoDateTime().optional(),
    imageUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    price: vine.number().min(0).optional(),
    isActive: vine.boolean().optional(),
  })
)

