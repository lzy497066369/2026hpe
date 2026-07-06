export type RunnerLane = 0 | 1 | 2

export type RunnerCollectibleKind =
  | 'starlight'
  | 'neonShield'
  | 'speedShoes'
  | 'reviveBadge'
  | 'magnetBracelet'

interface RunnerDifficultyStage {
  maxDistance: number
  obstacleInterval: number
  collectibleInterval: number
  doubleObstacleChance: number
  followUpObstacleChance: number
  followUpSpacingPx: number
  followUpSpacingZ: number
  collectibleWeights: Record<RunnerCollectibleKind, number>
}

interface PickCollectibleOptions {
  distanceMeters: number
  reviveCharges: number
  elapsedSeconds: number
  lastReviveSpawnedAt: number
  reviveCooldownSeconds: number
}

export const BASE_RUNNER_SPEED = 330
export const RUNNER_REVIVE_MAX_CHARGES = 1
export const RUNNER_REVIVE_MIN_DISTANCE = 500
export const RUNNER_REVIVE_INVINCIBLE_SECONDS = 1
export const RUNNER_SPRINT_DURATION_SECONDS = 2.8
export const RUNNER_SHIELD_DURATION_SECONDS = 3
export const RUNNER_MAGNET_DURATION_SECONDS = 5

const difficultyStages: RunnerDifficultyStage[] = [
  {
    maxDistance: 120,
    obstacleInterval: 1.08,
    collectibleInterval: 0.98,
    doubleObstacleChance: 0,
    followUpObstacleChance: 0,
    followUpSpacingPx: 0,
    followUpSpacingZ: 0,
    collectibleWeights: {
      starlight: 70,
      neonShield: 14,
      speedShoes: 6,
      magnetBracelet: 10,
      reviveBadge: 0,
    },
  },
  {
    maxDistance: 300,
    obstacleInterval: 0.94,
    collectibleInterval: 1.06,
    doubleObstacleChance: 0,
    followUpObstacleChance: 0.04,
    followUpSpacingPx: 320,
    followUpSpacingZ: 15,
    collectibleWeights: {
      starlight: 67,
      neonShield: 13,
      speedShoes: 8,
      magnetBracelet: 12,
      reviveBadge: 0,
    },
  },
  {
    maxDistance: 650,
    obstacleInterval: 0.82,
    collectibleInterval: 1.14,
    doubleObstacleChance: 0.12,
    followUpObstacleChance: 0.08,
    followUpSpacingPx: 360,
    followUpSpacingZ: 18,
    collectibleWeights: {
      starlight: 65,
      neonShield: 12,
      speedShoes: 9,
      magnetBracelet: 11,
      reviveBadge: 3,
    },
  },
  {
    maxDistance: 1000,
    obstacleInterval: 0.72,
    collectibleInterval: 1.22,
    doubleObstacleChance: 0.18,
    followUpObstacleChance: 0.14,
    followUpSpacingPx: 400,
    followUpSpacingZ: 21,
    collectibleWeights: {
      starlight: 68,
      neonShield: 10,
      speedShoes: 8,
      magnetBracelet: 12,
      reviveBadge: 2,
    },
  },
  {
    maxDistance: Number.POSITIVE_INFINITY,
    obstacleInterval: 0.66,
    collectibleInterval: 1.34,
    doubleObstacleChance: 0.24,
    followUpObstacleChance: 0.2,
    followUpSpacingPx: 440,
    followUpSpacingZ: 24,
    collectibleWeights: {
      starlight: 70,
      neonShield: 10,
      speedShoes: 8,
      magnetBracelet: 10,
      reviveBadge: 2,
    },
  },
]

export function getRunnerDifficulty(distanceMeters: number) {
  return difficultyStages.find((stage) => distanceMeters < stage.maxDistance) ?? difficultyStages[difficultyStages.length - 1]
}

export function getRunnerTrackSpeed(distancePx: number, isSprinting: boolean) {
  const distanceBonus = Math.min(distancePx / 28, 220)
  const sprintBonus = isSprinting ? 150 : 0
  return BASE_RUNNER_SPEED + distanceBonus + sprintBonus
}

export function shouldSpawnDoubleObstacle(distanceMeters: number) {
  return Math.random() < getRunnerDifficulty(distanceMeters).doubleObstacleChance
}

export function shouldSpawnFollowUpObstacle(distanceMeters: number) {
  return Math.random() < getRunnerDifficulty(distanceMeters).followUpObstacleChance
}

export function getNextReviveCooldownSeconds() {
  return 25 + Math.random() * 10
}

export function pickRunnerCollectibleKind(options: PickCollectibleOptions): RunnerCollectibleKind {
  const weights = { ...getRunnerDifficulty(options.distanceMeters).collectibleWeights }

  if (!canSpawnRevive(options)) {
    weights.reviveBadge = 0
  }

  const entries = (Object.entries(weights) as Array<[RunnerCollectibleKind, number]>).filter(([, weight]) => weight > 0)
  const totalWeight = entries.reduce((total, [, weight]) => total + weight, 0)
  let cursor = Math.random() * totalWeight

  for (const [kind, weight] of entries) {
    cursor -= weight
    if (cursor <= 0) {
      return kind
    }
  }

  return 'starlight'
}

function canSpawnRevive(options: PickCollectibleOptions) {
  return (
    options.distanceMeters >= RUNNER_REVIVE_MIN_DISTANCE &&
    options.reviveCharges < RUNNER_REVIVE_MAX_CHARGES &&
    options.elapsedSeconds - options.lastReviveSpawnedAt >= options.reviveCooldownSeconds
  )
}
