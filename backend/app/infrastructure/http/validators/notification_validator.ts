import vine from '@vinejs/vine'
import { isoDateTime } from '#validators/iso_date_time'

export const createReminderValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(2).maxLength(200),
    message: vine.string().trim().minLength(2).maxLength(500),
    relatedMovieId: vine.number().positive().optional(),
    scheduledFor: isoDateTime().optional(),
    scheduledTitle: vine.string().trim().minLength(2).maxLength(200).optional(),
    scheduledMessage: vine.string().trim().minLength(2).maxLength(500).optional(),
  })
)
