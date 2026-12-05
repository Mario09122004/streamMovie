import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { updateProfileValidator } from '#validators/user_validator'

@inject()
export default class UsersController {
  constructor(private readonly container: AppContainer) {}

  async me({ auth, response }: HttpContext) {
    const user = await this.container.getProfile.execute(auth.getUserOrFail().id)
    return response.ok({ user })
  }

  async updateMe({ auth, request, response }: HttpContext) {
    const payload = await request.validateUsing(updateProfileValidator)
    const user = await this.container.updateProfile.execute(auth.getUserOrFail().id, payload)
    return response.ok({ message: 'Perfil actualizado correctamente.', user })
  }
}

