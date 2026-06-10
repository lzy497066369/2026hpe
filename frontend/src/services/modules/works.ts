import type { WorkItem } from '@/types/work'

import { request } from '../http/client'

export function getWorks() {
  return request<WorkItem[]>('/api/v1/works')
}

export function getWorkDetail(workId: string) {
  return request<WorkItem>(`/api/v1/works/${workId}`)
}
