import type { RegistrationAuditStatus } from './registration'

export interface ProfileSummary {
  userId: string
  name: string
  phone?: string
  address?: string
  registrationStatus: RegistrationAuditStatus
  workCount: number
  prizeCount: number
}

export interface UpdateProfilePayload {
  name?: string
  phone?: string
  address?: string
}
