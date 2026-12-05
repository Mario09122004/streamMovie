import app from '@adonisjs/core/services/app'
import { HttpContext, ExceptionHandler } from '@adonisjs/core/http'
import { DomainError } from '#core/domain/errors/domain_error'

export default class HttpExceptionHandler extends ExceptionHandler {
  protected debug = !app.inProduction

  async handle(error: unknown, ctx: HttpContext) {
    if (error instanceof DomainError) {
      return ctx.response.status(error.statusCode).send({
        code: error.code,
        message: error.message,
      })
    }
    return super.handle(error, ctx)
  }

  async report(error: unknown, ctx: HttpContext) {
    if (error instanceof DomainError && error.statusCode < 500) {
      return
    }
    return super.report(error, ctx)
  }
}
