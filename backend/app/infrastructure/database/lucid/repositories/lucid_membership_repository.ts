import { DateTime } from 'luxon'
import Membership from '#models/membership'
import UserMembership from '#models/user_membership'
import type { MembershipRepositoryPort } from '#core/application/ports/repositories/membership_repository_port'
import type {
  MembershipEntity,
  UserMembershipEntity,
} from '#core/domain/entities/membership_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'

export class LucidMembershipRepository implements MembershipRepositoryPort {
  async findActive(): Promise<MembershipEntity[]> {
    const rows = await Membership.query()
      .where('isActive', true)
      .orderBy('price', 'asc')
    return rows.map((m) => ({
      id: m.id,
      name: m.name,
      description: m.description,
      price: m.price,
      durationMonths: m.durationMonths,
      discountPercentage: m.discountPercentage,
      benefits: m.benefits as string[],
      isActive: m.isActive,
    }))
  }

  async findByUserId(userId: number): Promise<UserMembershipEntity[]> {
    const rows = await UserMembership.query()
      .where('userId', userId)
      .preload('membership')
      .orderBy('createdAt', 'desc')
    return rows.map((r) => this.toUserMembershipEntity(r))
  }

  async subscribe(
    userId: number,
    membershipId: number
  ): Promise<UserMembershipEntity> {
    const membership = await Membership.findOrFail(membershipId)
    if (!membership.isActive) {
      throw new ResourceNotFoundError('Membresía no disponible.')
    }

    const startsAt = DateTime.now()
    const expiresAt = startsAt.plus({ months: membership.durationMonths })

    const row = await UserMembership.create({
      userId,
      membershipId,
      startsAt,
      expiresAt,
      status: 'active',
      autoRenew: false,
    })
    await row.load('membership')
    return this.toUserMembershipEntity(row)
  }

  async cancel(userId: number): Promise<void> {
    const row = await UserMembership.query()
      .where('userId', userId)
      .where('status', 'active')
      .first()
    if (!row) {
      throw new ResourceNotFoundError('No tienes una membresía activa.')
    }
    row.status = 'cancelled'
    await row.save()
  }

  async activeDiscountPercentage(userId: number): Promise<number> {
    const row = await UserMembership.query()
      .where('userId', userId)
      .where('status', 'active')
      .preload('membership')
      .first()
    if (!row) return 0
    const now = new Date()
    const expiresAt = row.expiresAt?.toJSDate() ?? now
    if (expiresAt <= now) return 0
    return row.membership?.discountPercentage ?? 0
  }

  private toUserMembershipEntity(row: UserMembership): UserMembershipEntity {
    return {
      id: row.id,
      userId: row.userId,
      membershipId: row.membershipId,
      membership: {
        id: row.membership!.id,
        name: row.membership!.name,
        description: row.membership!.description,
        price: row.membership!.price,
        durationMonths: row.membership!.durationMonths,
        discountPercentage: row.membership!.discountPercentage,
        benefits: row.membership!.benefits as string[],
        isActive: row.membership!.isActive,
      },
      startsAt: row.startsAt.toISO() ?? '',
      expiresAt: row.expiresAt.toISO() ?? '',
      status: row.status,
      autoRenew: row.autoRenew,
    }
  }
}
