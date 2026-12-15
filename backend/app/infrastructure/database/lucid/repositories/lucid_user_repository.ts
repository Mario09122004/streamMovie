import User from '#models/user'
import { DateTime } from 'luxon'
import type {
  UserCredentialsRecord,
  UserEntity,
} from '#core/domain/entities/user_entity'
import type {
  CreateUserInput,
  UpdateUserInput,
  UserRepositoryPort,
} from '#core/application/ports/repositories/user_repository_port'
import { toUserEntity } from '#infrastructure/database/lucid/repositories/lucid_mappers'

export class LucidUserRepository implements UserRepositoryPort {
  async findById(id: number): Promise<UserEntity | null> {
    const user = await User.find(id)
    return user ? toUserEntity(user) : null
  }

  async findByEmailWithPassword(email: string): Promise<UserCredentialsRecord | null> {
    const user = await User.findBy('email', email)
    if (!user) return null
    return {
      ...toUserEntity(user),
      passwordHash: user.password,
    }
  }

  async create(input: CreateUserInput): Promise<UserEntity> {
    const user = await User.create({
      fullName: input.fullName,
      email: input.email,
      password: input.passwordHash,
      role: input.role,
      phone: input.phone ?? null,
      preferredGenres: [],
    })
    return toUserEntity(user)
  }

  async update(userId: number, input: UpdateUserInput): Promise<UserEntity | null> {
    const user = await User.find(userId)
    if (!user) return null

    if (input.fullName !== undefined) user.fullName = input.fullName
    if (input.phone !== undefined) user.phone = input.phone
    if (input.avatarUrl !== undefined) user.avatarUrl = input.avatarUrl
    if (input.preferredGenres !== undefined) user.preferredGenres = input.preferredGenres

    await user.save()
    return toUserEntity(user)
  }

  async setPasswordResetToken(userId: number, tokenHash: string, expiresAt: Date): Promise<void> {
    const user = await User.find(userId)
    if (!user) return
    user.passwordResetTokenHash = tokenHash
    user.passwordResetExpiresAt = DateTime.fromJSDate(expiresAt)
    await user.save()
  }

  async findByPasswordResetTokenHash(tokenHash: string): Promise<{ id: number; email: string } | null> {
    const user = await User.query()
      .where('password_reset_token_hash', tokenHash)
      .where('password_reset_expires_at', '>', DateTime.now().toSQL()!)
      .first()
    return user ? { id: user.id, email: user.email } : null
  }

  async updatePassword(userId: number, passwordHash: string): Promise<void> {
    const user = await User.find(userId)
    if (!user) return
    user.password = passwordHash
    await user.save()
  }

  async clearPasswordResetToken(userId: number): Promise<void> {
    const user = await User.find(userId)
    if (!user) return
    user.passwordResetTokenHash = null
    user.passwordResetExpiresAt = null
    await user.save()
  }

  async countAll(): Promise<number> {
    const row = await User.query().count('* as total').first()
    return Number(row?.$extras.total ?? 0)
  }
}
