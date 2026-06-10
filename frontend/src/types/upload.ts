export type UploadUsageType = 'registration_material' | 'work_cover' | 'work_content'

export interface UploadedFileRecord {
  id: string
  url: string
  mimeType: string
  size: number
  usageType: UploadUsageType
  isCommitted: boolean
}
