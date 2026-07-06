import { computed, onBeforeUnmount, onMounted, ref, shallowRef, type Ref, watch } from 'vue'
import {
  BASE_RUNNER_SPEED,
  RUNNER_MAGNET_DURATION_SECONDS,
  RUNNER_REVIVE_INVINCIBLE_SECONDS,
  RUNNER_REVIVE_MAX_CHARGES,
  RUNNER_SHIELD_DURATION_SECONDS,
  RUNNER_SPRINT_DURATION_SECONDS,
  getNextReviveCooldownSeconds,
  getRunnerDifficulty,
  getRunnerTrackSpeed,
  pickRunnerCollectibleKind,
  shouldSpawnDoubleObstacle,
  type RunnerCollectibleKind,
  type RunnerLane,
} from './runnerDifficulty'
import {
  getPixelEntityHitbox,
  getPixelRunnerHitbox,
  intersects,
} from './runnerCollision'
import { resolveReachableSafeLane } from './runnerLaneSafety'

export type PixelRunnerCollectibleKind = RunnerCollectibleKind

export type PixelRunnerObstacleKind = 'oilBarrel' | 'bike' | 'bollard' | 'metalBox'

interface PixelRunnerImpactPayload {
  impactX?: number
  impactY?: number
}

export type PixelRunnerEvent =
  | { type: 'collect'; id: number; kind: PixelRunnerCollectibleKind; bonus: number }
  | ({ type: 'hit'; id: number; obstacle: PixelRunnerObstacleKind; hits: number } & PixelRunnerImpactPayload)
  | ({ type: 'block'; id: number; obstacle: PixelRunnerObstacleKind; bonus: number } & PixelRunnerImpactPayload)
  | ({ type: 'revive'; id: number; obstacle: PixelRunnerObstacleKind; chargesLeft: number } & PixelRunnerImpactPayload)
  | ({ type: 'finish'; id: number; reason: 'manual' | 'crash'; obstacle?: PixelRunnerObstacleKind } & PixelRunnerImpactPayload)

interface PixelRunnerGameOptions {
  stageRef: Ref<HTMLElement | null>
}

interface RunnerEntity {
  id: number
  lane: RunnerLane
  y: number
  xShift: number
  kind: 'collectible' | 'obstacle'
  collectibleKind?: PixelRunnerCollectibleKind
  obstacleKind?: PixelRunnerObstacleKind
  width: number
  height: number
  floatPhase: number
}

interface StageSize {
  width: number
  height: number
}

const LANE_COUNT = 3
const MAX_HITS = 3
const ROAD_LEFT_RATIO = 0.255
const ROAD_RIGHT_RATIO = 0.745
const PLAYER_WIDTH_RATIO = 0.14
const PLAYER_HEIGHT_RATIO = 0.13
const PLAYER_BOTTOM_OFFSET_RATIO = 0.12
const PLAYER_BOTTOM_OFFSET_MIN = 96
const BACKGROUND_IMAGE_WIDTH = 1088
const BACKGROUND_IMAGE_HEIGHT = 5753

const obstacleKinds: PixelRunnerObstacleKind[] = ['oilBarrel', 'bike', 'bollard', 'metalBox']

