export interface SwipePoint {
  x: number
  y: number
}

export interface HorizontalSwipeOptions {
  minDistance: number
  axisLockRatio: number
}

export interface ContinuousHorizontalSwipeOptions {
  initialMinDistance: number
  repeatMinDistance: number
  axisLockRatio: number
  repeatCooldownMs: number
  lastTriggerAt: number | null
}

export type HorizontalSwipeDirection = 'left' | 'right'

export function resolveHorizontalSwipeStep(
  start: SwipePoint,
  current: SwipePoint,
  options: HorizontalSwipeOptions,
): HorizontalSwipeDirection | null {
  const dx = current.x - start.x
  const dy = current.y - start.y

  if (Math.abs(dx) < options.minDistance || Math.abs(dx) < Math.abs(dy) * options.axisLockRatio) {
    return null
  }

  return dx > 0 ? 'right' : 'left'
}

export function resolveContinuousHorizontalSwipeStep(
  start: SwipePoint,
  current: SwipePoint,
  now: number,
  options: ContinuousHorizontalSwipeOptions,
): HorizontalSwipeDirection | null {
  if (options.lastTriggerAt !== null && now - options.lastTriggerAt < options.repeatCooldownMs) {
    return null
  }

  return resolveHorizontalSwipeStep(start, current, {
    minDistance: options.lastTriggerAt === null ? options.initialMinDistance : options.repeatMinDistance,
    axisLockRatio: options.axisLockRatio,
  })
}
