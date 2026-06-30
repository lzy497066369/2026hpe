import { defineStore } from 'pinia'
import { computed, shallowRef } from 'vue'

import type { AuthUser } from '@/types/auth'
import { AUTH_SESSION_EXPIRED_EVENT, AUTH_TOKEN_STORAGE_KEY, AUTH_USER_STORAGE_KEY } from '@/types/auth'
import { ApiRequestError } from '@/services/http/client'
import { getCurrentUser } from '@/services/modules/auth'

function readStoredToken() {
  if (typeof window === 'undefined') {
    return ''
  }

  return window.localStorage.getItem(AUTH_TOKEN_STORAGE_KEY) ?? ''
}

function readStoredUser() {
  if (typeof window === 'undefined') {
    return null
  }

  const rawUser = window.localStorage.getItem(AUTH_USER_STORAGE_KEY)
  if (!rawUser) {
    return null
  }

  try {
    return JSON.parse(rawUser) as AuthUser
  } catch {
    window.localStorage.removeItem(AUTH_USER_STORAGE_KEY)
    return null
  }
}

function writeStoredToken(token: string) {
  if (typeof window === 'undefined') {
    return
  }

  if (token) {
    window.localStorage.setItem(AUTH_TOKEN_STORAGE_KEY, token)
    return
  }

  window.localStorage.removeItem(AUTH_TOKEN_STORAGE_KEY)
}

function writeStoredUser(nextUser: AuthUser | null) {
  if (typeof window === 'undefined') {
    return
  }

  if (nextUser) {
    window.localStorage.setItem(AUTH_USER_STORAGE_KEY, JSON.stringify(nextUser))
    return
  }

  window.localStorage.removeItem(AUTH_USER_STORAGE_KEY)
}

export const useAuthStore = defineStore('auth', () => {
  const token = shallowRef(readStoredToken())
  const user = shallowRef<AuthUser | null>(readStoredUser())
  const isRestoringSession = shallowRef(false)
  const hasRestoredSession = shallowRef(false)

  const isLoggedIn = computed(() => token.value.length > 0)
  const hasUsableSession = computed(() => isLoggedIn.value && user.value !== null)

  function setSession(nextToken: string, nextUser: AuthUser) {
    token.value = nextToken
    user.value = nextUser
    writeStoredToken(nextToken)
    writeStoredUser(nextUser)
    hasRestoredSession.value = true
  }

  function setUser(nextUser: AuthUser | null) {
    user.value = nextUser
    writeStoredUser(nextUser)
  }

  function clearSession() {
    token.value = ''
    user.value = null
    hasRestoredSession.value = true
    writeStoredToken('')
    writeStoredUser(null)
  }

  async function restoreSession() {
    if (!token.value || user.value || isRestoringSession.value || hasRestoredSession.value) {
      return hasUsableSession.value
    }

    isRestoringSession.value = true

    try {
      const response = await getCurrentUser()
      setUser(response.data)
      hasRestoredSession.value = true
      return true
    } catch (error) {
      if (error instanceof ApiRequestError && error.status === 401) {
        clearSession()
        return false
      }

      hasRestoredSession.value = true
      return isLoggedIn.value
    } finally {
      isRestoringSession.value = false
    }
  }

  const store = {
    token,
    user,
    isRestoringSession,
    hasRestoredSession,
    isLoggedIn,
    hasUsableSession,
    setSession,
    setUser,
    clearSession,
    restoreSession,
  }

  if (typeof window !== 'undefined') {
    window.addEventListener(AUTH_SESSION_EXPIRED_EVENT, clearSession)
  }

  return store
})
