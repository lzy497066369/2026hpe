import type { Router } from 'vue-router'

import { useAuthStore } from '@/stores/auth'
import { AUTH_SESSION_EXPIRED_EVENT } from '@/types/auth'

export function setupAuthGuard(router: Router) {
  if (typeof window !== 'undefined') {
    window.addEventListener(AUTH_SESSION_EXPIRED_EVENT, () => {
      const currentRoute = router.currentRoute.value
      if (currentRoute.path === '/login') {
        return
      }

      void router.replace({
        path: '/login',
        query: { redirect: currentRoute.fullPath },
      })
    })
  }

  router.beforeEach(async (to) => {
    const authStore = useAuthStore()

    if (import.meta.env.DEV && import.meta.env.VITE_STATIC_FLOW === 'true') {
      return true
    }

    if (to.meta.requiresAuth) {
      const hasSession = await authStore.restoreSession()

      if (!hasSession) {
        return {
          path: '/login',
          query: { redirect: to.fullPath },
        }
      }

      return true
    }

    if (to.path === '/login' && authStore.isLoggedIn) {
      const hasSession = await authStore.restoreSession()
      return hasSession ? '/home' : true
    }

    return true
  })
}
