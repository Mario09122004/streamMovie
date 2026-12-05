import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import Reservation from '#models/reservation'
import Showtime from '#models/showtime'
import Seat from '#models/seat'

export default class ReservationSeat extends BaseModel {
  static table = 'reservation_seats'

  @column({ isPrimary: true })
  declare id: number

  @column()
  declare reservationId: number

  @column()
  declare showtimeId: number

  @column()
  declare seatId: number

  @column({ consume: (v: unknown) => (v === null || v === undefined ? 0 : Number(v)) })
  declare price: number

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Reservation)
  declare reservation: BelongsTo<typeof Reservation>

  @belongsTo(() => Showtime)
  declare showtime: BelongsTo<typeof Showtime>

  @belongsTo(() => Seat)
  declare seat: BelongsTo<typeof Seat>
}

