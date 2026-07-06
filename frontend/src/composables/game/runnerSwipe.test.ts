import { strict as assert } from 'node:assert'
import test from 'node:test'

import {
  resolveContinuousHorizontalSwipeStep,
  resolveHorizontalSwipeStep,
  type SwipePoint,
} from './runnerSwipe.ts'

const options = {
  minDistance: 18,
  axisLockRatio: 0.9,
}

const continuousOptions = {
  initialMinDistance: 32,
  repeatMinDistance: 44,
  axisLockRatio: 1.25,
  repeatCooldownMs: 120,
}

test('resolveHorizontalSwipeStep returns direction after crossing horizontal threshold', () => {
  assert.equal(resolveHorizontalSwipeStep({ x: 100, y: 100 }, { x: 122, y: 104 }, options), 'right')
  assert.equal(resolveHorizontalSwipeStep({ x: 122, y: 104 }, { x: 98, y: 106 }, options), 'left')
})

test('resolveHorizontalSwipeStep ignores short or mostly vertical movement', () => {
  assert.equal(resolveHorizontalSwipeStep({ x: 100, y: 100 }, { x: 112, y: 101 }, options), null)
  assert.equal(resolveHorizontalSwipeStep({ x: 100, y: 100 }, { x: 122, y: 136 }, options), null)
})

test('continuous drag can create multiple lane switches by resetting origin to current point', () => {
  let origin: SwipePoint = { x: 100, y: 100 }
  const moves: SwipePoint[] = [
    { x: 121, y: 102 },
    { x: 142, y: 103 },
  ]
  let switches = 0

  for (const point of moves) {
    const direction = resolveHorizontalSwipeStep(origin, point, options)
    if (direction) {
      switches += 1
      origin = point
    }
  }

  assert.equal(switches, 2)
})

test('continuous swipe requires a larger initial drag before the first lane switch', () => {
  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 100, y: 100 },
      { x: 126, y: 103 },
      1000,
      { ...continuousOptions, lastTriggerAt: null },
    ),
    null,
  )

  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 100, y: 100 },
      { x: 133, y: 103 },
      1000,
      { ...continuousOptions, lastTriggerAt: null },
    ),
    'right',
  )
})

test('continuous swipe does not retrigger during cooldown even if distance is large', () => {
  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 133, y: 103 },
      { x: 188, y: 106 },
      1080,
      { ...continuousOptions, lastTriggerAt: 1000 },
    ),
    null,
  )
})

test('continuous swipe needs a longer second drag after cooldown before switching again', () => {
  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 133, y: 103 },
      { x: 171, y: 106 },
      1140,
      { ...continuousOptions, lastTriggerAt: 1000 },
    ),
    null,
  )

  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 133, y: 103 },
      { x: 179, y: 106 },
      1140,
      { ...continuousOptions, lastTriggerAt: 1000 },
    ),
    'right',
  )
})

test('continuous swipe still ignores diagonal movement when horizontal intent is weak', () => {
  assert.equal(
    resolveContinuousHorizontalSwipeStep(
      { x: 100, y: 100 },
      { x: 146, y: 142 },
      1000,
      { ...continuousOptions, lastTriggerAt: null },
    ),
    null,
  )
})
