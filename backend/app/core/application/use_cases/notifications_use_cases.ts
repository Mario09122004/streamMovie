import { DateTime } from 'luxon'
import type { NotificationEntity } from '#core/domain/entities/social_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

export interface NotificationsOverview {
  notifications: NotificationEntity[]
  unreadCount: number
}

export interface CreateReminderInput {
  userId: number
  title: string
  message: string
  relatedMovieId?: number | null
  scheduledFor?: string | null
  scheduledTitle?: string | null
  scheduledMessage?: string | null
}

export interface CreateReminderResult {
  notification: NotificationEntity
  created: boolean
  scheduled: boolean
}

export class ListNotificationsUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number): Promise<NotificationsOverview> {
    await this.social.activateDueNotifications(userId)
    const [notifications, unreadCount] = await Promise.all([
      this.social.listNotifications(userId),
      this.social.countUnreadNotifications(userId),
    ])
    return { notifications, unreadCount }
  }
}

export class MarkNotificationReadUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number, notificationId: number): Promise<NotificationEntity> {
    const updated = await this.social.markNotificationRead(userId, notificationId)
    if (!updated) {
      throw new ResourceNotFoundError('Notificación no encontrada.')
    }
    return updated
  }
}

export class MarkAllNotificationsReadUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number): Promise<{ updatedCount: number }> {
    const updatedCount = await this.social.markAllNotificationsRead(userId)
    return { updatedCount }
  }
}

export class CreateReminderUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(input: CreateReminderInput): Promise<CreateReminderResult> {
    const title = input.title.trim().slice(0, 200)
    const message = input.message.trim().slice(0, 500)
    const existing = await this.social.findExistingReminder(input.userId, title, message)

    let scheduled = false
    if (input.scheduledFor) {
      const target = DateTime.fromISO(input.scheduledFor).toUTC()
      if (target.isValid && target > DateTime.utc()) {
        const sTitle = (input.scheduledTitle?.trim() || '¡Tu evento está por comenzar!').slice(
          0,
          200
        )
        const sMsg = (input.scheduledMessage?.trim() || message).slice(0, 500)
        const existingDue = await this.social.findExistingReminder(input.userId, sTitle, sMsg)
        if (!existingDue) {
          await this.social.createNotification({
            userId: input.userId,
            title: sTitle,
            message: sMsg,
            type: 'reminder',
            relatedMovieId: input.relatedMovieId ?? null,
            scheduledFor: target.toISO()!,
            isDelivered: false,
          })
        }
        scheduled = true
      }
    }

    if (existing) {
      return { notification: existing, created: false, scheduled }
    }

    const notification = await this.social.createNotification({
      userId: input.userId,
      title,
      message,
      type: 'reminder',
      relatedMovieId: input.relatedMovieId ?? null,
      isDelivered: true,
    })
    return { notification, created: true, scheduled }
  }
}
