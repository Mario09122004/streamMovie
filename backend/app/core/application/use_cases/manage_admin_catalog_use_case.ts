import type { AdminStatsEntity } from '#core/domain/entities/booking_entity'
import type {
  ExternalMoviePreview,
  MovieEntity,
  MovieStatus,
} from '#core/domain/entities/movie_entity'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { DomainError } from '#core/domain/errors/domain_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type {
  MovieRepositoryPort,
  SaveMovieInput,
  UpdateMovieInput,
} from '#core/application/ports/repositories/movie_repository_port'
import type { MovieCatalogProviderPort } from '#core/application/ports/services/movie_catalog_provider_port'
import type { ShowtimeReplenisherPort } from '#core/application/ports/services/showtime_replenisher_port'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

export class SearchTmdbUseCase {
  constructor(private readonly catalog: MovieCatalogProviderPort) {}

  async execute(query: string): Promise<ExternalMoviePreview[]> {
    const trimmed = query.trim()
    if (!trimmed) {
      throw new DomainError('Debes proporcionar el parámetro de búsqueda q.', 'INVALID_QUERY', 400)
    }
    return this.catalog.searchMovies(trimmed)
  }
}

export class ImportTmdbMovieUseCase {
  constructor(
    private readonly movies: MovieRepositoryPort,
    private readonly catalog: MovieCatalogProviderPort,
    private readonly social?: SocialRepositoryPort,
    private readonly replenisher?: ShowtimeReplenisherPort
  ) {}

  async execute(input: {
    tmdbId: number
    status?: MovieStatus
    isFeatured?: boolean
    classification?: string
  }): Promise<MovieEntity> {
    const existing = await this.movies.findByTmdbId(input.tmdbId)
    if (existing?.status === 'archived') {
      // Volver a importarla es la forma de recuperar una película archivada.
      const restored = await this.movies.update(existing.id, {
        status: input.status ?? 'now_playing',
      })
      await this.replenisher?.ensureFreshWindow(true)
      return restored!
    }
    if (existing) {
      throw new ConflictError('Esta película de TMDB ya existe en el catálogo local.')
    }

    const details = await this.catalog.getMovieFullDetails(input.tmdbId)
    if (!details) {
      throw new ResourceNotFoundError('No se encontraron detalles en el proveedor externo.')
    }

    const created = await this.movies.create({
      tmdbId: details.tmdbId,
      title: details.title,
      synopsis: details.synopsis,
      posterUrl: details.posterUrl,
      backdropUrl: details.backdropUrl,
      classification: input.classification ?? details.classification,
      durationMinutes: details.durationMinutes,
      releaseDate: details.releaseDate,
      releaseYear: details.releaseYear,
      trailerUrl: details.trailerUrl,
      tmdbRating: details.tmdbRating,
      status: input.status ?? 'now_playing',
      isFeatured: input.isFeatured ?? false,
      genres: details.genres,
    })

    if (this.social) {
      await this.social.createNotification({
        userId: null,
        title: (created.status === 'upcoming'
          ? `Próximo estreno: ${created.title}`
          : `Nuevo en cartelera: ${created.title}`
        ).slice(0, 200),
        message: (created.synopsis || 'Ya disponible en CineHUB.').slice(0, 240),
        type: 'release',
        relatedMovieId: created.id,
      })
    }

    if (created.status === 'now_playing') {
      await this.replenisher?.ensureFreshWindow(true)
    }
    return created
  }
}

export class ManageAdminCatalogUseCase {
  constructor(
    private readonly movies: MovieRepositoryPort,
    private readonly social?: SocialRepositoryPort,
    private readonly replenisher?: ShowtimeReplenisherPort
  ) {}

  async createMovie(input: SaveMovieInput): Promise<MovieEntity> {
    if (input.tmdbId) {
      const existing = await this.movies.findByTmdbId(input.tmdbId)
      if (existing) throw new ConflictError('Ya existe una película con ese tmdbId.')
    }
    const created = await this.movies.create(input)
    if (this.social) {
      await this.social.createNotification({
        userId: null,
        title: (created.status === 'upcoming'
          ? `Próximo estreno: ${created.title}`
          : `Nuevo en cartelera: ${created.title}`
        ).slice(0, 200),
        message: (created.synopsis || 'Ya disponible en CineHUB.').slice(0, 240),
        type: 'release',
        relatedMovieId: created.id,
      })
    }
    if (created.status === 'now_playing') {
      await this.replenisher?.ensureFreshWindow(true)
    }
    return created
  }

  async updateMovie(movieId: number, input: UpdateMovieInput): Promise<MovieEntity> {
    const updated = await this.movies.update(movieId, input)
    if (!updated) throw new ResourceNotFoundError('Película no encontrada.')
    if (updated.status === 'now_playing') {
      await this.replenisher?.ensureFreshWindow(true)
    }
    return updated
  }

  async deleteMovie(movieId: number): Promise<'deleted' | 'archived'> {
    const outcome = await this.movies.delete(movieId)
    if (!outcome) throw new ResourceNotFoundError('Película no encontrada.')
    return outcome
  }

  async getStats(): Promise<AdminStatsEntity> {
    return this.movies.getAdminStats()
  }
}

