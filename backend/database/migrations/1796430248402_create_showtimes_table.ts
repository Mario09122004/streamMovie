import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'showtimes'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('movie_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('movies')
        .onDelete('CASCADE')
      table
        .integer('room_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('rooms')
        .onDelete('CASCADE')
      table.dateTime('starts_at').notNullable()
      table.enum('language', ['SUB', 'DOB']).notNullable().defaultTo('SUB')
      table.enum('format', ['2D', '3D', 'IMAX', 'VIP']).notNullable().defaultTo('2D')
      table.decimal('price', 8, 2).notNullable().defaultTo(85.0)
      table.boolean('is_active').notNullable().defaultTo(true)

      table.index(['movie_id', 'starts_at'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

