import type { RegistrationAuditStatus } from './registration'
import type { PrizeClaimType } from './lottery'

export interface ProfileSummary {
  userId: string
  name: string
  phone?: string
  city?: string
  address?: string
  claimType?: PrizeClaimType
  receiverName?: string
  receiverPhone?: string
  receiverAddress?: string
  pickupName?: string
  pickupPhone?: string
  pickupEmployeeNo?: string
  pickupAddress?: string
  pickupRemark?: string
  registrationStatus: RegistrationAuditStatus
  workCount: number
  prizeCount: number
}

export interface UpdateProfilePayload {
  phone?: string
  address?: string
  claimType?: PrizeClaimType
  receiverName?: string
  receiverPhone?: string
  receiverAddress?: string
  pickupName?: string
  pickupPhone?: string
  pickupEmployeeNo?: string
  pickupAddress?: string
  pickupRemark?: string
}
