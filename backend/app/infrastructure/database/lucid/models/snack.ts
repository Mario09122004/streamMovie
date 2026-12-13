import { BaseModel, column } from '@adonisjs/lucid/orm'

export default class Snack extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare name: string

  @column()
  declare description: string

  @column({ consume: (v: unknown) => Number(v) })
  declare price: number

  @column()
  declare isActive: boolean
}
