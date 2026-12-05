import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import Movie from '#models/movie'
import Genre from '#models/genre'

export default class MovieGenre extends BaseModel {
  static table = 'movie_genres'

  @column({ isPrimary: true })
  declare id: number

  @column()
  declare movieId: number

  @column()
  declare genreId: number

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Movie)
  declare movie: BelongsTo<typeof Movie>

  @belongsTo(() => Genre)
  declare genre: BelongsTo<typeof Genre>
}

