import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'notifications'

  async up() {
    this.schema.alterTable(this.tableName, (table) => {
      table
        .enum('type', ['release', 'event', 'reservation', 'promo', 'premiere', 'reminder'])
        .notNullable()
        .defaultTo('release')
        .alter()
    })
  }

  async down() {
    this.schema.alterTable(this.tableName, (table) => {
      table
        .enum('type', ['release', 'event', 'reservation', 'promo'])
        .notNullable()
        .defaultTo('release')
        .alter()
    })
  }
}

