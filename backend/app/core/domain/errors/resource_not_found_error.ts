import { DomainError } from '#core/domain/errors/domain_error'

export class ResourceNotFoundError extends DomainError {
  constructor(message = 'Recurso no encontrado.') {
    super(message, 'RESOURCE_NOT_FOUND', 404)
  }
}

