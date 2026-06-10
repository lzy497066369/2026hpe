import type { RouteLocationNormalized } from 'vue-router'

import type { RegistrationAuditStatus } from '@/types/registration'

export function canSubmitWork(status: RegistrationAuditStatus) {
  return status === 'approved'
}

export function needsRegistrationReview(to: RouteLocationNormalized) {
  return to.meta.requiresRegistrationApproved === true
}
