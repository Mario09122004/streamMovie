import vine from '@vinejs/vine'
import { DateTime } from 'luxon'

const rule = vine.createRule((value, _, field) => {
  if (typeof value !== 'string') return
  if (!value.includes('T') || !DateTime.fromISO(value).isValid) {
    field.report('{{ field }} debe ser una fecha y hora ISO 8601 válida', 'isoDateTime', field)
  }
})

export const isoDateTime = () => vine.string().trim().use(rule())
