import { DateTime } from 'luxon'
import Event from '#models/event'
import type { CinemaEventEntity, EventType } from '#core/domain/entities/cinema_entity'
import type {
  CreateEventInput,
  EventRepositoryPort,
  UpdateEventInput,
} from '#core/application/ports/repositories/event_repository_port'
import { toEventEntity } from '#infrastructure/database/lucid/repositories/lucid_booking_mappers'

export class LucidEventRepository implements EventRepositoryPort {
  async listActive(type?: EventType): Promise<CinemaEventEntity[]> {
    const query = Event.query()
      .where('isActive', true)
      .preload('cinema')
      .preload('movie')
      .orderBy('eventDate', 'asc')

    if (type) query.where('eventType', type)
    const rows = await query
    return rows.map(toEventEntity)
  }

  async findById(eventId: number): Promise<CinemaEventEntity | null> {
    const event = await Event.query()
      .where('id', eventId)
      .preload('cinema')
      .preload('movie')
      .first()
    return event ? toEventEntity(event) : null
  }

  async create(input: CreateEventInput): Promise<CinemaEventEntity> {
    const event = await Event.create({
      title: input.title,
      description: input.description,
      eventType: input.eventType,
      cinemaId: input.cinemaId ?? null,
      movieId: input.movieId ?? null,
      eventDate: DateTime.fromISO(input.eventDate).toUTC(),
      imageUrl: input.imageUrl ?? null,
      price: input.price,
      isActive: input.isActive,
    })
    await event.load('cinema')
    await event.load('movie')
    return toEventEntity(event)
  }

  async update(eventId: number, input: UpdateEventInput): Promise<CinemaEventEntity | null> {
    const event = await Event.find(eventId)
    if (!event) return null

    if (input.title !== undefined) event.title = input.title
    if (input.description !== undefined) event.description = input.description
    if (input.eventType !== undefined) event.eventType = input.eventType
    if (input.cinemaId !== undefined) event.cinemaId = input.cinemaId
    if (input.movieId !== undefined) event.movieId = input.movieId
    if (input.eventDate !== undefined) event.eventDate = DateTime.fromISO(input.eventDate).toUTC()
    if (input.imageUrl !== undefined) event.imageUrl = input.imageUrl
    if (input.price !== undefined) event.price = input.price
    if (input.isActive !== undefined) event.isActive = input.isActive

    await event.save()
    await event.load('cinema')
    await event.load('movie')
    return toEventEntity(event)
  }

  async delete(eventId: number): Promise<boolean> {
    const event = await Event.find(eventId)
    if (!event) return false
    await event.delete()
    return true
  }
}
