import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { createPlanValidator, votePlanValidator } from '#validators/plan_validator'

@inject()
export default class PlansController {
  constructor(private readonly container: AppContainer) {}

  async index({ auth, response }: HttpContext) {
    const data = await this.container.listMyPlans.execute(auth.getUserOrFail().id)
    return response.ok({ data })
  }

  async store({ auth, request, response }: HttpContext) {
    const { showtimeIds } = await request.validateUsing(createPlanValidator)
    const data = await this.container.createPlan.execute(auth.getUserOrFail().id, showtimeIds)
    return response.created({ data })
  }

  async show({ auth, params, response }: HttpContext) {
    const data = await this.container.getPlan.execute(String(params.code), auth.getUserOrFail().id)
    return response.ok({ data })
  }

  async vote({ auth, params, request, response }: HttpContext) {
    const { showtimeId } = await request.validateUsing(votePlanValidator)
    const data = await this.container.votePlan.execute(
      String(params.code),
      auth.getUserOrFail().id,
      showtimeId
    )
    return response.ok({ data })
  }
}
