import { DomainError } from '#core/domain/errors/domain_error'

export class UnauthorizedActionError extends DomainError {
  constructor(message = 'No tienes permisos para realizar esta acción.', statusCode = 403) {
    super(message, statusCode === 401 ? 'UNAUTHENTICATED' : 'FORBIDDEN', statusCode)
  }
}

