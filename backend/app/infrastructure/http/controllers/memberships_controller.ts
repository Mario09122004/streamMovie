import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import { subscribeMembershipValidator, extendMembershipValidator } from '#validators/membership_validator'

@inject()
export default class MembershipsController {
  constructor(private readonly container: AppContainer) {}

  async index({ response }: HttpContext) {
    const data = await this.container.listMemberships.execute()
    return response.ok({ data })
  }

  async me({ auth, response }: HttpContext) {
    const userId = auth.getUserOrFail().id
    const data = await this.container.listMyMemberships.execute(userId)
    return response.ok({ data })
  }

  async subscribe({ auth, request, response }: HttpContext) {
    const { membershipId } = await request.validateUsing(subscribeMembershipValidator)
    const userId = auth.getUserOrFail().id
    const data = await this.container.subscribeToMembership.execute(userId, membershipId)
    return response.created({ message: 'Membresía activada correctamente.', data })
  }

  async cancel({ auth, response }: HttpContext) {
    const userId = auth.getUserOrFail().id
    await this.container.cancelMyMembership.execute(userId)
    return response.ok({ message: 'Membresía cancelada.' })
  }

  async extend({ auth, request, response }: HttpContext) {
    const { membershipId } = await request.validateUsing(extendMembershipValidator)
    const userId = auth.getUserOrFail().id
    const data = await this.container.extendMembership.execute(userId, membershipId)
    return response.ok({ message: 'Membresía ampliada correctamente.', data })
  }
}
