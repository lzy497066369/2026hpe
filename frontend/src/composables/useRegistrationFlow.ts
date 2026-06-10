import { computed, shallowRef } from 'vue'

import { registrationAuditStatusText } from '@/constants/statusMap'
import type { RegistrationAuditStatus } from '@/types/registration'

export function useRegistrationFlow(initialStatus: RegistrationAuditStatus = 'draft') {
  const auditStatus = shallowRef<RegistrationAuditStatus>(initialStatus)
  const auditStatusLabel = computed(() => registrationAuditStatusText[auditStatus.value])

  return {
    auditStatus,
    auditStatusLabel,
  }
}
