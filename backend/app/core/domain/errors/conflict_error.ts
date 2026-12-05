import { DomainError } from '#core/domain/errors/domain_error'

export class ConflictError extends DomainError {
  constructor(message = 'Conflicto con un recurso existente.') {
    super(message, 'CONFLICT', 409)
  }
}

