import { shallowRef } from 'vue'

import type { WorkType } from '@/types/work'

export function useWorkSubmit(workType: WorkType) {
  const isSubmitting = shallowRef(false)

  async function submitWork() {
    isSubmitting.value = true
    try {
      // Upload completion and business submission must stay separate.
      return workType
    } finally {
      isSubmitting.value = false
    }
  }

  return {
    isSubmitting,
    submitWork,
  }
}
