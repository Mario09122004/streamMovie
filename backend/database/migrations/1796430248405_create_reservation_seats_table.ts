import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'reservation_seats'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('reservation_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('reservations')
        .onDelete('CASCADE')
      table
        .integer('showtime_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('showtimes')
        .onDelete('CASCADE')
      table
        .integer('seat_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('seats')
        .onDelete('CASCADE')
      table.decimal('price', 8, 2).notNullable()

      table.unique(['showtime_id', 'seat_id'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

