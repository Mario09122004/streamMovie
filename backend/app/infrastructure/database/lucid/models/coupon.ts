import { DateTime } from 'luxon'
import { BaseModel, column } from '@adonisjs/lucid/orm'
export type CouponType = 'percentage' | 'fixed'
export default class Coupon extends BaseModel {
  @column({ isPrimary: true }) declare id: number
  @column() declare code: string
  @column() declare type: CouponType
  @column({ consume: (v: unknown) => Number(v) }) declare value: number
  @column({ consume: (v: unknown) => Number(v) }) declare minimumPurchase: number
  @column.dateTime() declare startsAt: DateTime | null
  @column.dateTime() declare expiresAt: DateTime | null
  @column() declare maxUses: number | null
  @column() declare usedCount: number
  @column() declare isActive: boolean
  @column.dateTime({ autoCreate: true }) declare createdAt: DateTime
  @column.dateTime({ autoCreate: true, autoUpdate: true }) declare updatedAt: DateTime | null
}
