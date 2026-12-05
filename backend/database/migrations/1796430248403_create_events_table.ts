import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'events'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table.string('title', 200).notNullable()
      table.text('description').notNullable()
      table
        .enum('event_type', ['festival', 'premiere', 'marathon', 'special'])
        .notNullable()
        .defaultTo('special')
      table
        .integer('cinema_id')
        .unsigned()
        .nullable()
        .references('id')
        .inTable('cinemas')
        .onDelete('SET NULL')
      table
        .integer('movie_id')
        .unsigned()
        .nullable()
        .references('id')
        .inTable('movies')
        .onDelete('SET NULL')
      table.dateTime('event_date').notNullable()
      table.string('image_url', 500).nullable()
      table.decimal('price', 8, 2).notNullable().defaultTo(0)
      table.boolean('is_active').notNullable().defaultTo(true)

      table.index(['event_date'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

