import { strict as assert } from 'node:assert'
import test from 'node:test'

import {
  hasRemainingChance,
  isBeforeLotteryAnnouncementOpen,
  isBeforeLotteryOpen,
  resolveEligibleMessage,
  resolveIneligibleMessage,
  resolveInitialLotteryDialog,
  shouldShowLotteryCardActive,
  toLotterySourceType,
} from './lotteryHomeState.ts'

test('toLotterySourceType maps page kinds to backend source types', () => {
  assert.equal(toLotterySourceType('fragrance'), 'fragrance_vote')
  assert.equal(toLotterySourceType('dream'), 'dream_park')
})

test('hasRemainingChance returns true only when qualified and chances remain', () => {
  assert.equal(hasRemainingChance({ qualified: true, chanceCount: 2, usedCount: 1 }), true)
  assert.equal(hasRemainingChance({ qualified: true, chanceCount: 1, usedCount: 1 }), false)
  assert.equal(hasRemainingChance({ qualified: false, chanceCount: 3, usedCount: 0 }), false)
  assert.equal(hasRemainingChance(null), false)
})

test('shouldShowLotteryCardActive keeps qualified lottery cards colorful after chances are used up', () => {
  assert.equal(shouldShowLotteryCardActive({ qualified: true, chanceCount: 1, usedCount: 1, reason: 'chance_used_up' }), true)
  assert.equal(shouldShowLotteryCardActive({ qualified: false, chanceCount: 0, usedCount: 0, reason: 'qualification_not_qualified' }), false)
  assert.equal(shouldShowLotteryCardActive(null), false)
})

test('isBeforeLotteryOpen is true before July 10 09:00 and false at opening time', () => {
  assert.equal(isBeforeLotteryOpen(new Date('2026-07-10T08:59:59+08:00')), true)
  assert.equal(isBeforeLotteryOpen(new Date('2026-07-10T09:00:00+08:00')), false)
  assert.equal(isBeforeLotteryOpen(new Date('2026-07-10T09:00:01+08:00')), false)
})

test('isBeforeLotteryAnnouncementOpen is true before July 10 17:00 and false at opening time', () => {
  assert.equal(isBeforeLotteryAnnouncementOpen(new Date('2026-07-10T16:59:59+08:00')), true)
  assert.equal(isBeforeLotteryAnnouncementOpen(new Date('2026-07-10T17:00:00+08:00')), false)
  assert.equal(isBeforeLotteryAnnouncementOpen(new Date('2026-07-10T17:00:01+08:00')), false)
})

test('resolveInitialLotteryDialog prefers fragrance when both pools are drawable', () => {
  assert.deepEqual(
    resolveInitialLotteryDialog({
      fragrance: { qualified: true, chanceCount: 2, usedCount: 0 },
      dream: { qualified: true, chanceCount: 1, usedCount: 0 },
    }),
    {
      dialog: 'eligible',
      kind: 'fragrance',
    },
  )
})

test('resolveInitialLotteryDialog falls back to dream when only dream pool is drawable', () => {
  assert.deepEqual(
    resolveInitialLotteryDialog({
      fragrance: { qualified: false, chanceCount: 0, usedCount: 0 },
      dream: { qualified: true, chanceCount: 1, usedCount: 0 },
    }),
    {
      dialog: 'eligible',
      kind: 'dream',
    },
  )
})

test('resolveInitialLotteryDialog shows ineligible dialog when no pool is drawable', () => {
  assert.deepEqual(
    resolveInitialLotteryDialog({
      fragrance: { qualified: false, chanceCount: 0, usedCount: 0 },
      dream: { qualified: false, chanceCount: 0, usedCount: 0 },
    }),
    {
      dialog: 'ineligible',
      kind: 'fragrance',
    },
  )
})

test('resolveInitialLotteryDialog stays silent when all lottery chances are used up', () => {
  assert.deepEqual(
    resolveInitialLotteryDialog({
      fragrance: { qualified: true, chanceCount: 1, usedCount: 1, reason: 'chance_used_up' },
      dream: { qualified: true, chanceCount: 1, usedCount: 1, reason: 'chance_used_up' },
    }),
    {
      dialog: '',
      kind: 'fragrance',
    },
  )
})

test('resolveIneligibleMessage maps qualification_not_published to unpublished copy', () => {
  assert.equal(
    resolveIneligibleMessage({
      qualified: false,
      chanceCount: 0,
      usedCount: 0,
      reason: 'qualification_not_published',
    }),
    '抽奖暂未开放，\n请您7月10日9:00再来',
  )
})

test('resolveIneligibleMessage maps missing qualification before opening time to unavailable copy', () => {
  assert.equal(
    resolveIneligibleMessage(null, new Date('2026-07-10T08:59:59+08:00')),
    '抽奖暂未开放，\n请您7月10日9:00再来',
  )
})

test('resolveIneligibleMessage maps published pool without user qualification to no qualification copy', () => {
  assert.equal(
    resolveIneligibleMessage({
      qualified: false,
      chanceCount: 0,
      usedCount: 0,
      reason: 'qualification_not_qualified',
    }, new Date('2026-07-10T09:00:00+08:00')),
    '您暂时没有抽奖资格',
  )
})

test('resolveIneligibleMessage maps exhausted chances to used-up copy', () => {
  assert.equal(
    resolveIneligibleMessage({
      qualified: true,
      chanceCount: 1,
      usedCount: 1,
      reason: 'chance_used_up',
    }, new Date('2026-07-10T09:00:00+08:00')),
    '抽奖次数已用完',
  )
})

test('resolveEligibleMessage includes the specific drawable lottery kind', () => {
  assert.equal(resolveEligibleMessage('fragrance'), '您已获得手有余香奖抽奖资格\n是否开始抽奖？')
  assert.equal(resolveEligibleMessage('dream'), '您已获得逐梦乐园奖抽奖资格\n是否开始抽奖？')
})
