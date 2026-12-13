import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import {
  createMovieValidator,
  importTmdbMovieValidator,
  updateMovieValidator,
} from '#validators/movie_validator'
import { validateTicketValidator } from '#validators/validate_ticket_validator'

@inject()
export default class AdminController {
  constructor(private readonly container: AppContainer) {}

  async searchTmdb({ request, response }: HttpContext) {
    const data = await this.container.searchTmdb.execute((request.input('q') ?? '').toString())
    return response.ok({ data })
  }

  async importTmdbMovie({ request, response }: HttpContext) {
    const payload = await request.validateUsing(importTmdbMovieValidator)
    const data = await this.container.importTmdbMovie.execute(payload)
    return response.created({ message: 'Película importada desde TMDB correctamente.', data })
  }

  async storeMovie({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createMovieValidator)
    const releaseYear =
      payload.releaseYear ?? (Number.parseInt(payload.releaseDate.slice(0, 4), 10) || 2026)
    const data = await this.container.adminCatalog.createMovie({
      ...payload,
      classification: payload.classification ?? 'B',
      releaseYear,
      tmdbRating: payload.tmdbRating ?? 0,
      status: payload.status ?? 'now_playing',
      isFeatured: payload.isFeatured ?? false,
    })
    return response.created({ message: 'Película creada correctamente.', data })
  }

  async updateMovie({ params, request, response }: HttpContext) {
    const payload = await request.validateUsing(updateMovieValidator)
    const data = await this.container.adminCatalog.updateMovie(Number(params.id), payload)
    return response.ok({ message: 'Película actualizada correctamente.', data })
  }

  async destroyMovie({ params, response }: HttpContext) {
    const outcome = await this.container.adminCatalog.deleteMovie(Number(params.id))
    const message =
      outcome === 'archived'
        ? 'La película tiene reservas: se archivó sin borrar los boletos.'
        : 'Película eliminada del catálogo.'
    return response.ok({ message })
  }

  async stats({ response }: HttpContext) {
    const data = await this.container.adminCatalog.getStats()
    return response.ok({ data })
  }

  async validateTicket({ auth, request, response }: HttpContext) {
    const payload = await request.validateUsing(validateTicketValidator)
    const data = await this.container.validateTicket.execute(
      payload.reservationCode,
      auth.getUserOrFail().id
    )
    return response.ok({ message: 'Acceso autorizado.', data })
  }

  async syncCatalog({ response }: HttpContext) {
    const data = await this.container.bootstrapService.syncExpandedCatalog(28)
    return response.ok({ message: 'Catálogo sincronizado correctamente.', data })
  }
}

