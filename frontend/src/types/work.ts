export type WorkType = 'traditional' | 'ai'
export type WorkGroup = 'children' | 'employee'
export type WorkAuditStatus = 'draft' | 'submitted' | 'under_review' | 'approved' | 'rejected' | 'published'
export type WorkPublishStatus = 'hidden' | 'published'

export interface WorkItem {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  employeeNo?: string
  authorName?: string
  coverUrl?: string
  coverMimeType?: string
  contentUrl?: string
  contentMimeType?: string
  contentFileId?: string
  toolName?: string
  promptText?: string
  auditStatus: WorkAuditStatus
  publishStatus: WorkPublishStatus
  voteCount: number
  serial?: number
}

export interface WorkListQuery {
  page?: number
  pageSize?: number
  group?: WorkGroup
  type?: WorkType
  keyword?: string
  sort?: 'vote_desc' | 'created_desc'
}

export interface Pagination {
  page: number
  pageSize: number
  total: number
  hasMore: boolean
}

export interface PaginatedResult<T> {
  items: T[]
  pagination: Pagination
}

export type WorkListResult = PaginatedResult<WorkItem>

export interface SubmitWorkPayload {
  type: WorkType
  group: WorkGroup
  title: string
  description?: string
  coverFileId?: string
  contentFileId: string
  toolName?: string
  promptText?: string
}

export interface UpdateWorkPayload {
  title?: string
  description?: string
  toolName?: string
  promptText?: string
}
