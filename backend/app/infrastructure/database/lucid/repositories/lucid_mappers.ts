import type { UserEntity } from '#core/domain/entities/user_entity'
import type { GenreEntity, MovieEntity } from '#core/domain/entities/movie_entity'
import type {
  FavoriteEntity,
  NotificationEntity,
  ReviewEntity,
} from '#core/domain/entities/social_entity'
import type User from '#models/user'
import type Genre from '#models/genre'
import type Movie from '#models/movie'
import type Favorite from '#models/favorite'
import type Review from '#models/review'
import type Notification from '#models/notification'

export const toUserEntity = (u: User): UserEntity => ({
  id: u.id,
  fullName: u.fullName,
  email: u.email,
  role: u.role,
  phone: u.phone,
  avatarUrl: u.avatarUrl,
  preferredGenres: u.preferredGenres ?? [],
})

export const toGenreEntity = (g: Genre): GenreEntity => ({
  id: g.id,
  tmdbId: g.tmdbId,
  name: g.name,
})

export const toMovieEntity = (m: Movie): MovieEntity => ({
  id: m.id,
  tmdbId: m.tmdbId,
  title: m.title,
  synopsis: m.synopsis,
  posterUrl: m.posterUrl,
  backdropUrl: m.backdropUrl,
  classification: m.classification,
  durationMinutes: m.durationMinutes,
  formattedDuration: m.formattedDuration,
  releaseDate: m.releaseDate?.toISODate() ?? '',
  releaseYear: m.releaseYear,
  trailerUrl: m.trailerUrl,
  tmdbRating: m.tmdbRating,
  status: m.status,
  isFeatured: m.isFeatured,
  genres: m.genres ? m.genres.map(toGenreEntity) : [],
})

export const toFavoriteEntity = (f: Favorite): FavoriteEntity => ({
  id: f.id,
  userId: f.userId,
  movieId: f.movieId,
  movie: f.movie ? toMovieEntity(f.movie) : undefined,
})

export const toReviewEntity = (r: Review): ReviewEntity => ({
  id: r.id,
  userId: r.userId,
  movieId: r.movieId,
  rating: r.rating,
  comment: r.comment,
  authorName: r.user?.fullName || 'Usuario',
  createdAt: r.createdAt?.toISO() ?? '',
})

export const toNotificationEntity = (n: Notification): NotificationEntity => ({
  id: n.id,
  userId: n.userId,
  title: n.title,
  message: n.message,
  type: n.type,
  relatedMovieId: n.relatedMovieId,
  isRead: n.isRead,
  isDelivered: n.isDelivered,
  scheduledFor: n.scheduledFor?.toISO() ?? null,
  createdAt: n.createdAt?.toISO() ?? '',
})
