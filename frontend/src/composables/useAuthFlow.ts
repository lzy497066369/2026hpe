import { shallowRef } from 'vue'

export function useAuthFlow() {
  const isSubmitting = shallowRef(false)

  async function submitLogin() {
    isSubmitting.value = true
    try {
      // Wire to services/modules/auth after the login contract is finalized.
    } finally {
      isSubmitting.value = false
    }
  }

  return {
    isSubmitting,
    submitLogin,
  }
}
