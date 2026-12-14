import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.table('reservations', (table) => {
      table
        .decimal('discount_percentage', 5, 2)
        .notNullable()
        .defaultTo(0)
      table.decimal('discount_amount', 8, 2).notNullable().defaultTo(0)
    })
  }

  async down() {
    this.schema.table('reservations', (table) => {
      table.dropColumn('discount_percentage')
      table.dropColumn('discount_amount')
    })
  }
}
