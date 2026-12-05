import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'seats'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('room_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('rooms')
        .onDelete('CASCADE')
      table.string('row_label', 5).notNullable()
      table.integer('seat_number').unsigned().notNullable()
      table.string('seat_code', 10).notNullable()
      table
        .enum('seat_type', ['standard', 'vip', 'accessible'])
        .notNullable()
        .defaultTo('standard')

      table.unique(['room_id', 'seat_code'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

