import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import {
  loginValidator,
  registerValidator,
  requestPasswordResetValidator,
  resetPasswordValidator,
} from '#validators/auth_validator'

@inject()
export default class AuthController {
  constructor(private readonly container: AppContainer) {}

  async register({ request, response }: HttpContext) {
    const payload = await request.validateUsing(registerValidator)
    const session = await this.container.registerUser.execute(payload)
    return response.created({ message: 'Usuario registrado correctamente.', ...session })
  }

  async login({ request, response }: HttpContext) {
    const { email, password } = await request.validateUsing(loginValidator)
    const session = await this.container.loginUser.execute(email, password)
    return response.ok({ message: 'Inicio de sesión exitoso.', ...session })
  }

  async requestPasswordReset({ request, response }: HttpContext) {
    const { email } = await request.validateUsing(requestPasswordResetValidator)
    const result = await this.container.requestPasswordReset.execute(email)
    return response.ok({
      message: 'Si existe una cuenta con ese correo, recibirás instrucciones para restablecer tu contraseña.',
      ...(result.token ? { developmentToken: result.token } : {}),
    })
  }

  async resetPassword({ request, response }: HttpContext) {
    const payload = await request.validateUsing(resetPasswordValidator)
    await this.container.resetPassword.execute(payload.token, payload.password)
    return response.ok({ message: 'Contraseña actualizada correctamente.' })
  }

  async logout({ auth, response }: HttpContext) {
    const user = auth.getUserOrFail()
    if (user.currentAccessToken) {
      await this.container.logoutUser.execute(user.id, user.currentAccessToken.identifier)
    }
    return response.ok({ message: 'Sesión cerrada correctamente.' })
  }
}
