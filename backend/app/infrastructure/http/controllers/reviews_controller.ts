import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createReviewValidator, updateReviewValidator } from '#validators/booking_validator'

@inject()
export default class ReviewsController {
  constructor(private readonly container: AppContainer) {}

  async index({ request, response }: HttpContext) {
    const movieId = Number(request.input('movie_id')) || undefined
    const data = await this.container.listReviews.execute(movieId)
    return response.ok({ data })
  }

  async store({ auth, request, response }: HttpContext) {
    const payload = await request.validateUsing(createReviewValidator)
    const data = await this.container.createReview.execute(
      auth.getUserOrFail().id,
      payload.movieId,
      payload.rating,
      payload.comment
    )
    return response.created({ message: 'Reseña publicada correctamente.', data })
  }

  async update({ auth, params, request, response }: HttpContext) {
    const payload = await request.validateUsing(updateReviewValidator)
    const data = await this.container.updateReview.execute(
      Number(params.id),
      auth.getUserOrFail().id,
      payload.rating,
      payload.comment
    )
    return response.ok({ message: 'Reseña actualizada correctamente.', data })
  }

  async destroy({ auth, params, response }: HttpContext) {
    const user = auth.getUserOrFail()
    await this.container.deleteReview.execute(Number(params.id), user.id, user.role === 'admin')
    return response.ok({ message: 'Reseña eliminada.' })
  }
}

