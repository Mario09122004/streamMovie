import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'users'

  async up() {
    this.schema.alterTable(this.tableName, (table) => {
      table.string('password_reset_token_hash', 128).nullable().index()
      table.timestamp('password_reset_expires_at').nullable()
    })
  }

  async down() {
    this.schema.alterTable(this.tableName, (table) => {
      table.dropColumn('password_reset_token_hash')
      table.dropColumn('password_reset_expires_at')
    })
  }
}
