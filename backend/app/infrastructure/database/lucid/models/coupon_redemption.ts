import { BaseModel, column } from '@adonisjs/lucid/orm'
export default class CouponRedemption extends BaseModel {
  @column({ isPrimary: true }) declare id: number
  @column() declare couponId: number
  @column() declare userId: number
  @column() declare reservationId: number
}
