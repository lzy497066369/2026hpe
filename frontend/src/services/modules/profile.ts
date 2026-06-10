import type { ProfileSummary } from '@/types/profile'

import { request } from '../http/client'

export function getProfileSummary() {
  return request<ProfileSummary>('/api/v1/profile/summary')
}
