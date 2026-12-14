import vine from '@vinejs/vine'

export const subscribeMembershipValidator = vine.compile(
  vine.object({
    membershipId: vine.number().positive().withoutDecimals(),
  })
)

export const extendMembershipValidator = vine.compile(
  vine.object({
    membershipId: vine.number().positive().withoutDecimals(),
  })
)
