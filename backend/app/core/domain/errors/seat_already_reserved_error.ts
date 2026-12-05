import { DomainError } from '#core/domain/errors/domain_error'

export class SeatAlreadyReservedError extends DomainError {
  constructor(message = 'Uno o más asientos seleccionados ya fueron reservados.') {
    super(message, 'SEAT_ALREADY_RESERVED', 409)
  }
}

