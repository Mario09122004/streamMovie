import User from '#models/user'
import type { TokenIssuerPort } from '#core/application/ports/services/token_issuer_port'

export class AdonisTokenIssuer implements TokenIssuerPort {
  async issue(userId: number): Promise<string> {
    const user = await User.findOrFail(userId)
    const token = await User.accessTokens.create(user)
    return token.value!.release()
  }

  async revokeCurrent(userId: number, tokenIdentifier: string | number | BigInt): Promise<void> {
    const user = await User.find(userId)
    if (!user) return
    await User.accessTokens.delete(user, tokenIdentifier)
  }
}
