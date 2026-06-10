import { defineStore } from 'pinia'
import { shallowRef } from 'vue'

import type { ProfileSummary } from '@/types/profile'

export const useProfileStore = defineStore('profile', () => {
  const summary = shallowRef<ProfileSummary | null>(null)

  function setSummary(nextSummary: ProfileSummary) {
    summary.value = nextSummary
  }

  return {
    summary,
    setSummary,
  }
})
