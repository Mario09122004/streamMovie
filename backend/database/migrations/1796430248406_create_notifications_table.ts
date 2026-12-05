import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'notifications'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table
        .integer('user_id')
        .unsigned()
        .nullable()
        .references('id')
        .inTable('users')
        .onDelete('CASCADE')
      table.string('title', 200).notNullable()
      table.text('message').notNullable()
      table
        .enum('type', ['release', 'event', 'reservation', 'promo'])
        .notNullable()
        .defaultTo('release')
      table
        .integer('related_movie_id')
        .unsigned()
        .nullable()
        .references('id')
        .inTable('movies')
        .onDelete('SET NULL')
      table.boolean('is_read').notNullable().defaultTo(false)

      table.index(['user_id', 'is_read'])
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

