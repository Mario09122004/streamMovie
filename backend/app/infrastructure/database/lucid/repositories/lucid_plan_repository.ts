import db from '@adonisjs/lucid/services/db'
import Showtime from '#models/showtime'
import type {
  PlanRecord,
  PlanRepositoryPort,
  PlanShowtime,
} from '#core/application/ports/repositories/plan_repository_port'
import { toShowtimeEntity } from '#infrastructure/database/lucid/repositories/lucid_booking_mappers'

export class LucidPlanRepository implements PlanRepositoryPort {
  async findShowtimes(showtimeIds: number[]): Promise<PlanShowtime[]> {
    const rows = await Showtime.query()
      .whereIn('id', showtimeIds)
      .preload('movie')
      .preload('room', (q) => q.preload('cinema'))
      .orderBy('startsAt', 'asc')
    return rows.map((row) => ({ ...toShowtimeEntity(row), isActive: row.isActive }))
  }

  async create(code: string, ownerId: number, movieId: number, showtimeIds: number[]) {
    await db.transaction(async (trx) => {
      const [planId] = await trx
        .insertQuery()
        .table('plans')
        .insert({ code, owner_id: ownerId, movie_id: movieId })
      await trx
        .insertQuery()
        .table('plan_showtimes')
        .multiInsert(showtimeIds.map((id) => ({ plan_id: planId, showtime_id: id })))
    })
  }

  async findByCode(code: string): Promise<PlanRecord | null> {
    const plan = await db
      .from('plans')
      .join('movies', 'movies.id', 'plans.movie_id')
      .where('plans.code', code)
      .select('plans.id', 'plans.code', 'plans.owner_id', 'plans.movie_id', 'movies.title')
      .first()
    if (!plan) return null

    const options = await db.from('plan_showtimes').where('plan_id', plan.id).select('showtime_id')
    const votes = await db
      .from('plan_votes')
      .join('users', 'users.id', 'plan_votes.user_id')
      .where('plan_votes.plan_id', plan.id)
      .select('plan_votes.user_id', 'plan_votes.showtime_id', 'users.full_name')

    return {
      id: plan.id,
      code: plan.code,
      ownerId: plan.owner_id,
      movieId: plan.movie_id,
      movieTitle: plan.title,
      showtimes: await this.findShowtimes(options.map((o) => o.showtime_id)),
      votes: votes.map((v) => ({
        userId: v.user_id,
        fullName: v.full_name,
        showtimeId: v.showtime_id,
      })),
    }
  }

  async findCodesByUser(userId: number, limit: number): Promise<string[]> {
    const rows = await db
      .from('plans')
      .where((q) =>
        q
          .where('owner_id', userId)
          .orWhereIn('id', db.from('plan_votes').where('user_id', userId).select('plan_id'))
      )
      .orderBy('id', 'desc')
      .limit(limit)
      .select('code')
    return rows.map((row) => row.code)
  }

  async saveVote(planId: number, userId: number, showtimeId: number): Promise<void> {
    await db
      .table('plan_votes')
      .insert({ plan_id: planId, user_id: userId, showtime_id: showtimeId })
      .knexQuery.onConflict(['plan_id', 'user_id'])
      .merge(['showtime_id'])
  }
}
