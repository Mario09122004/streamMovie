import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column, hasMany } from '@adonisjs/lucid/orm'
import type { BelongsTo, HasMany } from '@adonisjs/lucid/types/relations'
import type { ShowtimeFormat, ShowtimeLanguage } from '#core/domain/entities/cinema_entity'
import Movie from '#models/movie'
import Room from '#models/room'
import Reservation from '#models/reservation'
import ReservationSeat from '#models/reservation_seat'

export default class Showtime extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare movieId: number

  @column()
  declare roomId: number

  @column.dateTime()
  declare startsAt: DateTime

  @column()
  declare language: ShowtimeLanguage

  @column()
  declare format: ShowtimeFormat

  @column({ consume: (v: unknown) => (v === null || v === undefined ? 0 : Number(v)) })
  declare price: number

  @column({ consume: (v: unknown) => Boolean(v) })
  declare isActive: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Movie)
  declare movie: BelongsTo<typeof Movie>

  @belongsTo(() => Room)
  declare room: BelongsTo<typeof Room>

  @hasMany(() => Reservation)
  declare reservations: HasMany<typeof Reservation>

  @hasMany(() => ReservationSeat)
  declare reservationSeats: HasMany<typeof ReservationSeat>
}

