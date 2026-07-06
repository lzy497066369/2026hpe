import type { RunnerLane } from './runnerDifficulty'

export function resolveSafeObstacleLanes(
  availableLanes: RunnerLane[],
  blockedLanes: readonly RunnerLane[],
  desiredCount: 1 | 2,
) {
  const blocked = new Set<RunnerLane>(blockedLanes)
  const remainingOpenLanes = ([0, 1, 2] as const).filter((lane) => !blocked.has(lane))
  const safeCount = Math.min(desiredCount, Math.max(remainingOpenLanes.length - 1, 0))

  if (safeCount === 0) {
    return []
  }

  const preferred = availableLanes.filter((lane) => remainingOpenLanes.includes(lane))

  if (preferred.length >= safeCount) {
    return preferred.slice(0, safeCount)
  }

  if (preferred.length > 0) {
    return preferred
  }

  return remainingOpenLanes.slice(0, safeCount)
}

export function resolveReachableSafeLane(
  availableLanes: RunnerLane[],
  desiredCount: 1 | 2,
  playerLane: RunnerLane,
) {
  const uniqueAvailableLanes = Array.from(new Set(availableLanes))
  const reachableLanes = uniqueAvailableLanes.filter((lane) => Math.abs(lane - playerLane) <= 1)

  if (uniqueAvailableLanes.length === 0) {
    return null
  }

  const safeLane = reachableLanes[0] ?? uniqueAvailableLanes[0]
  const obstacleLanes = uniqueAvailableLanes.filter((lane) => lane !== safeLane).slice(0, desiredCount)

  return {
    obstacleLanes,
    safeLane,
  }
}
