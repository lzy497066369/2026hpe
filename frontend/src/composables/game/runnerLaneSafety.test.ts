import assert from 'node:assert/strict'
import test from 'node:test'

import {
  resolveReachableSafeLane,
  resolveSafeObstacleLanes,
} from './runnerLaneSafety.ts'

test('resolveSafeObstacleLanes keeps at least one lane open when a follow-up wave spawns', () => {
  const firstWave = [0, 1] as const
  const followUp = resolveSafeObstacleLanes([0, 1, 2], firstWave, 2)

  assert.equal(followUp.length, 0)
})

test('resolveSafeObstacleLanes prefers currently open lanes for follow-up waves', () => {
  const firstWave = [1] as const
  const followUp = resolveSafeObstacleLanes([0, 2], firstWave, 1)

  assert.equal(followUp.length, 1)
  assert.equal(followUp[0] !== 1, true)
})

test('resolveSafeObstacleLanes blocks follow-up spawning when only one lane remains open', () => {
  const firstWave = [0, 2] as const
  const followUp = resolveSafeObstacleLanes([0, 1, 2], firstWave, 2)

  assert.equal(followUp.length, 0)
})

test('resolveReachableSafeLane keeps a safe lane reachable from the current player lane', () => {
  const result = resolveReachableSafeLane([0, 1, 2], 2, 0)

  assert.notEqual(result, null)
  assert.equal(Math.abs((result?.safeLane ?? 0) - 0) <= 1, true)
  assert.equal(result?.obstacleLanes.length, 2)
  assert.equal(result?.obstacleLanes.includes(result?.safeLane ?? 0), false)
})

test('resolveReachableSafeLane prefers a one-swipe reachable lane when the current lane is unavailable', () => {
  const result = resolveReachableSafeLane([1, 2], 1, 0)

  assert.notEqual(result, null)
  assert.equal(result?.safeLane, 1)
  assert.equal(result?.obstacleLanes.includes(1), false)
  assert.equal(result?.obstacleLanes.length, 1)
})
