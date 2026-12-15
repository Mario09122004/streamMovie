import { DateTime } from 'luxon'
import { BaseModel, belongsTo, column, hasMany } from '@adonisjs/lucid/orm'
import type { BelongsTo, HasMany } from '@adonisjs/lucid/types/relations'
import type { ReservationStatus } from '#core/domain/entities/booking_entity'
import User from '#models/user'
import Showtime from '#models/showtime'
import ReservationSeat from '#models/reservation_seat'
import ReservationSnack from '#models/reservation_snack'
import Cinema from '#models/cinema'

export default class Reservation extends BaseModel {
  @column({ isPrimary: true })
  declare id: number

  @column()
  declare userId: number

  @column()
  declare showtimeId: number | null

  /** Solo en pedidos de dulcería sin función. */
  @column()
  declare cinemaId: number | null

  @column()
  declare reservationCode: string

  @column()
  declare couponCode: string | null

  @column({ consume: (v: unknown) => (v === null || v === undefined ? 0 : Number(v)) })
  declare totalAmount: number

  @column()
  declare status: ReservationStatus

  @column({ consume: (v: unknown) => Number(v) })
  declare discountPercentage: number

  @column({ consume: (v: unknown) => Number(v) })
  declare discountAmount: number

  @column.dateTime()
  declare validatedAt: DateTime | null

  @column()
  declare validatedBy: number | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => User)
  declare user: BelongsTo<typeof User>

  @belongsTo(() => Cinema)
  declare cinema: BelongsTo<typeof Cinema>

  @belongsTo(() => Showtime)
  declare showtime: BelongsTo<typeof Showtime>

  @hasMany(() => ReservationSeat)
  declare reservationSeats: HasMany<typeof ReservationSeat>

  @hasMany(() => ReservationSnack)
  declare reservationSnacks: HasMany<typeof ReservationSnack>
}
