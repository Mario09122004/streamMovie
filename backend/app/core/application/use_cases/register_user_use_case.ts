import type { AuthSessionEntity } from '#core/domain/entities/user_entity'
import { ConflictError } from '#core/domain/errors/conflict_error'
import type { UserRepositoryPort } from '#core/application/ports/repositories/user_repository_port'
import type { PasswordHasherPort } from '#core/application/ports/services/password_hasher_port'
import type { TokenIssuerPort } from '#core/application/ports/services/token_issuer_port'

export interface RegisterUserCommand {
  fullName: string
  email: string
  password: string
  phone?: string | null
}

export class RegisterUserUseCase {
  constructor(
    private readonly users: UserRepositoryPort,
    private readonly hasher: PasswordHasherPort,
    private readonly tokenIssuer: TokenIssuerPort
  ) {}

  async execute(command: RegisterUserCommand): Promise<AuthSessionEntity> {
    const normalizedEmail = command.email.trim().toLowerCase()
    const existing = await this.users.findByEmailWithPassword(normalizedEmail)
    if (existing) {
      throw new ConflictError('Ya existe una cuenta registrada con este correo electrónico.')
    }

    const passwordHash = await this.hasher.hash(command.password)
    const user = await this.users.create({
      fullName: command.fullName.trim(),
      email: normalizedEmail,
      passwordHash,
      role: 'user',
      phone: command.phone ?? null,
    })

    const token = await this.tokenIssuer.issue(user.id)
    return { type: 'bearer', token, user }
  }
}

