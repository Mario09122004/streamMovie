import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createShowtimeValidator } from '#validators/booking_validator'

@inject()
export default class ShowtimesController {
  constructor(private readonly container: AppContainer) {}

  async index({ request, response }: HttpContext) {
    const rawDate = request.input('date')
    const date = typeof rawDate === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(rawDate) ? rawDate : undefined
    const data = await this.container.listShowtimes.execute({
      movieId: Number(request.input('movie_id')) || undefined,
      cinemaId: Number(request.input('cinema_id')) || undefined,
      date,
    })
    return response.ok({ data })
  }

  async show({ params, response }: HttpContext) {
    const data = await this.container.getShowtimeSeats.execute(Number(params.id))
    return response.ok({ data })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createShowtimeValidator)
    const data = await this.container.createShowtime.execute(payload)
    return response.created({ message: 'Función creada correctamente.', data })
  }
}

