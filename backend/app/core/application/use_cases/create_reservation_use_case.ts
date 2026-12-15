import type {
  ReservationEntity,
  SnackEntity,
  SnackOrder,
} from '#core/domain/entities/booking_entity'
import { DomainError } from '#core/domain/errors/domain_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { ReservationRepositoryPort } from '#core/application/ports/repositories/reservation_repository_port'
import type { MembershipRepositoryPort } from '#core/application/ports/repositories/membership_repository_port'

export class CreateReservationUseCase {
  constructor(
    private readonly reservations: ReservationRepositoryPort,
    private readonly memberships: MembershipRepositoryPort
  ) {}

  async execute(
    userId: number,
    showtimeId: number,
    seatIds: number[],
    snacks: SnackOrder[] = [],
    couponCode: string | null = null
  ): Promise<ReservationEntity> {
    const uniqueSeatIds = [...new Set(seatIds)]
    if (uniqueSeatIds.length === 0) {
      throw new DomainError('Debes seleccionar al menos un asiento.', 'EMPTY_SEATS', 400)
    }

    const discountPercentage = await this.memberships.activeDiscountPercentage(userId)
    return this.reservations.createBooking(
      userId,
      showtimeId,
      uniqueSeatIds,
      snacks,
      discountPercentage,
      couponCode
    )
  }
}

export class CreateSnackOrderUseCase {
  constructor(
    private readonly reservations: ReservationRepositoryPort,
    private readonly memberships: MembershipRepositoryPort
  ) {}

  async execute(
    userId: number,
    cinemaId: number,
    snacks: SnackOrder[],
    couponCode: string | null = null
  ): Promise<ReservationEntity> {
    if (snacks.length === 0) {
      throw new DomainError('Elige al menos un producto.', 'EMPTY_ORDER', 400)
    }

    const discountPercentage = await this.memberships.activeDiscountPercentage(userId)
    return this.reservations.createSnackOrder(
      userId,
      cinemaId,
      snacks,
      discountPercentage,
      couponCode
    )
  }
}

export class ListSnacksUseCase {
  constructor(private readonly reservations: ReservationRepositoryPort) {}

  async execute(): Promise<SnackEntity[]> {
    return this.reservations.findActiveSnacks()
  }
}

export class ListMyReservationsUseCase {
  constructor(private readonly reservations: ReservationRepositoryPort) {}

  async execute(userId: number): Promise<ReservationEntity[]> {
    return this.reservations.findByUserId(userId)
  }
}

export class CancelReservationUseCase {
  constructor(private readonly reservations: ReservationRepositoryPort) {}

  async execute(userId: number, reservationId: number): Promise<ReservationEntity> {
    const cancelled = await this.reservations.cancelBooking(userId, reservationId)
    if (!cancelled) {
      throw new ResourceNotFoundError('Reservación no encontrada.')
    }
    return cancelled
  }
}
