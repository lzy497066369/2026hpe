import type {
  LotteryAnnouncement,
  LotteryQualification,
  LotteryRecord,
  PrizeClaimFormData,
  PrizeClaimRecord,
} from '@/types/lottery'

import { request } from '../http/client'

export function getLotteryQualification(sourceType?: string) {
  const query = sourceType ? `?sourceType=${encodeURIComponent(sourceType)}` : ''
  return request<LotteryQualification>(`/api/v1/lottery/qualification${query}`)
}

export function drawLottery(sourceType?: string) {
  return request<LotteryRecord>('/api/v1/lottery/draw', {
    method: 'POST',
    body: JSON.stringify(sourceType ? { sourceType } : {}),
  })
}

export function submitPrizeClaim(recordId: string, payload: PrizeClaimFormData) {
  return request<PrizeClaimFormData>(`/api/v1/lottery/records/${recordId}/claim`, {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}

export function getMyPrizes() {
  return request<PrizeClaimRecord[]>('/api/v1/lottery/prizes/mine')
}

export function getLotteryAnnouncements() {
  return request<LotteryAnnouncement>('/api/v1/lottery/announcements')
}
