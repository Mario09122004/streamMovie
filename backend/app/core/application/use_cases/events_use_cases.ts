import type { CinemaEventEntity, EventType } from '#core/domain/entities/cinema_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type {
  CreateEventInput,
  EventRepositoryPort,
  UpdateEventInput,
} from '#core/application/ports/repositories/event_repository_port'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

export class ListEventsUseCase {
  constructor(private readonly events: EventRepositoryPort) {}

  async execute(type?: EventType): Promise<CinemaEventEntity[]> {
    return this.events.listActive(type)
  }
}

export class GetEventUseCase {
  constructor(private readonly events: EventRepositoryPort) {}

  async execute(eventId: number): Promise<CinemaEventEntity> {
    const event = await this.events.findById(eventId)
    if (!event) throw new ResourceNotFoundError('Evento no encontrado.')
    return event
  }
}

export class CreateEventUseCase {
  constructor(
    private readonly events: EventRepositoryPort,
    private readonly social: SocialRepositoryPort
  ) {}

  async execute(input: CreateEventInput): Promise<CinemaEventEntity> {
    const created = await this.events.create(input)
    const branchSuffix = created.cinemaName ? ` en ${created.cinemaName}` : ''
    await this.social.createNotification({
      userId: null,
      title: `Nuevo evento especial: ${created.title}`.slice(0, 200),
      message: `${created.description}${branchSuffix}`.slice(0, 500),
      type: 'event',
      relatedMovieId: created.movieId ?? null,
    })
    return created
  }
}

export class UpdateEventUseCase {
  constructor(private readonly events: EventRepositoryPort) {}

  async execute(eventId: number, input: UpdateEventInput): Promise<CinemaEventEntity> {
    const updated = await this.events.update(eventId, input)
    if (!updated) throw new ResourceNotFoundError('Evento no encontrado.')
    return updated
  }
}

export class DeleteEventUseCase {
  constructor(private readonly events: EventRepositoryPort) {}

  async execute(eventId: number): Promise<void> {
    const deleted = await this.events.delete(eventId)
    if (!deleted) throw new ResourceNotFoundError('Evento no encontrado.')
  }
}

