import vine from '@vinejs/vine'
import { isoDateTime } from '#validators/iso_date_time'

export const couponValidator = vine.compile(vine.object({
  code: vine.string().trim().minLength(3).maxLength(32),
  type: vine.enum(['percentage', 'fixed'] as const),
  value: vine.number().positive(),
  minimumPurchase: vine.number().min(0).optional(),
  startsAt: isoDateTime().nullable().optional(),
  expiresAt: isoDateTime().nullable().optional(),
  maxUses: vine.number().positive().withoutDecimals().nullable().optional(),
  isActive: vine.boolean().optional(),
}))

export const couponUpdateValidator = vine.compile(vine.object({
  code: vine.string().trim().minLength(3).maxLength(32).optional(),
  type: vine.enum(['percentage', 'fixed'] as const).optional(),
  value: vine.number().positive().optional(),
  minimumPurchase: vine.number().min(0).optional(),
  startsAt: isoDateTime().nullable().optional(),
  expiresAt: isoDateTime().nullable().optional(),
  maxUses: vine.number().positive().withoutDecimals().nullable().optional(),
  isActive: vine.boolean().optional(),
}))
