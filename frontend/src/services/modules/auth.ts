import type { AuthUser, LoginPayload, LoginResult, LogoutResult } from '@/types/auth'

import { request } from '../http/client'

export function login(payload: LoginPayload) {
  return request<LoginResult>('/api/v1/auth/login', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}

export function getCurrentUser() {
  return request<AuthUser>('/api/v1/auth/me')
}

export function logout() {
  return request<LogoutResult>('/api/v1/auth/logout', {
    method: 'POST',
  })
}
