import type {
  FavoriteEntity,
  NotificationEntity,
  NotificationType,
  ReviewEntity,
} from '#core/domain/entities/social_entity'

export interface CreateNotificationInput {
  userId: number | null
  title: string
  message: string
  type: NotificationType
  relatedMovieId?: number | null
  scheduledFor?: string | null
  isDelivered?: boolean
}

export interface SocialRepositoryPort {
  listFavorites(userId: number): Promise<FavoriteEntity[]>
  addFavorite(userId: number, movieId: number): Promise<FavoriteEntity | null>
  removeFavorite(userId: number, targetId: number): Promise<boolean>
  listReviews(movieId?: number): Promise<ReviewEntity[]>
  listUserReviews(userId: number): Promise<ReviewEntity[]>
  findUserMovieReview(userId: number, movieId: number): Promise<ReviewEntity | null>
  createReview(
    userId: number,
    movieId: number,
    rating: number,
    comment: string
  ): Promise<ReviewEntity | null>
  updateReview(
    reviewId: number,
    requesterId: number,
    rating: number,
    comment: string
  ): Promise<{ status: 'ok'; review: ReviewEntity } | { status: 'not_found' | 'forbidden' }>
  deleteReview(reviewId: number, requesterId: number, isAdmin: boolean): Promise<'ok' | 'not_found' | 'forbidden'>
  listNotifications(userId: number): Promise<NotificationEntity[]>
  countUnreadNotifications(userId: number): Promise<number>
  activateDueNotifications(userId: number): Promise<number>
  createNotification(input: CreateNotificationInput): Promise<NotificationEntity>
  findExistingReminder(
    userId: number,
    title: string,
    message: string
  ): Promise<NotificationEntity | null>
  markNotificationRead(userId: number, notificationId: number): Promise<NotificationEntity | null>
  markAllNotificationsRead(userId: number): Promise<number>
}

