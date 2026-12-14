export type MembershipStatus = 'active' | 'expired' | 'cancelled'

export interface MembershipEntity {
  id: number
  name: string
  description: string
  price: number
  durationMonths: number
  discountPercentage: number
  benefits: string[]
  isActive: boolean
}

export interface UserMembershipEntity {
  id: number
  userId: number
  membershipId: number
  membership: MembershipEntity
  startsAt: string
  expiresAt: string
  status: MembershipStatus
  autoRenew: boolean
}
