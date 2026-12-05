import type {
  ExternalMovieDetails,
  ExternalMoviePreview,
  MovieStatus,
} from '#core/domain/entities/movie_entity'

export interface DiscoveryPreviewItem extends ExternalMoviePreview {
  suggestedStatus: MovieStatus
}

export interface MovieCatalogProviderPort {
  isConfigured(): boolean
  getPopularMovies(): Promise<ExternalMoviePreview[]>
  getUpcomingMovies(): Promise<ExternalMoviePreview[]>
  getDiscoveryPool(): Promise<DiscoveryPreviewItem[]>
  searchMovies(query: string): Promise<ExternalMoviePreview[]>
  getMovieFullDetails(tmdbId: number): Promise<ExternalMovieDetails | null>
}
