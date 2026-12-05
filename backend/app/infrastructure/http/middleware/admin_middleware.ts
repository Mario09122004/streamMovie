import type { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'

export default class AdminMiddleware {
  async handle(ctx: HttpContext, next: NextFn) {
    const user = ctx.auth.user
    if (!user) {
      return ctx.response.unauthorized({
        message: 'Debes iniciar sesión para acceder a este recurso.',
      })
    }

    if (user.role !== 'admin') {
      return ctx.response.forbidden({
        message: 'Acceso denegado. Se requiere rol de administrador.',
      })
    }

    return next()
  }
}

