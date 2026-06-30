export type RegistrationAuditStatus = 'draft' | 'submitted' | 'under_review' | 'approved' | 'rejected'

export const REGISTRATION_SUBMITTED_FLASH_KEY = 'hpe_registration_submitted_flash'

export interface RegistrationProfile {
  id: string
  userId: string
  employeeNo: string
  email?: string
  name: string
  department: string
  contact: string
  materialFileId?: string
  materialFileIds?: string[]
  materialFiles?: RegistrationMaterialFile[]
  auditStatus: RegistrationAuditStatus
  auditRemark?: string
  submittedAt?: string
  reviewedAt?: string
}

export interface RegistrationMaterialFile {
  id: string
  name: string
  url: string
  mimeType: string
  size: number
}

export interface RegistrationStatus {
  auditStatus: RegistrationAuditStatus
  auditRemark?: string | null
  submittedAt?: string | null
  reviewedAt?: string | null
}

export interface SubmitRegistrationPayload {
  applicationType?: 'registration' | 'extra_quota'
  employeeNo?: string
  email?: string
  name?: string
  department?: string
  contact?: string
  materialFileId?: string
  materialFileIds?: string[]
}
