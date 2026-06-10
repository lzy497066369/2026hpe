import { defineStore } from 'pinia'
import { computed, shallowRef } from 'vue'

import type { AuthUser } from '@/types/auth'

export const useAuthStore = defineStore('auth', () => {
  const token = shallowRef('')
  const user = shallowRef<AuthUser | null>(null)

  const isLoggedIn = computed(() => token.value.length > 0)

  function setSession(nextToken: string, nextUser: AuthUser) {
    token.value = nextToken
    user.value = nextUser
  }

  function clearSession() {
    token.value = ''
    user.value = null
  }

  return {
    token,
    user,
    isLoggedIn,
    setSession,
    clearSession,
  }
})
