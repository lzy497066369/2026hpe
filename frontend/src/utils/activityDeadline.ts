export const ACTIVITY_ENDED_MESSAGE = '活动已结束'

const ACTIVITY_DEADLINE_TIME = new Date('2026-07-09T17:00:00+08:00').getTime()

export function isActivityEnded(now = new Date()) {
  return now.getTime() >= ACTIVITY_DEADLINE_TIME
}
