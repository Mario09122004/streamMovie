import { DateTime } from 'luxon'
import db from '@adonisjs/lucid/services/db'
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

  async removeFavorite(userId: number, movieId: number): Promise<boolean> {
    const favorite = await Favorite.query()
      .where('userId', userId)
      .where('movieId', movieId)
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
    const nowSql = DateTime.now().toSQL({ includeOffset: false })!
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
    const read = await this.readGlobalIds(userId)
    return rows.map((row) => {
      if (row.userId === null) row.isRead = read.has(row.id)
      return toNotificationEntity(row)
    })
  }

  async countUnreadNotifications(userId: number): Promise<number> {
    const rows = await this.unreadQuery(userId).count('* as total')
    return Number(
      (rows[0] as unknown as { $extras: { total: number | string } })?.$extras?.total ?? 0
    )
  }

  async createNotification(input: CreateNotificationInput): Promise<NotificationEntity> {
    const notification = await Notification.create({
      userId: input.userId,
      title: input.title,
      message: input.message,
      type: input.type,
      relatedMovieId: input.relatedMovieId ?? null,
      scheduledFor: input.scheduledFor ? DateTime.fromISO(input.scheduledFor) : null,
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

    if (notification.userId === null) {
      await this.markGlobalRead(userId, [notification.id])
      notification.isRead = true
    } else {
      notification.isRead = true
      await notification.save()
    }
    return toNotificationEntity(notification)
  }

  async markAllNotificationsRead(userId: number): Promise<number> {
    const unread = await this.unreadQuery(userId).select('id', 'userId')
    const globalIds = unread.filter((n) => n.userId === null).map((n) => n.id)
    const ownIds = unread.filter((n) => n.userId !== null).map((n) => n.id)
    if (globalIds.length > 0) await this.markGlobalRead(userId, globalIds)
    if (ownIds.length > 0) {
      await Notification.query().whereIn('id', ownIds).update({ isRead: true })
    }
    return unread.length
  }

  /** Sin leer: las propias con is_read = 0 y las globales sin fila de lectura de este usuario. */
  private unreadQuery(userId: number) {
    return Notification.query()
      .where('isDelivered', true)
      .where((q) =>
        q
          .where((own) => own.where('userId', userId).where('isRead', false))
          .orWhere((global) =>
            global
              .whereNull('userId')
              .whereNotIn(
                'id',
                db.from('notification_reads').select('notification_id').where('user_id', userId)
              )
          )
      )
  }

  private async readGlobalIds(userId: number): Promise<Set<number>> {
    const rows = await db.from('notification_reads').where('user_id', userId)
    return new Set(rows.map((row) => Number(row.notification_id)))
  }

  private async markGlobalRead(userId: number, notificationIds: number[]): Promise<void> {
    await db
      .knexQuery()
      .table('notification_reads')
      .insert(notificationIds.map((id) => ({ notification_id: id, user_id: userId })))
      .onConflict(['notification_id', 'user_id'])
      .ignore()
  }
}
