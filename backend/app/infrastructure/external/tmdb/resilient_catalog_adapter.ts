import type {
  ExternalMovieDetails,
  ExternalMoviePreview,
} from '#core/domain/entities/movie_entity'
import type {
  DiscoveryPreviewItem,
  MovieCatalogProviderPort,
} from '#core/application/ports/services/movie_catalog_provider_port'

export class ResilientCatalogAdapter implements MovieCatalogProviderPort {
  constructor(
    private readonly primary: MovieCatalogProviderPort,
    private readonly fallback: MovieCatalogProviderPort
  ) {}

  isConfigured(): boolean {
    return this.primary.isConfigured() || this.fallback.isConfigured()
  }

  async getPopularMovies(): Promise<ExternalMoviePreview[]> {
    const items = await this.primary.getPopularMovies()
    return items.length > 0 ? items : this.fallback.getPopularMovies()
  }

  async getUpcomingMovies(): Promise<ExternalMoviePreview[]> {
    const items = await this.primary.getUpcomingMovies()
    return items.length > 0 ? items : this.fallback.getUpcomingMovies()
  }

  async getDiscoveryPool(): Promise<DiscoveryPreviewItem[]> {
    if (this.primary.isConfigured()) {
      const items = await this.primary.getDiscoveryPool()
      if (items.length >= 25) return items
      const fallback = await this.fallback.getDiscoveryPool()
      const seen = new Set(items.map((i) => i.tmdbId))
      return [...items, ...fallback.filter((f) => !seen.has(f.tmdbId))]
    }
    return this.fallback.getDiscoveryPool()
  }

  async searchMovies(query: string): Promise<ExternalMoviePreview[]> {
    if (this.primary.isConfigured()) {
      const items = await this.primary.searchMovies(query)
      if (items.length > 0) return items
    }
    return this.fallback.searchMovies(query)
  }

  async getMovieFullDetails(tmdbId: number): Promise<ExternalMovieDetails | null> {
    if (this.primary.isConfigured()) {
      const detail = await this.primary.getMovieFullDetails(tmdbId)
      if (detail) return detail
    }
    return this.fallback.getMovieFullDetails(tmdbId)
  }
}

