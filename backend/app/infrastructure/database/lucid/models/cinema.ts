import { DateTime } from 'luxon'
import { BaseModel, column, hasMany } from '@adonisjs/lucid/orm'
import type { HasMany } from '@adonisjs/lucid/types/relations'
import Room from '#models/room'
import Event from '#models/event'

export default class Cinema extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare name: string

  @column()
  declare address: string

  @column()
  declare city: string

  @column({ consume: (v: unknown) => (v === null || v === undefined ? null : Number(v)) })
  declare latitude: number | null

  @column({ consume: (v: unknown) => (v === null || v === undefined ? null : Number(v)) })
  declare longitude: number | null

  @column()
  declare phone: string | null

  @column()
  declare imageUrl: string | null

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isActive: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @hasMany(() => Room)
  declare rooms: HasMany<typeof Room>

  @hasMany(() => Event)
  declare events: HasMany<typeof Event>
}

