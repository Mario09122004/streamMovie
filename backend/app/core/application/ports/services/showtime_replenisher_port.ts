export interface ShowtimeReplenisherPort {
  ensureFreshWindow(force?: boolean): Promise<void>
}

