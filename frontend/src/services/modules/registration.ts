import type { RegistrationProfile, RegistrationStatus, SubmitRegistrationPayload } from '@/types/registration'

import { request } from '../http/client'

export function getRegistrationProfile() {
  return request<RegistrationProfile>('/api/v1/registration/profile')
}

export function getRegistrationStatus() {
  return request<RegistrationStatus>('/api/v1/registration/status')
}

export function submitRegistrationProfile(payload: SubmitRegistrationPayload) {
  return request<RegistrationProfile>('/api/v1/registration/submit', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}
