import { createHash, randomBytes } from 'node:crypto'
import type { UserRepositoryPort } from '#core/application/ports/repositories/user_repository_port'
import type { PasswordHasherPort } from '#core/application/ports/services/password_hasher_port'
import { DomainError } from '#core/domain/errors/domain_error'
import type { EmailSenderPort } from '#core/application/ports/services/email_sender_port'
import env from '#start/env'

const TOKEN_TTL_MINUTES = 30

const hashToken = (token: string) => createHash('sha256').update(token).digest('hex')

export class RequestPasswordResetUseCase {
  constructor(
    private readonly users: UserRepositoryPort,
    private readonly mailer: EmailSenderPort
  ) {}

  async execute(email: string): Promise<{ token?: string }> {
    const user = await this.users.findByEmailWithPassword(email.trim().toLowerCase())
    if (!user) return {}

    const token = randomBytes(32).toString('hex')
    const expiresAt = new Date(Date.now() + TOKEN_TTL_MINUTES * 60_000)
    await this.users.setPasswordResetToken(user.id, hashToken(token), expiresAt)
    const frontendUrl = env.get('FRONTEND_URL') ?? 'http://localhost:8080'
    await this.mailer.sendPasswordReset(
      user.email,
      `${frontendUrl.replace(/\/$/, '')}/?resetToken=${encodeURIComponent(token)}`
    )

    // The mail adapter can consume this value later. It is intentionally exposed only in development.
    return process.env.NODE_ENV === 'production' ? {} : { token }
  }
}

export class ResetPasswordUseCase {
  constructor(
    private readonly users: UserRepositoryPort,
    private readonly hasher: PasswordHasherPort
  ) {}

  async execute(token: string, password: string): Promise<void> {
    const user = await this.users.findByPasswordResetTokenHash(hashToken(token))
    if (!user) {
      throw new DomainError(
        'El enlace de recuperación no es válido o ya expiró.',
        'INVALID_PASSWORD_RESET_TOKEN'
      )
    }
    await this.users.updatePassword(user.id, await this.hasher.hash(password))
    await this.users.clearPasswordResetToken(user.id)
  }
}
