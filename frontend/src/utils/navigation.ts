import type { Router } from 'vue-router'

export function goBack(router: Router) {
  router.back()
}

export function goHome(router: Router) {
  void router.push('/home')
}
