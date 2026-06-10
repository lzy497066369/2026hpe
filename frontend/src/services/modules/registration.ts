import type { RegistrationProfile } from '@/types/registration'

import { request } from '../http/client'

export function getRegistrationProfile() {
  return request<RegistrationProfile>('/api/v1/registration/profile')
}

export function submitRegistrationProfile(payload: Partial<RegistrationProfile>) {
  return request<RegistrationProfile>('/api/v1/registration/submit', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}
