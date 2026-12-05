import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import type { NotificationType } from '#core/domain/entities/social_entity'
import User from '#models/user'
import Movie from '#models/movie'

export default class Notification extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare userId: number | null

  @column()
  declare title: string

  @column()
  declare message: string

  @column()
  declare type: NotificationType

  @column()
  declare relatedMovieId: number | null

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isRead: boolean

  @column.dateTime()
  declare scheduledFor: DateTime | null

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isDelivered: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => User)
  declare user: BelongsTo<typeof User>

  @belongsTo(() => Movie, { foreignKey: 'relatedMovieId' })
  declare relatedMovie: BelongsTo<typeof Movie>
}

