import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'reservations'

  async up() {
    await this.db.rawQuery(
      "ALTER TABLE reservations MODIFY COLUMN status ENUM('confirmed', 'cancelled', 'validated') NOT NULL DEFAULT 'confirmed'"
    )

    this.schema.alterTable(this.tableName, (table) => {
      table.timestamp('validated_at').nullable()
      table
        .integer('validated_by')
        .unsigned()
        .nullable()
        .references('id')
        .inTable('users')
        .onDelete('SET NULL')
    })
  }

  async down() {
    this.schema.alterTable(this.tableName, (table) => {
      table.dropForeign(['validated_by'])
      table.dropColumn('validated_by')
      table.dropColumn('validated_at')
    })

    await this.db.rawQuery(
      "UPDATE reservations SET status = 'confirmed' WHERE status = 'validated'"
    )
    await this.db.rawQuery(
      "ALTER TABLE reservations MODIFY COLUMN status ENUM('confirmed', 'cancelled') NOT NULL DEFAULT 'confirmed'"
    )
  }
}

