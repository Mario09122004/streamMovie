import { randomBytes } from 'node:crypto'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import { assertShowtimeNotStarted } from '#core/domain/services/booking_rules'
import type {
  PlanRecord,
  PlanRepositoryPort,
} from '#core/application/ports/repositories/plan_repository_port'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

/** Sin 0/O ni 1/I para poder dictarlo. 32 símbolos: el módulo no introduce sesgo. */
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'

const newCode = () => [...randomBytes(8)].map((byte) => ALPHABET[byte % ALPHABET.length]).join('')

/** Lo que ve quien tiene el código: nombres de pila, nunca correos ni ids. */
const toPlanView = (plan: PlanRecord, userId: number) => ({
  code: plan.code,
  movieTitle: plan.movieTitle,
  isOwner: plan.ownerId === userId,
  myShowtimeId: plan.votes.find((vote) => vote.userId === userId)?.showtimeId ?? null,
  options: plan.showtimes.map((showtime) => ({
    showtimeId: showtime.id,
    startsAt: showtime.startsAt,
    cinemaName: showtime.cinemaName,
    roomName: showtime.roomName,
    format: showtime.format,
    language: showtime.language,
    price: showtime.price,
    voters: plan.votes
      .filter((vote) => vote.showtimeId === showtime.id)
      .map((vote) => vote.fullName?.trim().split(/\s+/)[0] || 'Invitado'),
  })),
})

export class GetPlanUseCase {
  constructor(private readonly plans: PlanRepositoryPort) {}

  async execute(code: string, userId: number) {
    const plan = await this.plans.findByCode(code.toUpperCase())
    if (!plan) throw new ResourceNotFoundError('No existe un plan con ese código.')
    return toPlanView(plan, userId)
  }
}

export class ListMyPlansUseCase {
  constructor(private readonly plans: PlanRepositoryPort) {}

  async execute(userId: number) {
    // shortcut: una consulta por plan, con tope de 20; paginar y agrupar si alguien junta más.
    const codes = await this.plans.findCodesByUser(userId, 20)
    const records = await Promise.all(codes.map((code) => this.plans.findByCode(code)))
    return records.filter((plan) => plan !== null).map((plan) => toPlanView(plan, userId))
  }
}

export class CreatePlanUseCase {
  constructor(private readonly plans: PlanRepositoryPort) {}

  async execute(ownerId: number, showtimeIds: number[]) {
    const showtimes = await this.plans.findShowtimes(showtimeIds)
    if (showtimes.length !== showtimeIds.length || showtimes.some((s) => !s.isActive)) {
      throw new ResourceNotFoundError('Alguna de las funciones ya no está disponible.')
    }
    if (showtimes.some((s) => s.movieId !== showtimes[0].movieId)) {
      throw new ConflictError('Todas las funciones deben ser de la misma película.')
    }
    for (const showtime of showtimes) assertShowtimeNotStarted(new Date(showtime.startsAt))

    const code = newCode()
    await this.plans.create(code, ownerId, showtimes[0].movieId, showtimeIds)
    return new GetPlanUseCase(this.plans).execute(code, ownerId)
  }
}

export class VotePlanUseCase {
  constructor(
    private readonly plans: PlanRepositoryPort,
    private readonly social: SocialRepositoryPort
  ) {}

  async execute(code: string, userId: number, showtimeId: number) {
    const plan = await this.plans.findByCode(code.toUpperCase())
    if (!plan) throw new ResourceNotFoundError('No existe un plan con ese código.')
    const option = plan.showtimes.find((s) => s.id === showtimeId)
    if (!option) throw new ResourceNotFoundError('Esa función no es parte del plan.')
    if (!option.isActive) throw new ConflictError('Esa función ya no está disponible.')
    assertShowtimeNotStarted(new Date(option.startsAt))

    const isFirstVote = !plan.votes.some((vote) => vote.userId === userId)
    await this.plans.saveVote(plan.id, userId, showtimeId)

    // Solo el primer voto avisa: cambiar de opinión no llena la campana.
    if (isFirstVote && userId !== plan.ownerId) {
      await this.social.createNotification({
        userId: plan.ownerId,
        title: 'Nuevo voto en tu plan',
        message: `Alguien votó en tu plan ${plan.code} de ${plan.movieTitle}.`.slice(0, 500),
        type: 'event',
        relatedMovieId: plan.movieId,
      })
    }
    return new GetPlanUseCase(this.plans).execute(plan.code, userId)
  }
}
