import type { UserEntity } from '#core/domain/entities/user_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type {
  UpdateUserInput,
  UserRepositoryPort,
} from '#core/application/ports/repositories/user_repository_port'

export class GetProfileUseCase {
  constructor(private readonly users: UserRepositoryPort) {}

  async execute(userId: number): Promise<UserEntity> {
    const user = await this.users.findById(userId)
    if (!user) {
      throw new ResourceNotFoundError('Usuario no encontrado.')
    }
    return user
  }
}

export class UpdateProfileUseCase {
  constructor(private readonly users: UserRepositoryPort) {}

  async execute(userId: number, input: UpdateUserInput): Promise<UserEntity> {
    const updated = await this.users.update(userId, input)
    if (!updated) {
      throw new ResourceNotFoundError('Usuario no encontrado.')
    }
    return updated
  }
}

