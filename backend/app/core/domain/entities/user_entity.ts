export type UserRole = 'user' | 'admin'

export interface UserEntity {
  id: number
  fullName: string | null
  email: string
  role: UserRole
  phone: string | null
  avatarUrl: string | null
  preferredGenres: number[]
}

export interface UserCredentialsRecord extends UserEntity {
  passwordHash: string
}

export interface AuthSessionEntity {
  type: 'bearer'
  token: string
  user: UserEntity
}

