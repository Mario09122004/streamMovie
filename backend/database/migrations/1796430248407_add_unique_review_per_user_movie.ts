import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'reviews'

  async up() {
    await this.db.rawQuery(`
      DELETE r1 FROM reviews r1
      INNER JOIN reviews r2
        ON r1.user_id = r2.user_id
        AND r1.movie_id = r2.movie_id
        AND (
          r1.created_at < r2.created_at
          OR (r1.created_at = r2.created_at AND r1.id < r2.id)
        )
    `)

    this.schema.alterTable(this.tableName, (table) => {
      table.unique(['user_id', 'movie_id'], 'reviews_user_movie_unique')
    })
  }

  async down() {
    this.schema.alterTable(this.tableName, (table) => {
      table.dropUnique(['user_id', 'movie_id'], 'reviews_user_movie_unique')
    })
  }
}

