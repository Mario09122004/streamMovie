export interface PasswordHasherPort {
  hash(plainText: string): Promise<string>
  verify(hashedValue: string, plainText: string): Promise<boolean>
}

