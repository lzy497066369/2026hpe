import type { LotteryQualification } from '@/types/lottery'

export type LotteryKind = 'fragrance' | 'dream'
export type LotteryDialog = 'eligible' | 'ineligible' | 'win' | 'lose' | ''
export type LotterySourceType = 'fragrance_vote' | 'dream_park'

const LOTTERY_OPEN_TIME = new Date('2026-07-10T09:00:00+08:00').getTime()
const LOTTERY_ANNOUNCEMENT_OPEN_TIME = new Date('2026-07-10T17:00:00+08:00').getTime()
export const LOTTERY_NOT_OPEN_MESSAGE = '抽奖暂未开放，\n请您7月10日9:00再来'
export const LOTTERY_ANNOUNCEMENT_NOT_OPEN_MESSAGE = '请7月10日17:00后再来查看'

export interface LotteryQualificationMap {
  fragrance: LotteryQualification | null
  dream: LotteryQualification | null
}

export function isBeforeLotteryOpen(now: Date = new Date()): boolean {
  return now.getTime() < LOTTERY_OPEN_TIME
}

export function isBeforeLotteryAnnouncementOpen(now: Date = new Date()): boolean {
  return now.getTime() < LOTTERY_ANNOUNCEMENT_OPEN_TIME
}

export function toLotterySourceType(kind: LotteryKind): LotterySourceType {
  return kind === 'dream' ? 'dream_park' : 'fragrance_vote'
}

export function hasRemainingChance(qualification: LotteryQualification | null): boolean {
  if (!qualification?.qualified) {
    return false
  }

  return Math.max(qualification.chanceCount - qualification.usedCount, 0) > 0
}

export function shouldShowLotteryCardActive(qualification: LotteryQualification | null): boolean {
  return qualification?.qualified === true
}

function isChanceUsedUp(qualification: LotteryQualification | null): boolean {
  if (!qualification) {
    return false
  }

  return qualification.reason === 'chance_used_up' || (
    qualification.qualified &&
    Math.max(qualification.chanceCount - qualification.usedCount, 0) <= 0
  )
}

export function resolveInitialLotteryDialog(qualifications: LotteryQualificationMap): {
  dialog: LotteryDialog
  kind: LotteryKind
} {
  if (hasRemainingChance(qualifications.fragrance)) {
    return {
      dialog: 'eligible',
      kind: 'fragrance',
    }
  }

  if (hasRemainingChance(qualifications.dream)) {
    return {
      dialog: 'eligible',
      kind: 'dream',
    }
  }

  if (isChanceUsedUp(qualifications.fragrance) && isChanceUsedUp(qualifications.dream)) {
    return {
      dialog: '',
      kind: 'fragrance',
    }
  }

  return {
    dialog: 'ineligible',
    kind: 'fragrance',
  }
}

export function resolveIneligibleMessage(qualification: LotteryQualification | null, now: Date = new Date()): string {
  if (isBeforeLotteryOpen(now)) {
    return LOTTERY_NOT_OPEN_MESSAGE
  }

  if (!qualification) {
    return '您暂时没有抽奖资格'
  }

  if (qualification.reason === 'qualification_not_published') {
    return LOTTERY_NOT_OPEN_MESSAGE
  }

  if (qualification.reason === 'chance_used_up') {
    return '抽奖次数已用完'
  }

  return '您暂时没有抽奖资格'
}

export function resolveEligibleMessage(kind: LotteryKind): string {
  return kind === 'dream'
    ? '您已获得逐梦乐园奖抽奖资格\n是否开始抽奖？'
    : '您已获得手有余香奖抽奖资格\n是否开始抽奖？'
}
