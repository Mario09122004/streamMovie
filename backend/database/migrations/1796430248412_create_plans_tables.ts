import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.createTable('plans', (table) => {
      table.increments('id')
      table.string('code', 8).notNullable().unique()
      table.integer('owner_id').unsigned().notNullable()
      table.foreign('owner_id').references('users.id').onDelete('CASCADE')
      table.integer('movie_id').unsigned().notNullable()
      table.foreign('movie_id').references('movies.id').onDelete('CASCADE')
      table.timestamp('created_at').notNullable().defaultTo(this.now())
    })

    this.schema.createTable('plan_showtimes', (table) => {
      table.integer('plan_id').unsigned().notNullable()
      table.foreign('plan_id').references('plans.id').onDelete('CASCADE')
      table.integer('showtime_id').unsigned().notNullable()
      table.foreign('showtime_id').references('showtimes.id').onDelete('CASCADE')
      table.primary(['plan_id', 'showtime_id'])
    })

    // Un voto por persona y plan; votar de nuevo lo cambia.
    this.schema.createTable('plan_votes', (table) => {
      table.integer('plan_id').unsigned().notNullable()
      table.foreign('plan_id').references('plans.id').onDelete('CASCADE')
      table.integer('user_id').unsigned().notNullable()
      table.foreign('user_id').references('users.id').onDelete('CASCADE')
      table.integer('showtime_id').unsigned().notNullable()
      table.foreign('showtime_id').references('showtimes.id').onDelete('CASCADE')
      table.primary(['plan_id', 'user_id'])
    })
  }

  async down() {
    this.schema.dropTable('plan_votes')
    this.schema.dropTable('plan_showtimes')
    this.schema.dropTable('plans')
  }
}
