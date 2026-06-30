import type { ProfileSummary, UpdateProfilePayload } from '@/types/profile'

import { request } from '../http/client'

export function getProfileSummary() {
  return request<ProfileSummary>('/api/v1/profile/summary')
}

export function updateProfile(payload: UpdateProfilePayload) {
  return request<ProfileSummary>('/api/v1/profile', {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}
