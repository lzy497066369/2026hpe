import type { PrizeClaimType } from './lottery'
import type { Pagination, WorkItem } from './work'

export interface AdminEmployee {
  id: string
  name: string
  preferredName: string
  employeeNo: string
  email: string
  nickname?: string
  phone?: string
  city?: string
  workAddressCode?: string
  role: 'user' | 'admin'
  status: 'active' | 'disabled'
}

export interface AdminEmployeePayload {
  name: string
  employeeNo: string
  email: string
  nickname?: string
  phone?: string
  city?: string
  workAddressCode?: string
  role?: 'user' | 'admin'
}

export interface AdminPaginatedResult<T> {
  data: T[]
  current_page: number
  per_page: number
  total: number
}

export interface AdminStatisticsOverview {
  loginUserCount: number
  workParticipantCount: number
  workTotalCount: number
  workCountsByTrack: Array<{
    group: string
    type: string
    count: number
  }>
  registrationParticipantCount?: number
  gameParticipantCount: number
  gamePlayTotalCount: number
}

export interface AdminGameRecord {
  id: number
  user_id: number
  distance: number
  score: number
  duration: number
  played_at?: string
}

export interface AdminPrizeRecord {
  id: number
  user_id: number
  prize_id?: number
  result_status: 'pending' | 'won' | 'lost'
  drawn_at?: string
  prize?: {
    id: number
    name: string
    level: string
    image_url?: string
  }
  prize_claim?: {
    claim_type: PrizeClaimType
    claim_status: string
  }
}

export interface FinalAwardResult {
  talentAwards: number
  gameAwards: number
  participationAwards: number
}

export type AdminWork = WorkItem & Record<string, unknown>

export interface AdminWorkPaginator {
  data: AdminWork[]
  pagination?: Pagination
}
