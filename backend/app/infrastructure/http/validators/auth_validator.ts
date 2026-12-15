import vine from '@vinejs/vine'

export const registerValidator = vine.compile(
  vine.object({
    fullName: vine.string().trim().minLength(2).maxLength(120),
    email: vine.string().trim().email().maxLength(254),
    password: vine.string().minLength(6).maxLength(100),
    phone: vine.string().trim().maxLength(30).optional().nullable(),
  })
)

export const loginValidator = vine.compile(
  vine.object({
    email: vine.string().trim().email(),
    password: vine.string().minLength(1),
  })
)

export const requestPasswordResetValidator = vine.compile(
  vine.object({ email: vine.string().trim().email().maxLength(254) })
)

export const resetPasswordValidator = vine.compile(
  vine.object({
    token: vine.string().trim().minLength(32).maxLength(128),
    password: vine.string().minLength(6).maxLength(100),
  })
)
