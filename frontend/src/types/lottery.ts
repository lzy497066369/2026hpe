export type LotteryResultStatus = 'pending' | 'won' | 'lost'
export type PrizeClaimType = 'shipping' | 'pickup'

export interface LotteryQualification {
  sourceType?: string
  qualified: boolean
  chanceCount: number
  usedCount: number
  reason?: string
}

export interface Prize {
  id: string
  name: string
  level: string
  imageUrl?: string
}

export interface LotteryRecord {
  id: string
  resultStatus: LotteryResultStatus
  sourceType?: string
  prize?: Prize
  drawnAt?: string
}

export interface PrizeClaimRecord {
  id: string
  prize: Prize
  claimType?: PrizeClaimType
  claimStatus?: string
  claimedAt?: string
  receiverName?: string
  receiverPhone?: string
  receiverAddress?: string
  pickupName?: string
  pickupPhone?: string
  pickupEmployeeNo?: string
  pickupAddress?: string
  pickupRemark?: string
}

export interface LotteryAnnouncementWinner {
  id: string
  nickname: string
  employeeNo: string
}

export interface LotteryAnnouncement {
  fragrance: LotteryAnnouncementWinner[]
  dream: LotteryAnnouncementWinner[]
}

export interface PrizeClaimFormData {
  claimType?: PrizeClaimType
  receiverName: string
  receiverPhone: string
  receiverAddress?: string
  pickupName?: string
  pickupPhone?: string
  pickupEmployeeNo?: string
  pickupAddress?: string
  pickupRemark?: string
}
