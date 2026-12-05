import vine from '@vinejs/vine'

export const createReminderValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(2).maxLength(200),
    message: vine.string().trim().minLength(2).maxLength(500),
    relatedMovieId: vine.number().positive().optional(),
    scheduledFor: vine.string().trim().minLength(10).optional(),
    scheduledTitle: vine.string().trim().minLength(2).maxLength(200).optional(),
    scheduledMessage: vine.string().trim().minLength(2).maxLength(500).optional(),
  })
)
