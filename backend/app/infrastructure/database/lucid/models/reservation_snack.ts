import { BaseModel, belongsTo, column } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import Snack from '#models/snack'

export default class ReservationSnack extends BaseModel {
  static selfAssignPrimaryKey = false

  @column({ isPrimary: true })
  declare id: number

  @column()
  declare reservationId: number

  @column()
  declare snackId: number

  @column()
  declare quantity: number

  @column({ consume: (v: unknown) => Number(v) })
  declare unitPrice: number

  @belongsTo(() => Snack)
  declare snack: BelongsTo<typeof Snack>
}
