import type { ApplicationService } from '@adonisjs/core/types'
import { AppContainer, appContainer } from '#infrastructure/container/app_container'

export default class AppProvider {
  constructor(protected app: ApplicationService) {}

  register() {
    this.app.container.singleton(AppContainer, () => appContainer)
  }

  async ready() {
    if (this.app.getEnvironment() === 'web') {
      const container = await this.app.container.make(AppContainer)
      await container.bootstrapService.run()
      container.bootstrapService.startShowtimeScheduler()
    }
  }

  async shutdown() {
    const container = await this.app.container.make(AppContainer)
    container.bootstrapService.stopShowtimeScheduler()
  }
}
