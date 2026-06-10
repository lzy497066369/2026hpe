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
  coverUrl?: string
  contentUrl?: string
  toolName?: string
  promptText?: string
  auditStatus: WorkAuditStatus
  publishStatus: WorkPublishStatus
  voteCount: number
}
