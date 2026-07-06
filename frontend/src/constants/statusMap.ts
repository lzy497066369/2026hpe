import type { LotteryResultStatus } from '@/types/lottery'
import type { RegistrationAuditStatus } from '@/types/registration'
import type { WorkAuditStatus, WorkPublishStatus } from '@/types/work'

export const registrationAuditStatusText: Record<RegistrationAuditStatus, string> = {
  draft: '未提交',
  submitted: '已提交',
  under_review: '审核中',
  approved: '审核通过',
  rejected: '审核驳回',
}

export const workAuditStatusText: Record<WorkAuditStatus, string> = {
  draft: '草稿',
  submitted: '正在审核',
  under_review: '正在审核',
  approved: '审核通过',
  rejected: '审核驳回',
  published: '已展示',
}

export const workPublishStatusText: Record<WorkPublishStatus, string> = {
  hidden: '未展示',
  published: '已展示',
}

export const lotteryResultStatusText: Record<LotteryResultStatus, string> = {
  pending: '待抽奖',
  won: '已中奖',
  lost: '未中奖',
}
