import type {
  AdminEmployee,
  AdminEmployeePayload,
  AdminGameRecord,
  AdminPaginatedResult,
  AdminPrizeRecord,
  AdminStatisticsOverview,
  AdminWork,
  FinalAwardResult,
} from '@/types/admin'

import { request } from '../http/client'

function toQueryString(query?: Record<string, string | number | undefined>) {
  const params = new URLSearchParams()

  Object.entries(query ?? {}).forEach(([key, value]) => {
    if (value !== undefined) {
      params.set(key, String(value))
    }
  })

  const text = params.toString()

  return text ? `?${text}` : ''
}

export function getAdminStatisticsOverview() {
  return request<AdminStatisticsOverview>('/api/v1/admin/statistics/overview')
}

export function getAdminEmployees(query?: { keyword?: string; page?: number; pageSize?: number }) {
  return request<AdminPaginatedResult<AdminEmployee>>(`/api/v1/admin/employees${toQueryString(query)}`)
}

export function createAdminEmployee(payload: AdminEmployeePayload) {
  return request<AdminEmployee>('/api/v1/admin/employees', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}

export function updateAdminEmployee(employeeId: string, payload: Partial<AdminEmployeePayload>) {
  return request<AdminEmployee>(`/api/v1/admin/employees/${employeeId}`, {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}

export function deleteAdminEmployee(employeeId: string) {
  return request<{ success: boolean }>(`/api/v1/admin/employees/${employeeId}`, {
    method: 'DELETE',
  })
}

export function getAdminWorks(query?: { page?: number; pageSize?: number }) {
  return request<AdminPaginatedResult<AdminWork>>(`/api/v1/admin/works${toQueryString(query)}`)
}

export function updateAdminWork(workId: string, payload: Partial<AdminWork>) {
  return request<AdminWork>(`/api/v1/admin/works/${workId}`, {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}

export function approveAdminWork(workId: string) {
  return request<AdminWork>(`/api/v1/admin/works/${workId}/approve`, {
    method: 'POST',
  })
}

export function rejectAdminWork(workId: string) {
  return request<AdminWork>(`/api/v1/admin/works/${workId}/reject`, {
    method: 'POST',
  })
}

export function adjustAdminWorkVotes(workId: string, delta: number) {
  return request<AdminWork>(`/api/v1/admin/works/${workId}/adjust-votes`, {
    method: 'POST',
    body: JSON.stringify({ delta }),
  })
}

export function getAdminGameRecords(query?: { page?: number; pageSize?: number }) {
  return request<AdminPaginatedResult<AdminGameRecord>>(
    `/api/v1/admin/game-records${toQueryString(query)}`,
  )
}

export function updateAdminGameRecord(recordId: string, payload: Partial<AdminGameRecord>) {
  return request<AdminGameRecord>(`/api/v1/admin/game-records/${recordId}`, {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}

export function deleteAdminGameRecord(recordId: string) {
  return request<{ success: boolean }>(`/api/v1/admin/game-records/${recordId}`, {
    method: 'DELETE',
  })
}

export function getAdminPrizeRecords(query?: { page?: number; pageSize?: number }) {
  return request<AdminPaginatedResult<AdminPrizeRecord>>(
    `/api/v1/admin/prize-records${toQueryString(query)}`,
  )
}

export function updateAdminPrizeRecord(recordId: string, payload: Partial<AdminPrizeRecord>) {
  return request<AdminPrizeRecord>(`/api/v1/admin/prize-records/${recordId}`, {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}

export function calculateFinalAwards() {
  return request<FinalAwardResult>('/api/v1/admin/prize-records/calculate-final-awards', {
    method: 'POST',
  })
}
