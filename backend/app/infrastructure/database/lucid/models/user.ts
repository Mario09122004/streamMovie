import { DateTime } from 'luxon'
import { BaseModel, column, hasMany } from '@adonisjs/lucid/orm'
import type { HasMany } from '@adonisjs/lucid/types/relations'
import { DbAccessTokensProvider } from '@adonisjs/auth/access_tokens'
import type { UserRole } from '#core/domain/entities/user_entity'
import Favorite from '#models/favorite'
import Review from '#models/review'
import Reservation from '#models/reservation'
import Notification from '#models/notification'

export default class User extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare fullName: string | null

  @column()
  declare email: string

  @column({ serializeAs: null })
  declare password: string

  @column({ serializeAs: null })
  declare passwordResetTokenHash: string | null

  @column.dateTime({ serializeAs: null })
  declare passwordResetExpiresAt: DateTime | null

  @column()
  declare role: UserRole

  @column()
  declare phone: string | null

  @column()
  declare avatarUrl: string | null

  @column({
    prepare: (value: number[] | null) => (value ? JSON.stringify(value) : null),
    consume: (value: unknown): number[] => {
      if (!value) return []
      if (Array.isArray(value)) return value.map(Number)
      if (typeof value === 'string') {
        try {
          const parsed = JSON.parse(value)
          return Array.isArray(parsed) ? parsed.map(Number) : []
        } catch {
          return []
        }
      }
      return []
    },
  })
  declare preferredGenres: number[]

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @hasMany(() => Favorite)
  declare favorites: HasMany<typeof Favorite>

  @hasMany(() => Review)
  declare reviews: HasMany<typeof Review>

  @hasMany(() => Reservation)
  declare reservations: HasMany<typeof Reservation>

  @hasMany(() => Notification)
  declare notifications: HasMany<typeof Notification>

  static accessTokens = DbAccessTokensProvider.forModel(User, { expiresIn: '7 days' })
}