export function usePixelRunnerGame(options: PixelRunnerGameOptions) {
  const playerLane = shallowRef<RunnerLane>(1)
  const distancePx = shallowRef(0)
  const bonusScore = shallowRef(0)
  const hitCount = shallowRef(0)
  const elapsedMs = shallowRef(0)
  const speedPxPerSecond = shallowRef(BASE_RUNNER_SPEED)
  const shieldRemaining = shallowRef(0)
  const sprintRemaining = shallowRef(0)
  const magnetRemaining = shallowRef(0)
  const reviveInvincibleRemaining = shallowRef(0)
  const reviveCharges = shallowRef(0)
  const isGameOver = shallowRef(false)
  const isRunning = shallowRef(true)
  const backgroundOffset = shallowRef(0)
  const lastEvent = shallowRef<PixelRunnerEvent | null>(null)
  const entities = ref<RunnerEntity[]>([])
  const stageSize = shallowRef<StageSize>({ width: 0, height: 0 })

  let rafId = 0
  let lastFrameAt = 0
  let obstacleAccumulator = 0
  let collectibleAccumulator = 0
  let entityIdSeed = 1
  let lastReviveSpawnedAt = -Number.POSITIVE_INFINITY
  let reviveCooldownSeconds = getNextReviveCooldownSeconds()
  let resizeObserver: ResizeObserver | null = null

  const score = computed(() => Math.floor(distancePx.value / 3) + bonusScore.value)
  const distance = computed(() => Math.floor(distancePx.value / 30))
  const collisionsLeft = computed(() => Math.max(MAX_HITS - hitCount.value, 0))
  const elapsedSeconds = computed(() => Math.floor(elapsedMs.value / 1000))
  const playerStyle = computed(() => {
    const width = Math.max(stageSize.value.width * PLAYER_WIDTH_RATIO, 58)
    const height = Math.max(stageSize.value.height * PLAYER_HEIGHT_RATIO, 84)
    const bottom = Math.max(stageSize.value.height * PLAYER_BOTTOM_OFFSET_RATIO, PLAYER_BOTTOM_OFFSET_MIN)
    const left = getLaneCenter(playerLane.value)

    return {
      left: `${left}px`,
      bottom: `${bottom}px`,
      width: `${width}px`,
      height: `${height}px`,
    }
  })
  const playerState = computed(() => ({
    isShielded: shieldRemaining.value > 0,
    isSprinting: sprintRemaining.value > 0,
    hasMagnet: magnetRemaining.value > 0,
    reviveCharges: reviveCharges.value,
  }))

  const entitiesSnapshot = computed(() =>
    entities.value.map((entity) => {
      return {
        ...entity,
        top: entity.y,
        left: getLaneCenter(entity.lane) + entity.xShift,
        width: entity.width,
        height: entity.height,
      }
    }),
  )

  watch(
    () => options.stageRef.value,
    (element, _, onCleanup) => {
      if (!element) {
        return
      }

      const measure = () => {
        const rect = element.getBoundingClientRect()
        stageSize.value = {
          width: Math.round(rect.width),
          height: Math.round(rect.height),
        }
      }

      measure()

      if (typeof ResizeObserver !== 'undefined') {
        resizeObserver?.disconnect()
        resizeObserver = new ResizeObserver(measure)
        resizeObserver.observe(element)
        onCleanup(() => {
          resizeObserver?.disconnect()
          resizeObserver = null
        })
      } else {
        const onResize = () => measure()
        window.addEventListener('resize', onResize)
        onCleanup(() => {
          window.removeEventListener('resize', onResize)
        })
      }
    },
    { immediate: true },
  )

  onMounted(() => {
    isRunning.value = true
    rafId = window.requestAnimationFrame(step)
  })

  onBeforeUnmount(() => {
    isRunning.value = false
    if (rafId) {
      window.cancelAnimationFrame(rafId)
    }
    resizeObserver?.disconnect()
  })

  function moveLeft() {
    if (isGameOver.value) {
      return
    }
    playerLane.value = Math.max(0, playerLane.value - 1) as RunnerLane
  }

  function moveRight() {
    if (isGameOver.value) {
      return
    }
    playerLane.value = Math.min(LANE_COUNT - 1, playerLane.value + 1) as RunnerLane
  }

  function moveToLane(lane: number) {
    if (isGameOver.value) {
      return
    }
    playerLane.value = clampLane(lane)
  }

  function requestManualFinish() {
    finishGame('manual')
  }

  function step(now: number) {
    if (!isRunning.value) {
      return
    }

    if (!lastFrameAt) {
      lastFrameAt = now
      rafId = window.requestAnimationFrame(step)
      return
    }

    const dt = Math.min((now - lastFrameAt) / 1000, 0.032)
    lastFrameAt = now

    if (stageSize.value.width === 0 || stageSize.value.height === 0) {
      rafId = window.requestAnimationFrame(step)
      return
    }

    if (!isGameOver.value) {
      tick(dt)
      rafId = window.requestAnimationFrame(step)
      return
    }
  }

  function tick(dt: number) {
    elapsedMs.value += dt * 1000

    shieldRemaining.value = Math.max(0, shieldRemaining.value - dt)
    sprintRemaining.value = Math.max(0, sprintRemaining.value - dt)
    magnetRemaining.value = Math.max(0, magnetRemaining.value - dt)
    reviveInvincibleRemaining.value = Math.max(0, reviveInvincibleRemaining.value - dt)

    const trackSpeed = getTrackSpeed()
    speedPxPerSecond.value = trackSpeed

    distancePx.value += trackSpeed * dt
    const scaledBackgroundHeight = Math.max(
      (stageSize.value.width * BACKGROUND_IMAGE_HEIGHT) / BACKGROUND_IMAGE_WIDTH,
      stageSize.value.height,
      1,
    )
    backgroundOffset.value = (backgroundOffset.value + trackSpeed * dt * 0.36) % scaledBackgroundHeight

    obstacleAccumulator += dt
    collectibleAccumulator += dt

    const difficulty = getRunnerDifficulty(distance.value)
    const obstacleInterval = difficulty.obstacleInterval
    const collectibleInterval = difficulty.collectibleInterval

    if (obstacleAccumulator >= obstacleInterval) {
      obstacleAccumulator = 0
      spawnObstacleWave()
    }

    if (collectibleAccumulator >= collectibleInterval) {
      collectibleAccumulator = 0
      spawnCollectible()
    }

    updateEntities(dt, trackSpeed)
  }

  function updateEntities(dt: number, trackSpeed: number) {
    const { width, height } = stageSize.value
    const playerRect = getPlayerRect()
    const playerCenterX = getLaneCenter(playerLane.value)
    const magnetRadius = Math.min(width * 0.3, 180)

    const nextEntities: RunnerEntity[] = []

    for (const entity of entities.value) {
      const movingFactor = entity.kind === 'collectible' ? 1 : 1.04
      entity.y += trackSpeed * dt * movingFactor

      if (entity.kind === 'collectible' && magnetRemaining.value > 0 && entity.collectibleKind === 'starlight') {
        const entityCenterX = getLaneCenter(entity.lane) + entity.xShift
        const dx = playerCenterX - entityCenterX
        const dy = playerRect.top - entity.y
        const distance = Math.sqrt(dx * dx + dy * dy)

        if (distance < magnetRadius) {
          entity.xShift += dx * Math.min(dt * 12, 0.38)
        }
      }

      if (entity.y > height + 180) {
        continue
      }

      const entityRect = getEntityRect(entity)
      if (!intersects(getPixelRunnerHitbox(playerRect), getPixelEntityHitbox(entityRect))) {
        nextEntities.push(entity)
        continue
      }

      const impactPoint = getCollisionImpactPoint(playerRect, entityRect)

      if (entity.kind === 'collectible') {
        applyCollectible(entity.collectibleKind ?? 'starlight')
        emitEvent({
          type: 'collect',
          id: entity.id,
          kind: entity.collectibleKind ?? 'starlight',
          bonus: getCollectibleBonus(entity.collectibleKind ?? 'starlight'),
        })
        continue
      }

      if (reviveInvincibleRemaining.value > 0) {
        continue
      }

      if (shieldRemaining.value > 0) {
        bonusScore.value += 40
        emitEvent({
          type: 'block',
          id: entity.id,
          obstacle: entity.obstacleKind ?? 'oilBarrel',
          bonus: 40,
          ...impactPoint,
        })
        continue
      }

      if (reviveCharges.value > 0) {
        reviveCharges.value -= 1
        reviveInvincibleRemaining.value = RUNNER_REVIVE_INVINCIBLE_SECONDS
        emitEvent({
          type: 'revive',
          id: entity.id,
          obstacle: entity.obstacleKind ?? 'oilBarrel',
          chargesLeft: reviveCharges.value,
          ...impactPoint,
        })
        continue
      }

      hitCount.value += 1
      emitEvent({
        type: 'hit',
        id: entity.id,
        obstacle: entity.obstacleKind ?? 'oilBarrel',
        hits: hitCount.value,
        ...impactPoint,
      })

      if (hitCount.value >= MAX_HITS) {
        finishGame('crash', entity.obstacleKind ?? 'oilBarrel', impactPoint)
        return
      }
    }

    entities.value = nextEntities
  }

  function spawnObstacleWave() {
    const distanceMeters = distance.value
    const laneCount = shouldSpawnDoubleObstacle(distanceMeters) ? 2 : 1
    const openLanes = shuffleLanes(getOpenLanes(false))
    const safeWave = resolveReachableSafeLane(openLanes, laneCount, playerLane.value)
    const spawnedEntities = createObstacleWaveEntities(
      safeWave?.obstacleLanes ?? pickObstacleLanes(laneCount),
      0,
    )

    entities.value = [...entities.value, ...spawnedEntities]
  }

  function spawnCollectible() {
    const lane = pickOpenLane(true)
    const kind = pickRunnerCollectibleKind({
      distanceMeters: distance.value,
      reviveCharges: reviveCharges.value,
      elapsedSeconds: elapsedMs.value / 1000,
      lastReviveSpawnedAt,
      reviveCooldownSeconds,
    })
    const size = getCollectibleSize(kind)
    if (kind === 'reviveBadge') {
      lastReviveSpawnedAt = elapsedMs.value / 1000
      reviveCooldownSeconds = getNextReviveCooldownSeconds()
    }
    entities.value = [
      ...entities.value,
      {
        id: entityIdSeed++,
        lane,
        y: -size.height - 50,
        xShift: 0,
        kind: 'collectible',
        collectibleKind: kind,
        width: size.width,
        height: size.height,
        floatPhase: Math.random() * Math.PI * 2,
      },
    ]
  }

  function applyCollectible(kind: PixelRunnerCollectibleKind) {
    bonusScore.value += getCollectibleBonus(kind)

    switch (kind) {
      case 'starlight':
        break
      case 'neonShield':
        shieldRemaining.value = Math.max(shieldRemaining.value, RUNNER_SHIELD_DURATION_SECONDS)
        break
      case 'speedShoes':
        sprintRemaining.value = Math.max(sprintRemaining.value, RUNNER_SPRINT_DURATION_SECONDS)
        break
      case 'reviveBadge':
        reviveCharges.value = Math.min(RUNNER_REVIVE_MAX_CHARGES, reviveCharges.value + 1)
        break
      case 'magnetBracelet':
        magnetRemaining.value = Math.max(magnetRemaining.value, RUNNER_MAGNET_DURATION_SECONDS)
        break
    }
  }

  function emitEvent(event: PixelRunnerEvent) {
    lastEvent.value = event
  }

  function finishGame(
    reason: 'manual' | 'crash',
    obstacle?: PixelRunnerObstacleKind,
    impactPoint?: PixelRunnerImpactPayload,
  ) {
    if (isGameOver.value) {
      return
    }

    isGameOver.value = true
    isRunning.value = false
    emitEvent({
      type: 'finish',
      id: Date.now(),
      reason,
      obstacle,
      ...impactPoint,
    })
  }

  function getTrackSpeed() {
    return getRunnerTrackSpeed(distancePx.value, sprintRemaining.value > 0)
  }

  function getLaneCenter(lane: 0 | 1 | 2) {
    const { width } = stageSize.value
    const safeWidth = Math.max(width, 240)
    const roadLeft = safeWidth * ROAD_LEFT_RATIO
    const roadRight = safeWidth * ROAD_RIGHT_RATIO
    const laneWidth = (roadRight - roadLeft) / LANE_COUNT
    return roadLeft + laneWidth * (lane + 0.5)
  }

  function getPlayerRect() {
    const { width, height } = stageSize.value
    const playerWidth = Math.max(width * PLAYER_WIDTH_RATIO, 58)
    const playerHeight = Math.max(height * PLAYER_HEIGHT_RATIO, 84)
    const playerBottom = Math.max(height * PLAYER_BOTTOM_OFFSET_RATIO, PLAYER_BOTTOM_OFFSET_MIN)
    const centerX = getLaneCenter(playerLane.value)
    const bottom = height - playerBottom
    return {
      left: centerX - playerWidth / 2,
      top: bottom - playerHeight,
      right: centerX + playerWidth / 2,
      bottom,
      width: playerWidth,
      height: playerHeight,
    }
  }

  function getEntityRect(entity: RunnerEntity) {
    const centerX = getLaneCenter(entity.lane) + entity.xShift
    const top = entity.y
    const width = entity.width
    const height = entity.height
    const left = centerX - width / 2
    return {
      left,
      top,
      right: left + width,
      bottom: top + height,
      width,
      height,
    }
  }

  function getCollisionImpactPoint(
    playerRect: ReturnType<typeof getPlayerRect>,
    entityRect: ReturnType<typeof getEntityRect>,
  ) {
    const overlapLeft = Math.max(playerRect.left, entityRect.left)
    const overlapRight = Math.min(playerRect.right, entityRect.right)
    const overlapTop = Math.max(playerRect.top, entityRect.top)
    const overlapBottom = Math.min(playerRect.bottom, entityRect.bottom)

    return {
      impactX: (overlapLeft + overlapRight) / 2,
      impactY: (overlapTop + overlapBottom) / 2,
    }
  }

  function getCollectibleBonus(kind: PixelRunnerCollectibleKind) {
    switch (kind) {
      case 'starlight':
        return 260
      case 'neonShield':
        return 120
      case 'speedShoes':
        return 150
      case 'reviveBadge':
        return 180
      case 'magnetBracelet':
        return 140
    }
  }

  function getCollectibleSize(kind: PixelRunnerCollectibleKind) {
    switch (kind) {
      case 'starlight':
        return { width: 58, height: 58 }
      case 'neonShield':
        return { width: 58, height: 58 }
      case 'speedShoes':
        return { width: 62, height: 50 }
      case 'reviveBadge':
        return { width: 56, height: 56 }
      case 'magnetBracelet':
        return { width: 58, height: 58 }
    }
  }

  function getObstacleSize(kind: PixelRunnerObstacleKind) {
    switch (kind) {
      case 'oilBarrel':
        return { width: 58, height: 58 }
      case 'bike':
        return { width: 72, height: 72 }
      case 'bollard':
        return { width: 64, height: 64 }
      case 'metalBox':
        return { width: 70, height: 70 }
    }
  }

  function createObstacleWaveEntities(lanes: RunnerLane[], yOffset: number) {
    return lanes.map((lane) => {
      const kind = obstacleKinds[randomInt(0, obstacleKinds.length - 1)]
      const size = getObstacleSize(kind)

      return {
        id: entityIdSeed++,
        lane,
        y: -size.height - 40 + yOffset,
        xShift: 0,
        kind: 'obstacle' as const,
        obstacleKind: kind,
        width: size.width,
        height: size.height,
        floatPhase: Math.random() * Math.PI * 2,
      }
    })
  }

  function pickObstacleLanes(count: 1 | 2) {
    const lanes = shuffleLanes(getOpenLanes(false))
    const candidates = lanes.length >= count ? lanes : shuffleLanes([0, 1, 2] as RunnerLane[])
    return candidates.slice(0, count)
  }

  function pickOpenLane(collectible = false) {
    const candidates = getOpenLanes(collectible)
    return candidates[randomInt(0, candidates.length - 1)]
  }

  function getOpenLanes(collectible = false) {
    const activeLaneCounts = new Map<RunnerLane, number>([
      [0, 0],
      [1, 0],
      [2, 0],
    ])

    for (const entity of entities.value) {
      if (entity.y < 220) {
        activeLaneCounts.set(entity.lane, (activeLaneCounts.get(entity.lane) ?? 0) + 1)
      }
    }

    const lanes = ([0, 1, 2] as const).filter((lane) => (activeLaneCounts.get(lane) ?? 0) < (collectible ? 2 : 1))
    return lanes.length ? [...lanes] : ([0, 1, 2] as RunnerLane[])
  }

  function clampLane(value: number) {
    return Math.max(0, Math.min(LANE_COUNT - 1, value)) as RunnerLane
  }

  function randomInt(min: number, max: number) {
    return Math.floor(min + Math.random() * (max - min + 1))
  }

  function shuffleLanes(lanes: RunnerLane[]) {
    return [...lanes].sort(() => Math.random() - 0.5)
  }

  return {
    playerLane,
    playerStyle,
    playerState,
    entities,
    score,
    distance,
    hitCount,
    collisionsLeft,
    elapsedSeconds,
    speedPxPerSecond,
    entitiesSnapshot,
    shieldRemaining,
    sprintRemaining,
    magnetRemaining,
    reviveCharges,
    isGameOver,
    backgroundOffset,
    lastEvent,
    moveLeft,
    moveRight,
    moveToLane,
    requestManualFinish,
    finishGame,
  }
}
