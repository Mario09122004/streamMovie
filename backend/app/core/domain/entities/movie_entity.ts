import type { ReviewEntity } from '#core/domain/entities/social_entity'
import type { ShowtimeEntity } from '#core/domain/entities/cinema_entity'

export type MovieStatus = 'now_playing' | 'upcoming' | 'archived'

export interface GenreEntity {
  id: number
  tmdbId: number | null
  name: string
}

export interface MovieEntity {
  id: number
  tmdbId: number | null
  title: string
  synopsis: string
  posterUrl: string | null
  backdropUrl: string | null
  classification: string
  durationMinutes: number
  formattedDuration: string
  releaseDate: string
  releaseYear: number
  trailerUrl: string | null
  tmdbRating: number
  status: MovieStatus
  isFeatured: boolean
  genres: GenreEntity[]
}

export interface MovieDetailEntity extends MovieEntity {
  avgRating: number
  reviewsCount: number
  isFavorite: boolean
  reviews: ReviewEntity[]
  showtimes: ShowtimeEntity[]
}

export interface RecommendedMovieEntity extends MovieEntity {
  matchScore: number
  matchPercentage: number
  recommendationReason: string
  isColdStart: boolean
}

export interface MovieFilterCriteria {
  search?: string
  year?: number
  genreId?: number
  status?: MovieStatus
  featured?: boolean
  sort?: 'release' | 'rating' | 'popularity'
  page?: number
  limit?: number
}

export interface ExternalMoviePreview {
  tmdbId: number
  title: string
  synopsis: string
  posterUrl: string | null
  backdropUrl: string | null
  releaseDate: string
  releaseYear: number
  tmdbRating: number
}

export interface ExternalMovieDetails extends ExternalMoviePreview {
  classification: string
  durationMinutes: number
  trailerUrl: string | null
  genres: Array<{ tmdbId: number | null; name: string }>
}

