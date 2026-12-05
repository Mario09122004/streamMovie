import type { TokenIssuerPort } from '#core/application/ports/services/token_issuer_port'

export class LogoutUserUseCase {
  constructor(private readonly tokenIssuer: TokenIssuerPort) {}

  async execute(userId: number, tokenIdentifier: string | number | BigInt): Promise<void> {
    await this.tokenIssuer.revokeCurrent(userId, tokenIdentifier)
  }
}
