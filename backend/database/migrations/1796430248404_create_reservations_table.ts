import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'reservations'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('user_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('users')
        .onDelete('CASCADE')
      table
        .integer('showtime_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('showtimes')
        .onDelete('CASCADE')
      table.string('reservation_code', 32).notNullable().unique()
      table.decimal('total_amount', 10, 2).notNullable()
      table.enum('status', ['confirmed', 'cancelled']).notNullable().defaultTo('confirmed')

      table.index(['user_id', 'created_at'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

