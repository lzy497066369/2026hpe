import type { Router } from 'vue-router'

import { useActivityStore } from '@/stores/activity'
import { useAuthStore } from '@/stores/auth'

export function setupAuthGuard(router: Router) {
  router.beforeEach((to) => {
    const authStore = useAuthStore()
    const activityStore = useActivityStore()

    if (import.meta.env.DEV && import.meta.env.VITE_STATIC_FLOW === 'true') {
      return true
    }

    if (to.meta.requiresAuth && !authStore.isLoggedIn && !activityStore.isLoggedIn) {
      return {
        path: '/login',
        query: { redirect: to.fullPath },
      }
    }

    return true
  })
}
