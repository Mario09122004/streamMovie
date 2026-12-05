import User from '#models/user'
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

  async countAll(): Promise<number> {
    const row = await User.query().count('* as total').first()
    return Number(row?.$extras.total ?? 0)
  }
}

