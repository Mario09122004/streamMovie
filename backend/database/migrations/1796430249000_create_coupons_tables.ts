import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.alterTable('reservations', (table) => {
      table.string('coupon_code', 32).nullable()
    })
    this.schema.createTable('coupons', (table) => {
      table.increments('id')
      table.string('code', 32).notNullable().unique()
      table.enum('type', ['percentage', 'fixed']).notNullable()
      table.decimal('value', 8, 2).notNullable()
      table.decimal('minimum_purchase', 8, 2).notNullable().defaultTo(0)
      table.timestamp('starts_at', { useTz: true }).nullable()
      table.timestamp('expires_at', { useTz: true }).nullable()
      table.integer('max_uses').nullable()
      table.integer('used_count').notNullable().defaultTo(0)
      table.boolean('is_active').notNullable().defaultTo(true)
      table.timestamp('created_at', { useTz: true })
      table.timestamp('updated_at', { useTz: true })
    })
    this.schema.createTable('coupon_redemptions', (table) => {
      table.increments('id')
      table.integer('coupon_id').unsigned().notNullable().references('id').inTable('coupons').onDelete('CASCADE')
      table.integer('user_id').unsigned().notNullable().references('id').inTable('users').onDelete('CASCADE')
      table.integer('reservation_id').unsigned().notNullable().references('id').inTable('reservations').onDelete('CASCADE')
      table.timestamp('created_at', { useTz: true })
      table.unique(['coupon_id', 'user_id'])
    })
  }
  async down() {
    this.schema.alterTable('reservations', (table) => {
      table.dropColumn('coupon_code')
    })
    this.schema.dropTable('coupon_redemptions')
    this.schema.dropTable('coupons')
  }
}
