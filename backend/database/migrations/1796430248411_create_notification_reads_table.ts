import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'notification_reads'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table
        .integer('notification_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('notifications')
        .onDelete('CASCADE')
      table
        .integer('user_id')
        .unsigned()
        .notNullable()
        .references('id')
        .inTable('users')
        .onDelete('CASCADE')
      table.primary(['notification_id', 'user_id'])
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}
