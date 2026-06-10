import type { UploadedFileRecord, UploadUsageType } from '@/types/upload'

import { request } from '../http/client'

export function createUploadPolicy(usageType: UploadUsageType) {
  return request<{ uploadUrl: string; fileId: string }>('/api/v1/uploads/policy', {
    method: 'POST',
    body: JSON.stringify({ usageType }),
  })
}

export function completeUpload(fileId: string) {
  return request<UploadedFileRecord>('/api/v1/uploads/complete', {
    method: 'POST',
    body: JSON.stringify({ fileId }),
  })
}
