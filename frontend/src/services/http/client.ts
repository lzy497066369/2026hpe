import { AUTH_SESSION_EXPIRED_EVENT, AUTH_TOKEN_STORAGE_KEY, AUTH_USER_STORAGE_KEY } from '@/types/auth'

export interface ApiResponse<T> {
  code: number
  message: string
  data: T
  request_id: string
}

export class ApiRequestError extends Error {
  code: number
  status: number
  requestId?: string
  data?: unknown

  constructor(message: string, options: { code?: number; status: number; requestId?: string; data?: unknown }) {
    super(message)
    this.name = 'ApiRequestError'
    this.code = options.code ?? -1
    this.status = options.status
    this.requestId = options.requestId
    this.data = options.data
  }
}

const JSON_CONTENT_TYPE = 'application/json'
const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL as string | undefined)?.replace(/\/$/, '') ?? ''

function buildUrl(url: string) {
  if (/^https?:\/\//.test(url)) {
    return url
  }

  return `${API_BASE_URL}${url}`
}

function getStoredToken() {
  if (typeof window === 'undefined') {
    return ''
  }

  return window.localStorage.getItem(AUTH_TOKEN_STORAGE_KEY) ?? ''
}

function createHeaders(init?: RequestInit) {
  const headers = new Headers(init?.headers)
  const isFormData = typeof FormData !== 'undefined' && init?.body instanceof FormData

  if (!headers.has('Accept')) {
    headers.set('Accept', JSON_CONTENT_TYPE)
  }

  if (!isFormData && init?.body !== undefined && !headers.has('Content-Type')) {
    headers.set('Content-Type', JSON_CONTENT_TYPE)
  }

  const token = getStoredToken()
  if (token && !headers.has('Authorization')) {
    headers.set('Authorization', `Bearer ${token}`)
  }

  return headers
}

export async function request<T>(url: string, init?: RequestInit): Promise<ApiResponse<T>> {
  const response = await fetch(buildUrl(url), {
    ...init,
    headers: createHeaders(init),
  })

  const rawText = await response.text()
  let payload: ApiResponse<T> | null = null

  if (rawText) {
    try {
      payload = JSON.parse(rawText) as ApiResponse<T>
    } catch {
      throw new ApiRequestError('Invalid JSON response.', {
        status: response.status,
        data: rawText,
      })
    }
  }

  if (!response.ok || payload?.code !== 0) {
    if (response.status === 401) {
      clearStoredSession()
    }

    throw new ApiRequestError(payload?.message ?? `Request failed with status ${response.status}`, {
      code: payload?.code,
      status: response.status,
      requestId: payload?.request_id,
      data: payload?.data,
    })
  }

  if (payload === null) {
    throw new ApiRequestError('Empty response body.', {
      status: response.status,
    })
  }

  return payload
}

function clearStoredSession() {
  if (typeof window === 'undefined') {
    return
  }

  window.localStorage.removeItem(AUTH_TOKEN_STORAGE_KEY)
  window.localStorage.removeItem(AUTH_USER_STORAGE_KEY)
  window.dispatchEvent(new Event(AUTH_SESSION_EXPIRED_EVENT))
}
