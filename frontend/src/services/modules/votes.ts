import type { VoteRequest, VoteResult } from '@/types/vote'

import { request } from '../http/client'

export function submitVote(payload: VoteRequest) {
  return request<VoteResult>('/api/v1/votes', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}
