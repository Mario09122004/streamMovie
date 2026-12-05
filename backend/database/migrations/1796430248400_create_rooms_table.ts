import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'rooms'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('cinema_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('cinemas')
        .onDelete('CASCADE')
      table.string('name', 100).notNullable()
      table
        .enum('room_type', ['standard', 'vip', 'imax', '3d'])
        .notNullable()
        .defaultTo('standard')
      table.integer('total_rows').unsigned().notNullable().defaultTo(6)
      table.integer('seats_per_row').unsigned().notNullable().defaultTo(8)

      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

