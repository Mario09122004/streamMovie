import type { MovieEntity } from '#core/domain/entities/movie_entity'

export interface FavoriteEntity {
  id: number
  userId: number
  movieId: number
  movie?: MovieEntity
}

export interface ReviewEntity {
  id: number
  userId: number
  movieId: number
  rating: number
  comment: string
  authorName: string
  createdAt: string
}

export type NotificationType =
  | 'release'
  | 'event'
  | 'reservation'
  | 'promo'
  | 'premiere'
  | 'reminder'

export interface NotificationEntity {
  id: number
  userId: number | null
  title: string
  message: string
  type: NotificationType
  relatedMovieId: number | null
  isRead: boolean
  isDelivered?: boolean
  scheduledFor?: string | null
  createdAt: string
}

