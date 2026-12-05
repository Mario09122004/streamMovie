import hash from '@adonisjs/core/services/hash'
import type { PasswordHasherPort } from '#core/application/ports/services/password_hasher_port'

export class AdonisPasswordHasher implements PasswordHasherPort {
  async hash(plainText: string): Promise<string> {
    return hash.make(plainText)
  }

  async verify(hashedValue: string, plainText: string): Promise<boolean> {
    return hash.verify(hashedValue, plainText)
  }
}

