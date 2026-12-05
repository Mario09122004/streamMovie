import type { CinemaEventEntity, EventType } from '#core/domain/entities/cinema_entity'

export interface CreateEventInput {
  title: string
  description: string
  eventType: EventType
  cinemaId?: number | null
  movieId?: number | null
  eventDate: string
  imageUrl?: string | null
  price: number
  isActive: boolean
}

export interface UpdateEventInput {
  title?: string
  description?: string
  eventType?: EventType
  cinemaId?: number | null
  movieId?: number | null
  eventDate?: string
  imageUrl?: string | null
  price?: number
  isActive?: boolean
}

export interface EventRepositoryPort {
  listActive(type?: EventType): Promise<CinemaEventEntity[]>
  findById(eventId: number): Promise<CinemaEventEntity | null>
  create(input: CreateEventInput): Promise<CinemaEventEntity>
  update(eventId: number, input: UpdateEventInput): Promise<CinemaEventEntity | null>
  delete(eventId: number): Promise<boolean>
}

