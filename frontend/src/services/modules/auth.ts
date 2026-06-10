import type { LoginPayload, LoginResult } from '@/types/auth'

import { request } from '../http/client'

export function login(payload: LoginPayload) {
  return request<LoginResult>('/api/v1/auth/login', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}
