import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createCinemaValidator, createRoomValidator } from '#validators/booking_validator'

@inject()
export default class CinemasController {
  constructor(private readonly container: AppContainer) {}

  async index({ response }: HttpContext) {
    const data = await this.container.listCinemas.execute()
    return response.ok({ data })
  }

  async show({ params, response }: HttpContext) {
    const data = await this.container.getCinema.execute(Number(params.id))
    return response.ok({ data })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createCinemaValidator)
    const data = await this.container.createCinema.execute(payload)
    return response.created({ message: 'Sucursal creada correctamente.', data })
  }

  async storeRoom({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createRoomValidator)
    const data = await this.container.createRoom.execute({
      ...payload,
      totalRows: payload.totalRows ?? 6,
      seatsPerRow: payload.seatsPerRow ?? 8,
    })
    return response.created({ message: 'Sala y asientos creados correctamente.', data })
  }
}

