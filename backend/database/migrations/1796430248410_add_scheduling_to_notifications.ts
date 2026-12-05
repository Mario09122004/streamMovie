import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'notifications'

  async up() {
    this.schema.alterTable(this.tableName, (table) => {
      table.timestamp('scheduled_for').nullable()
      table.boolean('is_delivered').notNullable().defaultTo(true)
      table.index(['user_id', 'is_delivered', 'scheduled_for'], 'notif_schedule_idx')
    })
  }

  async down() {
    this.schema.alterTable(this.tableName, (table) => {
      table.dropIndex(['user_id', 'is_delivered', 'scheduled_for'], 'notif_schedule_idx')
      table.dropColumn('is_delivered')
      table.dropColumn('scheduled_for')
    })
  }
}

