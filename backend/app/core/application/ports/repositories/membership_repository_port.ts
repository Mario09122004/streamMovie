import type {
  MembershipEntity,
  UserMembershipEntity,
} from '#core/domain/entities/membership_entity'

export interface MembershipRepositoryPort {
  findActive(): Promise<MembershipEntity[]>
  findByUserId(userId: number): Promise<UserMembershipEntity[]>
  subscribe(userId: number, membershipId: number): Promise<UserMembershipEntity>
  cancel(userId: number): Promise<void>
  activeDiscountPercentage(userId: number): Promise<number>
}
