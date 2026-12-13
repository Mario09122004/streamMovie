import { BaseSchema } from '@adonisjs/lucid/schema'

/** Un pedido solo de dulcería no tiene función, pero sí sucursal donde recogerlo. */
export default class extends BaseSchema {
  async up() {
    this.schema.raw('ALTER TABLE reservations MODIFY showtime_id INT UNSIGNED NULL')
    this.schema.alterTable('reservations', (table) => {
      table.integer('cinema_id').unsigned().nullable()
      table.foreign('cinema_id').references('cinemas.id').onDelete('SET NULL')
    })
  }

  async down() {
    this.schema.alterTable('reservations', (table) => {
      table.dropForeign(['cinema_id'])
      table.dropColumn('cinema_id')
    })
    this.schema.raw('DELETE FROM reservations WHERE showtime_id IS NULL')
    this.schema.raw('ALTER TABLE reservations MODIFY showtime_id INT UNSIGNED NOT NULL')
  }
}
