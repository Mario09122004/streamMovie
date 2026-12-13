import type {
  GenreEntity,
  MovieDetailEntity,
  MovieEntity,
  MovieFilterCriteria,
  MovieStatus,
} from '#core/domain/entities/movie_entity'
import type { AdminStatsEntity } from '#core/domain/entities/booking_entity'

export interface SaveMovieInput {
  tmdbId?: number | null
  title: string
  synopsis: string
  posterUrl?: string | null
  backdropUrl?: string | null
  classification: string
  durationMinutes: number
  releaseDate: string
  releaseYear: number
  trailerUrl?: string | null
  tmdbRating: number
  status: MovieStatus
  isFeatured: boolean
  genres?: Array<{ tmdbId: number | null; name: string }>
  genreIds?: number[]
}

export interface UpdateMovieInput {
  title?: string
  synopsis?: string
  posterUrl?: string | null
  backdropUrl?: string | null
  classification?: string
  durationMinutes?: number
  releaseDate?: string
  releaseYear?: number
  trailerUrl?: string | null
  tmdbRating?: number
  status?: MovieStatus
  isFeatured?: boolean
  genreIds?: number[]
}

export interface PaginatedMoviesResult {
  data: MovieEntity[]
  meta: {
    total: number
    perPage: number
    currentPage: number
    lastPage: number
  }
}

export interface MovieRepositoryPort {
  listGenres(): Promise<GenreEntity[]>
  findMany(criteria: MovieFilterCriteria): Promise<PaginatedMoviesResult>
  findUpcoming(): Promise<MovieEntity[]>
  findById(movieId: number, userId?: number | null): Promise<MovieDetailEntity | null>
  findByTmdbId(tmdbId: number): Promise<MovieEntity | null>
  findExistingKeys(): Promise<{ tmdbIds: Set<number>; titles: Set<string> }>
  create(input: SaveMovieInput): Promise<MovieEntity>
  update(movieId: number, input: UpdateMovieInput): Promise<MovieEntity | null>
  /** Archiva en lugar de borrar si hay reservas, para no perder boletos. */
  delete(movieId: number): Promise<'deleted' | 'archived' | null>
  countAll(): Promise<number>
  getAdminStats(): Promise<AdminStatsEntity>
}

