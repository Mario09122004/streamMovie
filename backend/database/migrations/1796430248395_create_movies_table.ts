import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'movies'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.increments('id').notNullable()
      table.integer('tmdb_id').unsigned().nullable().unique()
      table.string('title', 255).notNullable()
      table.text('synopsis').notNullable()
      table.string('poster_url', 500).nullable()
      table.string('backdrop_url', 500).nullable()
      table.string('classification', 20).notNullable().defaultTo('B')
      table.integer('duration_minutes').unsigned().notNullable().defaultTo(120)
      table.date('release_date').notNullable()
      table.integer('release_year').unsigned().notNullable()
      table.string('trailer_url', 500).nullable()
      table.decimal('tmdb_rating', 3, 1).notNullable().defaultTo(0)
      table
        .enum('status', ['now_playing', 'upcoming', 'archived'])
        .notNullable()
        .defaultTo('now_playing')
      table.boolean('is_featured').notNullable().defaultTo(false)

      table.index(['status', 'is_featured'])
      table.index(['release_year'])

      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}

