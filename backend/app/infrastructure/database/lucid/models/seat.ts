import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column, hasMany } from '@adonisjs/lucid/orm'
import type { BelongsTo, HasMany } from '@adonisjs/lucid/types/relations'
import type { SeatType } from '#core/domain/entities/cinema_entity'
import Room from '#models/room'
import ReservationSeat from '#models/reservation_seat'

export default class Seat extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare roomId: number

  @column()
  declare rowLabel: string

  @column()
  declare seatNumber: number

  @column()
  declare seatCode: string

  @column()
  declare seatType: SeatType

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Room)
  declare room: BelongsTo<typeof Room>

  @hasMany(() => ReservationSeat)
  declare reservationSeats: HasMany<typeof ReservationSeat>
}

