import { DateTime } from 'luxon'
import type { TicketValidationResultEntity } from '#core/domain/entities/booking_entity'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { ReservationRepositoryPort } from '#core/application/ports/repositories/reservation_repository_port'

export class ValidateTicketUseCase {
  constructor(private readonly reservations: ReservationRepositoryPort) {}

  async execute(rawCode: string, adminUserId: number): Promise<TicketValidationResultEntity> {
    const normalizedCode = rawCode.trim().replace(/\s+/g, '').toUpperCase()
    if (!normalizedCode) {
      throw new ResourceNotFoundError('Boleto no encontrado o código inválido')
    }

    const attempt = await this.reservations.validateByCode(normalizedCode, adminUserId)
    if (attempt.outcome === 'not_found') {
      throw new ResourceNotFoundError('Boleto no encontrado o código inválido')
    }
    if (attempt.outcome === 'cancelled') {
      throw new ConflictError('Este boleto fue cancelado y no es válido para ingresar')
    }
    if (attempt.outcome === 'already_validated') {
      const formatted = this.formatValidatedAt(attempt.validatedAt)
      throw new ConflictError(`Acceso denegado: este boleto ya fue utilizado el ${formatted}`)
    }

    const res = attempt.reservation
    const showtime = res.showtime
    return {
      reservationId: res.id,
      reservationCode: res.reservationCode,
      status: res.status,
      validatedAt: res.validatedAt ?? new Date().toISOString(),
      totalAmount: res.totalAmount,
      holderName: res.holderName ?? 'Cliente CineHUB',
      movieTitle:
        showtime?.movieTitle ?? (res.showtimeId ? 'Función de Cine' : 'Pedido de dulcería'),
      posterUrl: showtime?.moviePosterUrl ?? null,
      classification: showtime?.movieClassification ?? 'B',
      cinemaName: showtime?.cinemaName ?? res.pickupCinemaName ?? 'CineHUB',
      roomName: showtime?.roomName ?? showtime?.room?.name ?? (res.showtimeId ? 'Sala' : ''),
      format: showtime?.format ?? '',
      date: showtime?.date ?? '',
      time: showtime?.time ?? '',
      seats: res.seats.map((s) => s.seatCode).filter((c) => c.length > 0),
      snacks: res.snacks.map((s) => `${s.quantity} × ${s.name}`),
    }
  }

  private formatValidatedAt(iso: string | null): string {
    if (!iso) return 'registro previo'
    const dt = DateTime.fromISO(iso)
    return dt.isValid ? dt.toFormat('dd/MM/yyyy HH:mm') : iso
  }
}
