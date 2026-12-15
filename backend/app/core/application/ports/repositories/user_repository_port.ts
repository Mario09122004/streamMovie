import type {
  UserCredentialsRecord,
  UserEntity,
  UserRole,
} from '#core/domain/entities/user_entity'

export interface CreateUserInput {
  fullName: string
  email: string
  passwordHash: string
  role: UserRole
  phone?: string | null
}

export interface UpdateUserInput {
  fullName?: string
  phone?: string | null
  avatarUrl?: string | null
  preferredGenres?: number[]
}

export interface UserRepositoryPort {
  findById(id: number): Promise<UserEntity | null>
  findByEmailWithPassword(email: string): Promise<UserCredentialsRecord | null>
  create(input: CreateUserInput): Promise<UserEntity>
  update(userId: number, input: UpdateUserInput): Promise<UserEntity | null>
  setPasswordResetToken(userId: number, tokenHash: string, expiresAt: Date): Promise<void>
  findByPasswordResetTokenHash(tokenHash: string): Promise<{ id: number; email: string } | null>
  updatePassword(userId: number, passwordHash: string): Promise<void>
  clearPasswordResetToken(userId: number): Promise<void>
  countAll(): Promise<number>
}
