import vine from '@vinejs/vine'

export const validateTicketValidator = vine.compile(
  vine.object({
    reservationCode: vine.string().trim().minLength(4).maxLength(64),
  })
)

