import type {
  MembershipEntity,
  UserMembershipEntity,
} from '#core/domain/entities/membership_entity'
import { DomainError } from '#core/domain/errors/domain_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { MembershipRepositoryPort } from '#core/application/ports/repositories/membership_repository_port'

export class ExtendMembershipUseCase {
  constructor(private readonly repo: MembershipRepositoryPort) {}

  async execute(
    userId: number,
    membershipId: number
  ): Promise<UserMembershipEntity> {
    const existing = await this.repo.findByUserId(userId)
    const active = existing.find(
      (m) => m.status === 'active' && new Date(m.expiresAt) > new Date()
    )
    if (!active) {
      throw new ResourceNotFoundError(
        'No tienes una membresía activa para ampliar.'
      )
    }
    // Cancelar la membresía actual y crear la nueva con el plan seleccionado.
    await this.repo.cancel(userId)
    return this.repo.subscribe(userId, membershipId)
  }
}

export class ListMembershipsUseCase {
  constructor(private readonly repo: MembershipRepositoryPort) {}

  async execute(): Promise<MembershipEntity[]> {
    return this.repo.findActive()
  }
}

export class ListMyMembershipsUseCase {
  constructor(private readonly repo: MembershipRepositoryPort) {}

  async execute(userId: number): Promise<UserMembershipEntity[]> {
    return this.repo.findByUserId(userId)
  }
}

export class SubscribeToMembershipUseCase {
  constructor(private readonly repo: MembershipRepositoryPort) {}

  async execute(
    userId: number,
    membershipId: number
  ): Promise<UserMembershipEntity> {
    const existing = await this.repo.findByUserId(userId)
    const active = existing.some(
      (m) => m.status === 'active' && new Date(m.expiresAt) > new Date()
    )
    if (active) {
      throw new DomainError(
        'Ya tienes una membresía activa.',
        'MEMBERSHIP_ALREADY_ACTIVE',
        409
      )
    }
    return this.repo.subscribe(userId, membershipId)
  }
}

export class CancelMyMembershipUseCase {
  constructor(private readonly repo: MembershipRepositoryPort) {}

  async execute(userId: number): Promise<void> {
    const memberships = await this.repo.findByUserId(userId)
    const active = memberships.find((m) => m.status === 'active')
    if (!active) {
      throw new ResourceNotFoundError('No tienes una membresía activa para cancelar.')
    }
    await this.repo.cancel(userId)
  }
}
