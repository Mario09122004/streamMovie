import { ConflictError } from '#core/domain/errors/conflict_error'

export const MAX_SEATS_PER_SHOWTIME = 10
export const ENTRY_OPENS_MINUTES_BEFORE = 60

const MINUTE = 60_000

export function assertShowtimeNotStarted(startsAt: Date, now = new Date()): void {
  if (startsAt <= now) throw new ConflictError('La función ya comenzó o ya terminó.')
}

/** `startsAt` es null en un pedido solo de dulcería: no hay función que ya haya empezado. */
export function assertCancellable(status: string, startsAt: Date | null, now = new Date()): void {
  if (status !== 'confirmed') throw new ConflictError('Este boleto ya no se puede cancelar.')
  if (startsAt) assertShowtimeNotStarted(startsAt, now)
}

export function assertSeatLimit(alreadyReserved: number, requested: number): void {
  if (alreadyReserved + requested > MAX_SEATS_PER_SHOWTIME) {
    throw new ConflictError(
      `Máximo ${MAX_SEATS_PER_SHOWTIME} asientos por persona en cada función.`
    )
  }
}

/** La entrada abre una hora antes y cierra cuando termina la película. */
export function assertEntryWindow(startsAt: Date, durationMinutes: number, now = new Date()): void {
  const opens = startsAt.getTime() - ENTRY_OPENS_MINUTES_BEFORE * MINUTE
  const closes = startsAt.getTime() + durationMinutes * MINUTE
  if (now.getTime() < opens) {
    throw new ConflictError('Aún no abre el acceso para esta función.')
  }
  if (now.getTime() > closes) throw new ConflictError('La función de este boleto ya terminó.')
}

export function overlaps(aStart: Date, aMinutes: number, bStart: Date, bMinutes: number): boolean {
  return (
    aStart.getTime() < bStart.getTime() + bMinutes * MINUTE &&
    bStart.getTime() < aStart.getTime() + aMinutes * MINUTE
  )
}
