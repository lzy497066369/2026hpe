export interface AuthUser {
  id: string
  name: string
  nickname?: string
  phone?: string
  employeeNo?: string
  email?: string
  avatar?: string
}

export interface LoginPayload {
  employeeNo: string
  email: string
  nickname?: string
}

export interface LoginResult {
  token: string
  user: AuthUser
}

export interface LogoutResult {
  success: boolean
}

export const AUTH_TOKEN_STORAGE_KEY = 'hpe_activity_token'
export const AUTH_USER_STORAGE_KEY = 'hpe_activity_user'
export const AUTH_SESSION_EXPIRED_EVENT = 'hpe:auth:session-expired'
