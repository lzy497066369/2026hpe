import type {
  Pagination,
  SubmitWorkPayload,
  UpdateWorkPayload,
  WorkItem,
  WorkListQuery,
  WorkListResult,
} from '@/types/work'

import { request } from '../http/client'

function toQueryString(query?: object) {
  const params = new URLSearchParams()

  Object.entries(query ?? {}).forEach(([key, value]) => {
    if (value !== undefined) {
      params.set(key, String(value))
    }
  })

  const text = params.toString()

  return text ? `?${text}` : ''
}

function normalizeWorkListResult(
  data: WorkItem[] | WorkListResult,
  query?: Pick<WorkListQuery, 'page' | 'pageSize'>,
): WorkListResult {
  if (Array.isArray(data)) {
    const page = query?.page ?? 1
    const pageSize = query?.pageSize ?? (data.length || 10)
    const pagination: Pagination = {
      page,
      pageSize,
      total: data.length,
      hasMore: false,
    }

    return {
      items: data,
      pagination,
    }
  }

  return data
}

export function getWorks(query?: WorkListQuery) {
  return request<WorkItem[] | WorkListResult>(`/api/v1/works${toQueryString(query)}`).then((response) => ({
    ...response,
    data: normalizeWorkListResult(response.data, query),
  }))
}

export function getWorkDetail(workId: string) {
  return request<WorkItem>(`/api/v1/works/${workId}`)
}

export function getMyWorks(query?: Pick<WorkListQuery, 'page' | 'pageSize'>) {
  return request<WorkItem[] | WorkListResult>(`/api/v1/works/mine${toQueryString(query)}`).then((response) => ({
    ...response,
    data: normalizeWorkListResult(response.data, query),
  }))
}

export function submitWork(payload: SubmitWorkPayload) {
  return request<WorkItem>('/api/v1/works/submit', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}

export function updateWork(workId: string, payload: UpdateWorkPayload) {
  return request<WorkItem>(`/api/v1/works/${workId}`, {
    method: 'PATCH',
    body: JSON.stringify(payload),
  })
}
