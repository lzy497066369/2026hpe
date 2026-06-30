import type {
  LotteryQualification,
  LotteryRecord,
  PrizeClaimFormData,
  PrizeClaimRecord,
} from '@/types/lottery'

import { request } from '../http/client'

export function getLotteryQualification() {
  return request<LotteryQualification>('/api/v1/lottery/qualification')
}

export function drawLottery() {
  return request<LotteryRecord>('/api/v1/lottery/draw', {
    method: 'POST',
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
