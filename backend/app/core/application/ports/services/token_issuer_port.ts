export interface TokenIssuerPort {
  issue(userId: number): Promise<string>
  revokeCurrent(userId: number, tokenIdentifier: string | number | BigInt): Promise<void>
}
