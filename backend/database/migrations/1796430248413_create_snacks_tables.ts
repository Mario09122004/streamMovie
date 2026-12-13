import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.createTable('snacks', (table) => {
      table.increments('id')
      table.string('name', 80).notNullable().unique()
      table.string('description', 160).notNullable()
      table.decimal('price', 8, 2).notNullable()
      table.boolean('is_active').notNullable().defaultTo(true)
    })

    this.schema.createTable('reservation_snacks', (table) => {
      table.increments('id')
      table.integer('reservation_id').unsigned().notNullable()
      table.foreign('reservation_id').references('reservations.id').onDelete('CASCADE')
      table.integer('snack_id').unsigned().notNullable()
      table.foreign('snack_id').references('snacks.id')
      table.integer('quantity').unsigned().notNullable()
      // Precio al momento de comprar: cambiar el catálogo no altera boletos viejos.
      table.decimal('unit_price', 8, 2).notNullable()
      table.unique(['reservation_id', 'snack_id'])
    })

    // El catálogo inicial va aquí para que también lo reciban las bases que ya existen.
    this.defer(async (db) => {
      await db.table('snacks').multiInsert(
        [
          ['Palomitas grandes', 'Mantequilla o naturales', 95],
          ['Palomitas medianas', 'Mantequilla o naturales', 75],
          ['Refresco grande', '1 litro', 60],
          ['Agua embotellada', '600 ml', 30],
          ['Nachos con queso', 'Con jalapeños aparte', 80],
          ['Chocolates', 'Bolsa de 100 g', 45],
          ['Combo Pareja', 'Palomitas grandes y 2 refrescos', 190],
          ['Combo Nachos', 'Nachos y refresco', 125],
        ].map(([name, description, price]) => ({ name, description, price }))
      )
    })
  }

  async down() {
    this.schema.dropTable('reservation_snacks')
    this.schema.dropTable('snacks')
  }
}
