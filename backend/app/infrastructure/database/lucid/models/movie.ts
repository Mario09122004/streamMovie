import { DateTime } from 'luxon'
import { BaseModel, column, computed, hasMany, manyToMany } from '@adonisjs/lucid/orm'
import type { HasMany, ManyToMany } from '@adonisjs/lucid/types/relations'
import type { MovieStatus } from '#core/domain/entities/movie_entity'
import Genre from '#models/genre'
import Review from '#models/review'
import Showtime from '#models/showtime'
import Favorite from '#models/favorite'
import Event from '#models/event'

export default class Movie extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare tmdbId: number | null

  @column()
  declare title: string

  @column()
  declare synopsis: string

  @column()
  declare posterUrl: string | null

  @column()
  declare backdropUrl: string | null

  @column()
  declare classification: string

  @column()
  declare durationMinutes: number

  @column.date()
  declare releaseDate: DateTime

  @column()
  declare releaseYear: number

  @column()
  declare trailerUrl: string | null

  @column({ consume: (v: unknown) => (v === null || v === undefined ? 0 : Number(v)) })
  declare tmdbRating: number

  @column()
  declare status: MovieStatus

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isFeatured: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @computed()
  get formattedDuration(): string {
    const mins = this.durationMinutes || 0
    const hours = Math.floor(mins / 60)
    const remaining = mins % 60
    return hours <= 0 ? `${remaining} min` : `${hours}h ${remaining.toString().padStart(2, '0')}m`
  }

  @manyToMany(() => Genre, { pivotTable: 'movie_genres', pivotTimestamps: true })
  declare genres: ManyToMany<typeof Genre>

  @hasMany(() => Review)
  declare reviews: HasMany<typeof Review>

  @hasMany(() => Showtime)
  declare showtimes: HasMany<typeof Showtime>

  @hasMany(() => Favorite)
  declare favorites: HasMany<typeof Favorite>

  @hasMany(() => Event)
  declare events: HasMany<typeof Event>
}

