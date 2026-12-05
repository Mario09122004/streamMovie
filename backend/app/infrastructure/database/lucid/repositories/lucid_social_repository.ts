import { DateTime } from 'luxon'
import Favorite from '#models/favorite'
import Movie from '#models/movie'
import Review from '#models/review'
import Notification from '#models/notification'
import type {
  FavoriteEntity,
  NotificationEntity,
  ReviewEntity,
} from '#core/domain/entities/social_entity'
import type {
  CreateNotificationInput,
  SocialRepositoryPort,
} from '#core/application/ports/repositories/social_repository_port'
import {
  toFavoriteEntity,
  toNotificationEntity,
  toReviewEntity,
} from '#infrastructure/database/lucid/repositories/lucid_mappers'

export class LucidSocialRepository implements SocialRepositoryPort {
  async listFavorites(userId: number): Promise<FavoriteEntity[]> {
    const rows = await Favorite.query()
      .where('userId', userId)
      .preload('movie', (q) => q.preload('genres'))
      .orderBy('createdAt', 'desc')
    return rows.map(toFavoriteEntity)
  }

  async addFavorite(userId: number, movieId: number): Promise<FavoriteEntity | null> {
    const movie = await Movie.find(movieId)
    if (!movie) return null

    const favorite = await Favorite.firstOrCreate({ userId, movieId }, { userId, movieId })
    await favorite.load('movie', (q) => q.preload('genres'))
    return toFavoriteEntity(favorite)
  }

  async removeFavorite(userId: number, targetId: number): Promise<boolean> {
    const favorite = await Favorite.query()
      .where('userId', userId)
      .where((q) => q.where('id', targetId).orWhere('movieId', targetId))
      .first()
    if (!favorite) return false
    await favorite.delete()
    return true
  }

  async listReviews(movieId?: number): Promise<ReviewEntity[]> {
    const query = Review.query()
      .preload('user', (q) => q.select('id', 'fullName'))
      .orderBy('createdAt', 'desc')
    if (movieId) query.where('movieId', movieId)
    const rows = await query
    return rows.map(toReviewEntity)
  }

  async listUserReviews(userId: number): Promise<ReviewEntity[]> {
    const rows = await Review.query()
      .where('userId', userId)
      .preload('user', (q) => q.select('id', 'fullName'))
      .orderBy('createdAt', 'desc')
    return rows.map(toReviewEntity)
  }

  async findUserMovieReview(userId: number, movieId: number): Promise<ReviewEntity | null> {
    const row = await Review.query()
      .where('userId', userId)
      .where('movieId', movieId)
      .preload('user', (q) => q.select('id', 'fullName'))
      .first()
    return row ? toReviewEntity(row) : null
  }

  async createReview(
    userId: number,
    movieId: number,
    rating: number,
    comment: string
  ): Promise<ReviewEntity | null> {
    const movie = await Movie.find(movieId)
    if (!movie) return null

    const review = await Review.create({ userId, movieId, rating, comment })
    await review.load('user', (q) => q.select('id', 'fullName'))
    return toReviewEntity(review)
  }

  async updateReview(
    reviewId: number,
    requesterId: number,
    rating: number,
    comment: string
  ): Promise<{ status: 'ok'; review: ReviewEntity } | { status: 'not_found' | 'forbidden' }> {
    const review = await Review.find(reviewId)
    if (!review) return { status: 'not_found' }
    if (review.userId !== requesterId) return { status: 'forbidden' }

    review.rating = rating
    review.comment = comment
    await review.save()
    await review.load('user', (q) => q.select('id', 'fullName'))
    return { status: 'ok', review: toReviewEntity(review) }
  }

  async deleteReview(
    reviewId: number,
    requesterId: number,
    isAdmin: boolean
  ): Promise<'ok' | 'not_found' | 'forbidden'> {
    const review = await Review.find(reviewId)
    if (!review) return 'not_found'
    if (review.userId !== requesterId && !isAdmin) return 'forbidden'
    await review.delete()
    return 'ok'
  }

  async activateDueNotifications(userId: number): Promise<number> {
    const nowSql = DateTime.utc().toSQL({ includeOffset: false })!
    const result = await Notification.query()
      .where('isDelivered', false)
      .whereNotNull('scheduledFor')
      .where('scheduledFor', '<=', nowSql)
      .where((q) => q.where('userId', userId).orWhereNull('userId'))
      .update({
        isDelivered: true,
        isRead: false,
        createdAt: nowSql,
      })
    return Array.isArray(result) ? Number(result[0] ?? 0) : Number(result ?? 0)
  }

  async listNotifications(userId: number): Promise<NotificationEntity[]> {
    const rows = await Notification.query()
      .where('isDelivered', true)
      .where((q) => q.where('userId', userId).orWhereNull('userId'))
      .orderBy('createdAt', 'desc')
      .limit(30)
    return rows.map(toNotificationEntity)
  }

  async countUnreadNotifications(userId: number): Promise<number> {
    const rows = await Notification.query()
      .where('isDelivered', true)
      .where('isRead', false)
      .where((q) => q.where('userId', userId).orWhereNull('userId'))
      .count('* as total')
    return Number((rows[0] as unknown as { $extras: { total: number | string } })?.$extras?.total ?? 0)
  }

  async createNotification(input: CreateNotificationInput): Promise<NotificationEntity> {
    const notification = await Notification.create({
      userId: input.userId,
      title: input.title,
      message: input.message,
      type: input.type,
      relatedMovieId: input.relatedMovieId ?? null,
      scheduledFor: input.scheduledFor ? DateTime.fromISO(input.scheduledFor).toUTC() : null,
      isDelivered: input.isDelivered ?? true,
      isRead: false,
    })
    return toNotificationEntity(notification)
  }

  async findExistingReminder(
    userId: number,
    title: string,
    message: string
  ): Promise<NotificationEntity | null> {
    const existing = await Notification.query()
      .where('userId', userId)
      .where('type', 'reminder')
      .where('title', title)
      .where('message', message)
      .first()
    return existing ? toNotificationEntity(existing) : null
  }

  async markNotificationRead(
    userId: number,
    notificationId: number
  ): Promise<NotificationEntity | null> {
    const notification = await Notification.query()
      .where('id', notificationId)
      .where('isDelivered', true)
      .where((q) => q.where('userId', userId).orWhereNull('userId'))
      .first()
    if (!notification) return null

    notification.isRead = true
    await notification.save()
    return toNotificationEntity(notification)
  }

  async markAllNotificationsRead(userId: number): Promise<number> {
    const result = await Notification.query()
      .where('isDelivered', true)
      .where('isRead', false)
      .where((q) => q.where('userId', userId).orWhereNull('userId'))
      .update({ isRead: true })
    return Array.isArray(result) ? Number(result[0] ?? 0) : Number(result ?? 0)
  }
}

