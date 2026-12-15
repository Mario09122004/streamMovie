import { inject } from '@adonisjs/core'
import type { HttpContext } from '@adonisjs/core/http'
import { AppContainer } from '#infrastructure/container/app_container'
import {
  createReservationValidator,
  createSnackOrderValidator,
} from '#validators/booking_validator'

@inject()
export default class ReservationsController {
  constructor(private readonly container: AppContainer) {}

  async myReservations({ auth, response }: HttpContext) {
    const data = await this.container.listMyReservations.execute(auth.getUserOrFail().id)
    return response.ok({ data })
  }

  async snacks({ response }: HttpContext) {
    return response.ok({ data: await this.container.listSnacks.execute() })
  }

  async storeSnackOrder({ auth, request, response }: HttpContext) {
    const { cinemaId, snacks, couponCode } = await request.validateUsing(createSnackOrderValidator)
    const data = await this.container.createSnackOrder.execute(
      auth.getUserOrFail().id,
      cinemaId,
      snacks,
      couponCode
    )
    return response.created({ message: 'Pedido confirmado.', data })
  }

  async store({ auth, request, response }: HttpContext) {
    const { showtimeId, seatIds, snacks, couponCode } = await request.validateUsing(createReservationValidator)
    const data = await this.container.createReservation.execute(
      auth.getUserOrFail().id,
      showtimeId,
      seatIds,
      snacks,
      couponCode
    )
    return response.created({ message: 'Reservación confirmada exitosamente.', data })
  }

  async cancel({ auth, params, response }: HttpContext) {
    const data = await this.container.cancelReservation.execute(
      auth.getUserOrFail().id,
      Number(params.id)
    )
    return response.ok({ message: 'Reservación cancelada y asientos liberados.', data })
  }
}
