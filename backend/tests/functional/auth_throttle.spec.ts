// En las pruebas, leer directo de un await es más claro.

import { test } from '@japa/runner'

test.group('Límite de intentos', () => {
  // Cuerpo vacío: la validación rechaza antes de tocar la base de datos.
  test('el undécimo intento de login en un minuto se rechaza', async ({ client }) => {
    for (let attempt = 0; attempt < 10; attempt++) {
      const response = await client.post('/api/v1/auth/login').json({})
      response.assertStatus(422)
    }
    const blocked = await client.post('/api/v1/auth/login').json({})
    blocked.assertStatus(429)
  })
})
