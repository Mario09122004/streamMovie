import vine from '@vinejs/vine'

export const createPlanValidator = vine.compile(
  vine.object({
    showtimeIds: vine.array(vine.number().positive()).minLength(2).maxLength(5).distinct(),
  })
)

export const votePlanValidator = vine.compile(
  vine.object({
    showtimeId: vine.number().positive(),
  })
)
