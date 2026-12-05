import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createFavoriteValidator } from '#validators/booking_validator'

@inject()
export default class FavoritesController {
  constructor(private readonly container: AppContainer) {}

  async index({ auth, response }: HttpContext) {
    const data = await this.container.listFavorites.execute(auth.getUserOrFail().id)
    return response.ok({ data })
  }

  async store({ auth, request, response }: HttpContext) {
    const { movieId } = await request.validateUsing(createFavoriteValidator)
    const data = await this.container.addFavorite.execute(auth.getUserOrFail().id, movieId)
    return response.created({ message: 'Película agregada a favoritos.', data })
  }

  async destroy({ auth, params, response }: HttpContext) {
    await this.container.removeFavorite.execute(auth.getUserOrFail().id, Number(params.id))
    return response.ok({ message: 'Película eliminada de favoritos.' })
  }
}

