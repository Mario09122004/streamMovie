import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import type { EventType } from '#core/domain/entities/cinema_entity'
import { AppContainer } from '#infrastructure/container/app_container'
import { createEventValidator, updateEventValidator } from '#validators/event_validator'

@inject()
export default class EventsController {
  constructor(private readonly container: AppContainer) {}

  async index({ request, response }: HttpContext) {
    const rawType = request.input('type')
    const type = ['festival', 'premiere', 'marathon', 'special'].includes(rawType)
      ? (rawType as EventType)
      : undefined
    const data = await this.container.listEvents.execute(type)
    return response.ok({ data })
  }

  async show({ params, response }: HttpContext) {
    const data = await this.container.getEvent.execute(Number(params.id))
    return response.ok({ data })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createEventValidator)
    const data = await this.container.createEvent.execute({
      ...payload,
      price: payload.price ?? 0,
      isActive: payload.isActive ?? true,
    })
    return response.created({ message: 'Evento creado correctamente.', data })
  }

  async update({ params, request, response }: HttpContext) {
    const payload = await request.validateUsing(updateEventValidator)
    const data = await this.container.updateEvent.execute(Number(params.id), payload)
    return response.ok({ message: 'Evento actualizado.', data })
  }

  async destroy({ params, response }: HttpContext) {
    await this.container.deleteEvent.execute(Number(params.id))
    return response.ok({ message: 'Evento eliminado correctamente.' })
  }
}

