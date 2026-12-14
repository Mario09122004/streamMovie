import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.createTable('memberships', (table) => {
      table.increments('id')
      table.string('name', 80).notNullable().unique()
      table.string('description', 160).notNullable()
      table.decimal('price', 8, 2).notNullable()
      table.integer('duration_months').notNullable().defaultTo(1)
      table.decimal('discount_percentage', 5, 2).notNullable().defaultTo(0)
      table.json('benefits').notNullable()
      table.boolean('is_active').notNullable().defaultTo(true)
      table.timestamp('created_at', { useTz: true })
      table.timestamp('updated_at', { useTz: true })
    })

    // Catálogo inicial de membresías
    this.defer(async (db) => {
      await db.table('memberships').multiInsert([
        {
          name: 'CineHUB Plata',
          description: 'Descuento del 10 % en boletos y dulcería.',
          price: 99,
          duration_months: 1,
          discount_percentage: 10,
          benefits: JSON.stringify(['descuento_boletos', 'descuento_dulceria']),
          is_active: true,
        },
        {
          name: 'CineHUB Oro',
          description: 'Descuento del 15 % en boletos, dulcería 2×1 en estrenos.',
          price: 149,
          duration_months: 1,
          discount_percentage: 15,
          benefits: JSON.stringify(['descuento_boletos', 'descuento_dulceria', 'prelacion_estrenos']),
          is_active: true,
        },
        {
          name: 'CineHUB Diamante',
          description: 'Descuento del 20 %, dulcería gratis los martes y prelación en estrenos.',
          price: 199,
          duration_months: 1,
          discount_percentage: 20,
          benefits: JSON.stringify([
            'descuento_boletos',
            'descuento_dulceria',
            'prelacion_estrenos',
            'dulceria_martes_gratis',
          ]),
          is_active: true,
        },
      ])
    })
  }

  async down() {
    this.schema.dropTable('memberships')
  }
}
