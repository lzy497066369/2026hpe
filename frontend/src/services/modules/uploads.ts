import type { UploadedFileRecord, UploadPolicy, UploadUsageType } from '@/types/upload'

import { request } from '../http/client'

export function createUploadPolicy(usageType: UploadUsageType) {
  return request<UploadPolicy>('/api/v1/uploads/policy', {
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

export function uploadLocalFile(usageType: UploadUsageType, file: File) {
  const formData = new FormData()
  formData.append('usageType', usageType)
  formData.append('file', file)

  return request<UploadedFileRecord>('/api/v1/uploads/local', {
    method: 'POST',
    body: formData,
  })
}
