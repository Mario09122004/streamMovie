import type { ShowtimeEntity } from '#core/domain/entities/cinema_entity'

export interface PlanShowtime extends ShowtimeEntity {
  isActive: boolean
}

export interface PlanRecord {
  id: number
  code: string
  ownerId: number
  movieId: number
  movieTitle: string
  showtimes: PlanShowtime[]
  votes: Array<{ userId: number; fullName: string | null; showtimeId: number }>
}

export interface PlanRepositoryPort {
  findShowtimes(showtimeIds: number[]): Promise<PlanShowtime[]>
  create(code: string, ownerId: number, movieId: number, showtimeIds: number[]): Promise<void>
  findByCode(code: string): Promise<PlanRecord | null>
  /** Códigos de los planes que el usuario creó o en los que votó, del más nuevo al más viejo. */
  findCodesByUser(userId: number, limit: number): Promise<string[]>
  saveVote(planId: number, userId: number, showtimeId: number): Promise<void>
}
