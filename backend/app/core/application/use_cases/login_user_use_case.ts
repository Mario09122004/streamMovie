import type { AuthSessionEntity } from '#core/domain/entities/user_entity'
import { UnauthorizedActionError } from '#core/domain/errors/unauthorized_action_error'
import type { UserRepositoryPort } from '#core/application/ports/repositories/user_repository_port'
import type { PasswordHasherPort } from '#core/application/ports/services/password_hasher_port'
import type { TokenIssuerPort } from '#core/application/ports/services/token_issuer_port'

export class LoginUserUseCase {
  constructor(
    private readonly users: UserRepositoryPort,
    private readonly hasher: PasswordHasherPort,
    private readonly tokenIssuer: TokenIssuerPort
  ) {}

  async execute(email: string, password: string): Promise<AuthSessionEntity> {
    const normalizedEmail = email.trim().toLowerCase()
    const record = await this.users.findByEmailWithPassword(normalizedEmail)

    if (!record) {
      throw new UnauthorizedActionError('Credenciales inválidas.', 401)
    }

    const isValid = await this.hasher.verify(record.passwordHash, password)
    if (!isValid) {
      throw new UnauthorizedActionError('Credenciales inválidas.', 401)
    }

    const token = await this.tokenIssuer.issue(record.id)
    const { passwordHash: _, ...user } = record
    return { type: 'bearer', token, user }
  }
}

