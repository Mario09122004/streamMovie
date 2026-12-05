import vine from '@vinejs/vine'

export const updateProfileValidator = vine.compile(
  vine.object({
    fullName: vine.string().trim().minLength(2).maxLength(120).optional(),
    phone: vine.string().trim().maxLength(30).nullable().optional(),
    avatarUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    preferredGenres: vine.array(vine.number().positive()).optional(),
  })
)

