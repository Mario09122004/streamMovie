import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createReminderValidator } from '#infrastructure/http/validators/notification_validator'

@inject()
export default class NotificationsController {
  constructor(private readonly container: AppContainer) {}

  async index({ auth, response }: HttpContext) {
    const overview = await this.container.listNotifications.execute(auth.getUserOrFail().id)
    return response.ok({
      data: overview.notifications,
      unreadCount: overview.unreadCount,
    })
  }

  async markAsRead({ auth, params, response }: HttpContext) {
    const data = await this.container.markNotificationRead.execute(
      auth.getUserOrFail().id,
      Number(params.id)
    )
    return response.ok({ message: 'Notificación marcada como vista.', data })
  }

  async markAllRead({ auth, response }: HttpContext) {
    const result = await this.container.markAllNotificationsRead.execute(auth.getUserOrFail().id)
    return response.ok({
      message: 'Todas las notificaciones fueron marcadas como vistas.',
      data: result,
    })
  }

  async createReminder({ auth, request, response }: HttpContext) {
    const payload = await request.validateUsing(createReminderValidator)
    const result = await this.container.createReminder.execute({
      userId: auth.getUserOrFail().id,
      title: payload.title,
      message: payload.message,
      relatedMovieId: payload.relatedMovieId ?? null,
      scheduledFor: payload.scheduledFor ?? null,
      scheduledTitle: payload.scheduledTitle ?? null,
      scheduledMessage: payload.scheduledMessage ?? null,
    })
    const status = result.created ? 'created' : 'ok'
    return response[status]({
      message: result.created
        ? 'Recordatorio activado correctamente.'
        : 'Este recordatorio ya estaba activo.',
      data: result.notification,
      created: result.created,
      scheduled: result.scheduled,
    })
  }
}
