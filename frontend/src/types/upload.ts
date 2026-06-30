export type UploadUsageType = 'registration_material' | 'work_cover' | 'work_content'
export type UploadStatus = 'idle' | 'selected' | 'uploading' | 'uploaded' | 'error'

export interface UploadedFileRecord {
  id: string
  name: string
  url: string
  mimeType: string
  size: number
  usageType: UploadUsageType
  isCommitted: boolean
}

export interface UploadPolicy {
  uploadUrl: string
  fileId: string
  usageType?: UploadUsageType
  objectKey?: string
}
