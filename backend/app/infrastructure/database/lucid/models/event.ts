import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import type { EventType } from '#core/domain/entities/cinema_entity'
import Cinema from '#models/cinema'
import Movie from '#models/movie'

export default class Event extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare title: string

  @column()
  declare description: string

  @column()
  declare eventType: EventType

  @column()
  declare cinemaId: number | null

  @column()
  declare movieId: number | null

  @column.dateTime()
  declare eventDate: DateTime

  @column()
  declare imageUrl: string | null

  @column({ consume: (v: unknown) => (v === null || v === undefined ? 0 : Number(v)) })
  declare price: number

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isActive: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Cinema)
  declare cinema: BelongsTo<typeof Cinema>

  @belongsTo(() => Movie)
  declare movie: BelongsTo<typeof Movie>
}

