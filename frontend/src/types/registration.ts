export type RegistrationAuditStatus = 'draft' | 'submitted' | 'under_review' | 'approved' | 'rejected'

export interface RegistrationProfile {
  id: string
  userId: string
  employeeNo: string
  name: string
  department: string
  contact: string
  materialFileId?: string
  auditStatus: RegistrationAuditStatus
  auditRemark?: string
  submittedAt?: string
  reviewedAt?: string
}
