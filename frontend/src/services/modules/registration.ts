import type { RegistrationProfile, RegistrationStatus, SubmitRegistrationPayload } from '@/types/registration'

import { request } from '../http/client'

export function getRegistrationProfile() {
  return request<RegistrationProfile>('/api/v1/registration/profile')
}

export function getRegistrationStatus(query?: { applicationType?: SubmitRegistrationPayload['applicationType'] }) {
  const params = new URLSearchParams()

  if (query?.applicationType) {
    params.set('applicationType', query.applicationType)
  }

  const search = params.toString()
  return request<RegistrationStatus>(`/api/v1/registration/status${search ? `?${search}` : ''}`)
}

export function submitRegistrationProfile(payload: SubmitRegistrationPayload) {
  return request<RegistrationProfile>('/api/v1/registration/submit', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}
