export interface AuthUser {
  id: string
  name: string
  phone?: string
  employeeNo?: string
  avatar?: string
}

export interface LoginPayload {
  employeeNo: string
  email: string
}

export interface LoginResult {
  token: string
  user: AuthUser
}
