import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import type { MovieStatus } from '#core/domain/entities/movie_entity'
import { AppContainer } from '#infrastructure/container/app_container'

@inject()
export default class MoviesController {
  constructor(private readonly container: AppContainer) {}

  async genres({ response }: HttpContext) {
    const data = await this.container.listGenres.execute()
    return response.ok({ data })
  }

  async index({ request, response }: HttpContext) {
    const rawStatus = request.input('status')
    const status = ['now_playing', 'upcoming', 'archived'].includes(rawStatus)
      ? (rawStatus as MovieStatus)
      : undefined
    const result = await this.container.listMovies.execute({
      search: (request.input('search') ?? request.input('q') ?? '').toString().trim() || undefined,
      year: Number(request.input('year')) || undefined,
      genreId: Number(request.input('genre_id')) || undefined,
      status,
      featured: request.input('featured') === 'true' || request.input('featured') === '1',
      sort: request.input('sort'),
      page: Number(request.input('page', 1)) || 1,
      limit: Number(request.input('limit', 25)) || 25,
    })
    return response.ok(result)
  }

  async upcoming({ response }: HttpContext) {
    const data = await this.container.listUpcomingMovies.execute()
    return response.ok({ data })
  }

  async search(ctx: HttpContext) {
    return this.index(ctx)
  }

  async show({ params, auth, response }: HttpContext) {
    const userId = (await auth.check()) ? auth.user?.id : null
    const data = await this.container.getMovieDetails.execute(Number(params.id), userId)
    return response.ok({ data })
  }

  async recommendations({ auth, response }: HttpContext) {
    const userId = (await auth.check()) ? auth.user?.id : null
    const data = await this.container.listRecommendations.execute(userId)
    return response.ok({ data })
  }
}

