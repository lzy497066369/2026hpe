import { computed, readonly, shallowRef } from 'vue'
import * as THREE from 'three'

export type ThreeRunnerCollectibleKind =
  | 'starlight'
  | 'neonShield'
  | 'speedShoes'
  | 'reviveBadge'
  | 'magnetBracelet'

export type ThreeRunnerObstacleKind = 'oilBarrel' | 'bike' | 'bollard' | 'metalBox'

export interface ThreeRunnerEntitySnapshot {
  id: number
  lane: 0 | 1 | 2
  z: number
  xShift: number
  kind: 'collectible' | 'obstacle'
  collectibleKind?: ThreeRunnerCollectibleKind
  obstacleKind?: ThreeRunnerObstacleKind
}

export type ThreeRunnerEvent =
  | { type: 'collect'; id: number; kind: ThreeRunnerCollectibleKind; bonus: number }
  | { type: 'hit'; id: number; obstacle: ThreeRunnerObstacleKind; hits: number }
  | { type: 'dodge'; id: number; obstacle: ThreeRunnerObstacleKind; bonus: number }
  | { type: 'finish'; id: number; reason: 'manual' | 'crash' }

export type ThreeRunnerTextureMap = Record<ThreeRunnerCollectibleKind, string>

interface ThreeRunnerGameOptions {
  textures: ThreeRunnerTextureMap
}

interface RunnerEntity {
  id: number
  lane: 0 | 1 | 2
  z: number
  xShift: number
  radius: number
  kind: 'collectible' | 'obstacle'
  collectibleKind?: ThreeRunnerCollectibleKind
  obstacleKind?: ThreeRunnerObstacleKind
  mesh: THREE.Object3D
  collected: boolean
}

const LANE_COUNT = 3
const MAX_HITS = 3
const BASE_SPEED = 380
const PLAYER_Z = 4.8
const SPAWN_Z = -78
const DESPAWN_Z = 9.8
const TRACK_LENGTH = 112
const TRACK_WIDTH = 8.6
const LANES: readonly [number, number, number] = [-2.85, 0, 2.85]
const laneX = (lane: 0 | 1 | 2): number => LANES[lane]

const collectibleKinds: ThreeRunnerCollectibleKind[] = [
  'starlight',
  'neonShield',
  'speedShoes',
  'reviveBadge',
  'magnetBracelet',
]

const obstacleKinds: ThreeRunnerObstacleKind[] = ['oilBarrel', 'bike', 'bollard', 'metalBox']

export function useThreeRunnerGame(options: ThreeRunnerGameOptions) {
  const playerLane = shallowRef<0 | 1 | 2>(1)
  const distancePx = shallowRef(0)
  const bonusScore = shallowRef(0)
  const hitCount = shallowRef(0)
  const elapsedMs = shallowRef(0)
  const speedPxPerSecond = shallowRef(BASE_SPEED)
  const shieldRemaining = shallowRef(0)
  const sprintRemaining = shallowRef(0)
  const magnetRemaining = shallowRef(0)
  const jumpRemaining = shallowRef(0)
  const slideRemaining = shallowRef(0)
  const reviveCharges = shallowRef(0)
  const isGameOver = shallowRef(false)
  const isRunning = shallowRef(false)
  const lastEvent = shallowRef<ThreeRunnerEvent | null>(null)
  const entitiesSnapshot = shallowRef<ThreeRunnerEntitySnapshot[]>([])

  let hostElement: HTMLElement | null = null
  let scene: THREE.Scene | null = null
  let camera: THREE.PerspectiveCamera | null = null
  let renderer: THREE.WebGLRenderer | null = null
  let playerGroup: THREE.Group | null = null
  let playerTargetX = laneX(1)
  let rafId = 0
  let lastFrameAt = 0
  let obstacleAccumulator = 0
  let collectibleAccumulator = 0
  let entityIdSeed = 1
  let resizeObserver: ResizeObserver | null = null
  let trackFlowOffset = 0

  const entities: RunnerEntity[] = []
  const laneMarks: THREE.Mesh[] = []
  const trackBars: THREE.Mesh<THREE.BoxGeometry, THREE.MeshBasicMaterial>[] = []
  const textureLoader = new THREE.TextureLoader()
  const textureCache = new Map<ThreeRunnerCollectibleKind, THREE.Texture>()

  const score = computed(() => Math.floor(distancePx.value / 3) + bonusScore.value)
  const distance = computed(() => Math.floor(distancePx.value / 30))
  const collisionsLeft = computed(() => Math.max(MAX_HITS - hitCount.value, 0))
  const elapsedSeconds = computed(() => Math.floor(elapsedMs.value / 1000))
  const playerState = computed(() => ({
    isShielded: shieldRemaining.value > 0,
    isSprinting: sprintRemaining.value > 0,
    hasMagnet: magnetRemaining.value > 0,
    isJumping: jumpRemaining.value > 0,
    isSliding: slideRemaining.value > 0,
    reviveCharges: reviveCharges.value,
  }))

  function mount(element: HTMLElement) {
    hostElement = element
    createScene(element)
    observeSize(element)
    isRunning.value = true
    rafId = window.requestAnimationFrame(step)
  }

  function destroy() {
    isRunning.value = false
    if (rafId) {
      window.cancelAnimationFrame(rafId)
      rafId = 0
    }
    resizeObserver?.disconnect()
    resizeObserver = null
    disposeScene()
    hostElement = null
  }

  function moveLeft() {
    if (isGameOver.value) {
      return
    }
    playerLane.value = Math.max(0, playerLane.value - 1) as 0 | 1 | 2
    playerTargetX = laneX(playerLane.value)
  }

  function moveRight() {
    if (isGameOver.value) {
      return
    }
    playerLane.value = Math.min(LANE_COUNT - 1, playerLane.value + 1) as 0 | 1 | 2
    playerTargetX = laneX(playerLane.value)
  }

  function moveToLane(lane: number) {
    if (isGameOver.value) {
      return
    }
    playerLane.value = clampLane(lane)
    playerTargetX = laneX(playerLane.value)
  }

  function jump() {
    if (isGameOver.value || slideRemaining.value > 0) {
      return
    }

    jumpRemaining.value = Math.max(jumpRemaining.value, 0.72)
  }

  function slide() {
    if (isGameOver.value || jumpRemaining.value > 0) {
      return
    }

    slideRemaining.value = Math.max(slideRemaining.value, 0.62)
  }

  function requestManualFinish() {
    finishGame('manual')
  }

  function finishGame(reason: 'manual' | 'crash') {
    if (isGameOver.value) {
      return
    }

    isGameOver.value = true
    isRunning.value = false
    emitEvent({
      type: 'finish',
      id: Date.now(),
      reason,
    })
  }

  function createScene(element: HTMLElement) {
    scene = new THREE.Scene()
    scene.background = null
    scene.fog = new THREE.FogExp2(0x70ddff, 0.018)

    camera = new THREE.PerspectiveCamera(58, 1, 0.1, 180)
    camera.position.set(0, 6.8, 13.4)
    camera.lookAt(0, 0.8, -18)

    renderer = new THREE.WebGLRenderer({
      antialias: true,
      alpha: true,
      powerPreference: 'high-performance',
    })
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2))
    renderer.shadowMap.enabled = true
    renderer.shadowMap.type = THREE.PCFSoftShadowMap
    renderer.outputColorSpace = THREE.SRGBColorSpace
    renderer.setClearColor(0x000000, 0)
    renderer.domElement.className = 'game-play-webgl-canvas'

    element.innerHTML = ''
    element.appendChild(renderer.domElement)
    resizeRenderer()

    createLights()
    createEnvironment()
    playerGroup = createPlayer()
    scene.add(playerGroup)
  }

  function createLights() {
    if (!scene) {
      return
    }

    const hemiLight = new THREE.HemisphereLight(0xaeefff, 0x082049, 2.2)
    scene.add(hemiLight)

    const sunLight = new THREE.DirectionalLight(0xffffff, 2.3)
    sunLight.position.set(-4, 10, 6)
    sunLight.castShadow = true
    sunLight.shadow.mapSize.set(1024, 1024)
    sunLight.shadow.camera.near = 1
    sunLight.shadow.camera.far = 40
    sunLight.shadow.camera.left = -12
    sunLight.shadow.camera.right = 12
    sunLight.shadow.camera.top = 12
    sunLight.shadow.camera.bottom = -12
    scene.add(sunLight)

    const neonLight = new THREE.PointLight(0x26dfff, 12, 42, 1.45)
    neonLight.position.set(0, 2.8, -10)
    scene.add(neonLight)
  }

  function createEnvironment() {
    if (!scene) {
      return
    }

    const trackMaterial = new THREE.MeshStandardMaterial({
      color: 0x7c5dff,
      metalness: 0.08,
      roughness: 0.72,
      emissive: 0xff63d7,
      emissiveIntensity: 0.28,
      transparent: true,
      opacity: 0.18,
    })
    const track = new THREE.Mesh(new THREE.BoxGeometry(TRACK_WIDTH, 0.28, TRACK_LENGTH), trackMaterial)
    track.position.set(0, -0.18, -TRACK_LENGTH / 2 + 7)
    track.receiveShadow = true
    scene.add(track)

    const sideMaterial = new THREE.MeshStandardMaterial({
      color: 0x8cf8ff,
      emissive: 0x00d5ff,
      emissiveIntensity: 0.95,
      metalness: 0.45,
      roughness: 0.26,
      transparent: true,
      opacity: 0.42,
    })

    for (const x of [-TRACK_WIDTH / 2 - 0.24, TRACK_WIDTH / 2 + 0.24]) {
      const rail = new THREE.Mesh(new THREE.BoxGeometry(0.18, 0.28, TRACK_LENGTH), sideMaterial)
      rail.position.set(x, 0.12, -TRACK_LENGTH / 2 + 7)
      scene.add(rail)
    }

    const laneMaterial = new THREE.MeshBasicMaterial({
      color: 0xdffcff,
      transparent: true,
      opacity: 0.46,
    })

    for (const x of [-1.42, 1.42]) {
      const laneLine = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.04, TRACK_LENGTH), laneMaterial)
      laneLine.position.set(x, 0.04, -TRACK_LENGTH / 2 + 7)
      scene.add(laneLine)
      laneMarks.push(laneLine)
    }

    const barMaterial = new THREE.MeshBasicMaterial({
      color: 0xffffff,
      transparent: true,
      opacity: 0.2,
    })

    for (let index = 0; index < 18; index += 1) {
      const bar = new THREE.Mesh(new THREE.BoxGeometry(TRACK_WIDTH * 0.86, 0.035, 0.08), barMaterial)
      bar.position.set(0, 0.08, 6 - index * 6.1)
      scene.add(bar)
      trackBars.push(bar)
    }
  }

  function createPlayer() {
    const group = new THREE.Group()
    group.position.set(LANES[playerLane.value], 0, PLAYER_Z)

    const bodyMaterial = new THREE.MeshStandardMaterial({
      color: 0x19bfff,
      metalness: 0.25,
      roughness: 0.28,
      emissive: 0x045bb7,
      emissiveIntensity: 0.25,
    })
    const darkMaterial = new THREE.MeshStandardMaterial({
      color: 0x111b58,
      metalness: 0.18,
      roughness: 0.32,
    })
    const skinMaterial = new THREE.MeshStandardMaterial({
      color: 0xff9b70,
      roughness: 0.45,
    })

    const body = new THREE.Mesh(new THREE.CapsuleGeometry(0.42, 0.82, 6, 12), bodyMaterial)
    body.position.y = 1.2
    body.castShadow = true
    group.add(body)

    const head = new THREE.Mesh(new THREE.SphereGeometry(0.36, 18, 16), darkMaterial)
    head.position.y = 2.03
    head.castShadow = true
    group.add(head)

    const face = new THREE.Mesh(new THREE.BoxGeometry(0.38, 0.18, 0.05), skinMaterial)
    face.position.set(0, 1.97, 0.33)
    group.add(face)

    for (const side of [-1, 1]) {
      const arm = new THREE.Mesh(new THREE.CapsuleGeometry(0.11, 0.54, 4, 8), skinMaterial)
      arm.name = side < 0 ? 'leftArm' : 'rightArm'
      arm.position.set(side * 0.46, 1.14, 0.02)
      arm.rotation.z = side * 0.28
      arm.castShadow = true
      group.add(arm)

      const leg = new THREE.Mesh(new THREE.CapsuleGeometry(0.13, 0.62, 4, 8), darkMaterial)
      leg.name = side < 0 ? 'leftLeg' : 'rightLeg'
      leg.position.set(side * 0.18, 0.42, 0.02)
      leg.castShadow = true
      group.add(leg)
    }

    const shadow = new THREE.Mesh(
      new THREE.CircleGeometry(0.86, 32),
      new THREE.MeshBasicMaterial({ color: 0x001336, transparent: true, opacity: 0.32 }),
    )
    shadow.rotation.x = -Math.PI / 2
    shadow.position.y = 0.02
    group.add(shadow)

    return group
  }

  function step(now: number) {
    if (!isRunning.value) {
      renderFrame()
      return
    }

    if (!lastFrameAt) {
      lastFrameAt = now
      rafId = window.requestAnimationFrame(step)
      return
    }

    const dt = Math.min((now - lastFrameAt) / 1000, 0.032)
    lastFrameAt = now

    tick(dt, now / 1000)
    renderFrame()
    rafId = window.requestAnimationFrame(step)
  }

  function tick(dt: number, time: number) {
    elapsedMs.value += dt * 1000

    shieldRemaining.value = Math.max(0, shieldRemaining.value - dt)
    sprintRemaining.value = Math.max(0, sprintRemaining.value - dt)
    magnetRemaining.value = Math.max(0, magnetRemaining.value - dt)
    jumpRemaining.value = Math.max(0, jumpRemaining.value - dt)
    slideRemaining.value = Math.max(0, slideRemaining.value - dt)

    const trackSpeed = getTrackSpeed()
    const zSpeed = trackSpeed / 54
    speedPxPerSecond.value = trackSpeed
    distancePx.value += trackSpeed * dt

    obstacleAccumulator += dt
    collectibleAccumulator += dt

    const obstacleInterval = Math.max(0.42, 0.92 - Math.min(distancePx.value / 3200, 0.34))
    const collectibleInterval = Math.max(0.45, 1.04 - Math.min(distancePx.value / 4200, 0.34))

    if (obstacleAccumulator >= obstacleInterval) {
      obstacleAccumulator = 0
      spawnObstacle()
    }

    if (collectibleAccumulator >= collectibleInterval) {
      collectibleAccumulator = 0
      spawnCollectible()
    }

    updatePlayer(dt, time)
    updateTrack(zSpeed, dt)
    updateEntities(dt, zSpeed, time)
  }

  function updatePlayer(dt: number, time: number) {
    if (!playerGroup) {
      return
    }

    playerGroup.position.x += (playerTargetX - playerGroup.position.x) * Math.min(dt * 12, 1)
    const jumpProgress = jumpRemaining.value > 0 ? 1 - jumpRemaining.value / 0.72 : 0
    const jumpArc = jumpRemaining.value > 0 ? Math.sin(jumpProgress * Math.PI) * 1.28 : 0
    const slideDip = slideRemaining.value > 0 ? -0.22 : 0
    playerGroup.position.y = Math.sin(time * 14) * 0.045 + jumpArc + slideDip

    const isShielded = shieldRemaining.value > 0
    const isSprinting = sprintRemaining.value > 0
    const hasMagnet = magnetRemaining.value > 0
    const scalePulse = 1 + (isSprinting ? Math.sin(time * 18) * 0.035 : 0)
    playerGroup.scale.set(scalePulse, slideRemaining.value > 0 ? 0.68 : scalePulse, scalePulse)

    playerGroup.traverse((child: THREE.Object3D) => {
      if (child instanceof THREE.Mesh && child.material instanceof THREE.MeshStandardMaterial) {
        if (child.name === 'leftArm') {
          child.rotation.x = Math.sin(time * 16) * 0.42
        }
        if (child.name === 'rightArm') {
          child.rotation.x = -Math.sin(time * 16) * 0.42
        }
        if (child.name === 'leftLeg') {
          child.rotation.x = -Math.sin(time * 16) * 0.36
        }
        if (child.name === 'rightLeg') {
          child.rotation.x = Math.sin(time * 16) * 0.36
        }
        child.material.emissiveIntensity = isShielded || hasMagnet ? 0.75 : 0.25
      }
    })
  }

  function updateTrack(zSpeed: number, dt: number) {
    trackFlowOffset += zSpeed * dt
    for (let index = 0; index < trackBars.length; index += 1) {
      const bar = trackBars[index]
      bar.position.z += zSpeed * dt
      if (bar.position.z > 7.5) {
        bar.position.z -= 18 * 6.1
      }
      bar.material.opacity = 0.12 + Math.abs(Math.sin(trackFlowOffset + index * 0.35)) * 0.22
    }
  }

  function updateEntities(dt: number, zSpeed: number, time: number) {
    const nextEntities: RunnerEntity[] = []
    const playerX = playerGroup?.position.x ?? LANES[playerLane.value]

    for (const entity of entities) {
      const movingFactor = entity.kind === 'collectible' ? 1 : 1.04
      entity.z += zSpeed * dt * movingFactor

      if (entity.kind === 'collectible' && magnetRemaining.value > 0 && entity.collectibleKind === 'starlight') {
        const dx = playerX - entity.mesh.position.x
        const dz = PLAYER_Z - entity.z
        const distanceToPlayer = Math.sqrt(dx * dx + dz * dz)
        if (distanceToPlayer < 7.2) {
          entity.xShift += dx * Math.min(dt * 5.8, 0.32)
        }
      }

      entity.mesh.position.x = LANES[entity.lane] + entity.xShift
      entity.mesh.position.z = entity.z
      entity.mesh.rotation.y += entity.kind === 'collectible' ? dt * 1.8 : 0
      entity.mesh.position.y += entity.kind === 'collectible' ? Math.sin(time * 4 + entity.id) * 0.004 : 0

      if (entity.z > DESPAWN_Z) {
        removeEntityMesh(entity)
        continue
      }

      if (!entity.collected && hasCollided(entity, playerX)) {
        entity.collected = true
        handleEntityCollision(entity)
        removeEntityMesh(entity)
        continue
      }

      nextEntities.push(entity)
    }

    entities.length = 0
    entities.push(...nextEntities)
    syncEntitiesSnapshot()
  }

  function handleEntityCollision(entity: RunnerEntity) {
    if (entity.kind === 'collectible') {
      const kind = entity.collectibleKind ?? 'starlight'
      applyCollectible(kind)
      emitEvent({
        type: 'collect',
        id: entity.id,
        kind,
        bonus: getCollectibleBonus(kind),
      })
      return
    }

    const obstacle = entity.obstacleKind ?? 'oilBarrel'

    if (canDodgeObstacle(obstacle)) {
      bonusScore.value += 70
      emitEvent({
        type: 'dodge',
        id: entity.id,
        obstacle,
        bonus: 70,
      })
      return
    }

    if (shieldRemaining.value > 0) {
      bonusScore.value += 40
      return
    }

    if (sprintRemaining.value > 0) {
      bonusScore.value += 80
      emitEvent({
        type: 'collect',
        id: entity.id,
        kind: 'speedShoes',
        bonus: 80,
      })
      return
    }

    if (reviveCharges.value > 0) {
      reviveCharges.value -= 1
      emitEvent({
        type: 'collect',
        id: entity.id,
        kind: 'reviveBadge',
        bonus: 0,
      })
      return
    }

    hitCount.value += 1
    emitEvent({
      type: 'hit',
      id: entity.id,
      obstacle,
      hits: hitCount.value,
    })

    if (hitCount.value >= MAX_HITS) {
      finishGame('crash')
    }
  }

  function spawnObstacle() {
    if (!scene) {
      return
    }

    const lane = pickOpenLane()
    const kind = obstacleKinds[randomInt(0, obstacleKinds.length - 1)]
    const mesh = createObstacleMesh(kind)
    const entity: RunnerEntity = {
      id: entityIdSeed++,
      lane,
      z: SPAWN_Z,
      xShift: 0,
      radius: kind === 'bike' ? 1.1 : 0.82,
      kind: 'obstacle',
      obstacleKind: kind,
      mesh,
      collected: false,
    }
    mesh.position.set(LANES[lane], 0, entity.z)
    scene.add(mesh)
    entities.push(entity)
    syncEntitiesSnapshot()
  }

  function spawnCollectible() {
    if (!scene) {
      return
    }

    const lane = pickOpenLane(true)
    const kind = collectibleKinds[randomInt(0, collectibleKinds.length - 1)]
    const mesh = createCollectibleMesh(kind)
    const entity: RunnerEntity = {
      id: entityIdSeed++,
      lane,
      z: SPAWN_Z - 2,
      xShift: 0,
      radius: 0.72,
      kind: 'collectible',
      collectibleKind: kind,
      mesh,
      collected: false,
    }
    mesh.position.set(LANES[lane], 1.08, entity.z)
    scene.add(mesh)
    entities.push(entity)
    syncEntitiesSnapshot()
  }

  function createCollectibleMesh(kind: ThreeRunnerCollectibleKind) {
    const texture = getTexture(kind)
    const material = new THREE.SpriteMaterial({
      map: texture,
      color: 0xffffff,
      transparent: true,
      depthWrite: false,
    })
    const sprite = new THREE.Sprite(material)
    sprite.scale.set(1.35, 1.35, 1)

    const glow = new THREE.Mesh(
      new THREE.SphereGeometry(0.62, 18, 12),
      new THREE.MeshBasicMaterial({
        color: getCollectibleColor(kind),
        transparent: true,
        opacity: 0.22,
      }),
    )
    const group = new THREE.Group()
    group.add(glow)
    group.add(sprite)
    return group
  }

  function createObstacleMesh(kind: ThreeRunnerObstacleKind) {
    switch (kind) {
      case 'oilBarrel':
        return createOilBarrel()
      case 'bike':
        return createBike()
      case 'bollard':
        return createBollard()
      case 'metalBox':
        return createMetalBox()
    }
  }

  function createOilBarrel() {
    const group = new THREE.Group()
    const body = new THREE.Mesh(
      new THREE.CylinderGeometry(0.44, 0.44, 1.15, 24),
      new THREE.MeshStandardMaterial({ color: 0xff7a23, metalness: 0.35, roughness: 0.28 }),
    )
    body.position.y = 0.6
    body.castShadow = true
    group.add(body)
    const bandMaterial = new THREE.MeshStandardMaterial({ color: 0x17316f, metalness: 0.35, roughness: 0.32 })
    for (const y of [0.28, 0.6, 0.92]) {
      const band = new THREE.Mesh(new THREE.CylinderGeometry(0.455, 0.455, 0.06, 24), bandMaterial)
      band.position.y = y
      group.add(band)
    }
    return group
  }

  function createBike() {
    const group = new THREE.Group()
    const dark = new THREE.MeshStandardMaterial({ color: 0x16235d, metalness: 0.25, roughness: 0.3 })
    const cyan = new THREE.MeshStandardMaterial({ color: 0x20d9ff, emissive: 0x068ee0, emissiveIntensity: 0.45 })
    for (const x of [-0.48, 0.48]) {
      const wheel = new THREE.Mesh(new THREE.TorusGeometry(0.28, 0.045, 8, 22), dark)
      wheel.position.set(x, 0.32, 0)
      wheel.rotation.y = Math.PI / 2
      wheel.castShadow = true
      group.add(wheel)
    }
    const frame = new THREE.Mesh(new THREE.BoxGeometry(1.1, 0.1, 0.12), cyan)
    frame.position.y = 0.54
    frame.castShadow = true
    group.add(frame)
    const handle = new THREE.Mesh(new THREE.BoxGeometry(0.18, 0.62, 0.1), dark)
    handle.position.set(0.42, 0.88, 0)
    handle.rotation.z = -0.22
    group.add(handle)
    return group
  }

  function createBollard() {
    const group = new THREE.Group()
    const cone = new THREE.Mesh(
      new THREE.ConeGeometry(0.52, 1.35, 4),
      new THREE.MeshStandardMaterial({ color: 0xffd83d, roughness: 0.34, metalness: 0.1 }),
    )
    cone.position.y = 0.72
    cone.rotation.y = Math.PI / 4
    cone.castShadow = true
    group.add(cone)
    const stripe = new THREE.Mesh(
      new THREE.BoxGeometry(0.72, 0.12, 0.08),
      new THREE.MeshBasicMaterial({ color: 0xffffff }),
    )
    stripe.position.y = 0.74
    stripe.position.z = 0.34
    group.add(stripe)
    return group
  }

  function createMetalBox() {
    const group = new THREE.Group()
    const box = new THREE.Mesh(
      new THREE.BoxGeometry(0.94, 0.82, 0.94),
      new THREE.MeshStandardMaterial({ color: 0x8da3bd, metalness: 0.45, roughness: 0.24 }),
    )
    box.position.y = 0.48
    box.rotation.y = 0.18
    box.castShadow = true
    group.add(box)
    const cap = new THREE.Mesh(
      new THREE.BoxGeometry(1.02, 0.08, 1.02),
      new THREE.MeshStandardMaterial({ color: 0xe8f6ff, metalness: 0.35, roughness: 0.2 }),
    )
    cap.position.y = 0.94
    group.add(cap)
    return group
  }

  function applyCollectible(kind: ThreeRunnerCollectibleKind) {
    bonusScore.value += getCollectibleBonus(kind)

    switch (kind) {
      case 'starlight':
        break
      case 'neonShield':
        shieldRemaining.value = Math.max(shieldRemaining.value, 3)
        break
      case 'speedShoes':
        sprintRemaining.value = Math.max(sprintRemaining.value, 5)
        break
      case 'reviveBadge':
        reviveCharges.value += 1
        break
      case 'magnetBracelet':
        magnetRemaining.value = Math.max(magnetRemaining.value, 5)
        break
    }
  }

  function hasCollided(entity: RunnerEntity, playerX: number) {
    const dz = Math.abs(entity.z - PLAYER_Z)
    const dx = Math.abs(entity.mesh.position.x - playerX)
    return dz < 1.08 && dx < entity.radius + 0.34
  }

  function canDodgeObstacle(kind: ThreeRunnerObstacleKind) {
    if ((kind === 'oilBarrel' || kind === 'bollard') && jumpRemaining.value > 0.18) {
      return true
    }

    if (kind === 'bike' && slideRemaining.value > 0.14) {
      return true
    }

    return false
  }

  function pickOpenLane(collectible = false) {
    const activeLaneCounts = new Map<0 | 1 | 2, number>([
      [0, 0],
      [1, 0],
      [2, 0],
    ])

    for (const entity of entities) {
      if (entity.z < -52) {
        activeLaneCounts.set(entity.lane, (activeLaneCounts.get(entity.lane) ?? 0) + 1)
      }
    }

    const lanes = ([0, 1, 2] as const).filter((lane) => (activeLaneCounts.get(lane) ?? 0) < (collectible ? 2 : 1))
    const candidates = lanes.length ? lanes : ([0, 1, 2] as const)
    return candidates[randomInt(0, candidates.length - 1)]
  }

  function observeSize(element: HTMLElement) {
    const onResize = () => resizeRenderer()

    if (typeof ResizeObserver !== 'undefined') {
      resizeObserver?.disconnect()
      resizeObserver = new ResizeObserver(onResize)
      resizeObserver.observe(element)
      return
    }

    window.addEventListener('resize', onResize)
  }

  function resizeRenderer() {
    if (!hostElement || !renderer || !camera) {
      return
    }

    const rect = hostElement.getBoundingClientRect()
    const width = Math.max(Math.round(rect.width), 1)
    const height = Math.max(Math.round(rect.height), 1)
    renderer.setSize(width, height, false)
    camera.aspect = width / height
    camera.updateProjectionMatrix()
  }

  function renderFrame() {
    if (!renderer || !scene || !camera) {
      return
    }
    renderer.render(scene, camera)
  }

  function getTexture(kind: ThreeRunnerCollectibleKind) {
    const cached = textureCache.get(kind)
    if (cached) {
      return cached
    }

    const texture = textureLoader.load(options.textures[kind])
    texture.colorSpace = THREE.SRGBColorSpace
    textureCache.set(kind, texture)
    return texture
  }

  function removeEntityMesh(entity: RunnerEntity) {
    scene?.remove(entity.mesh)
    disposeObject(entity.mesh)
  }

  function disposeScene() {
    for (const entity of entities) {
      removeEntityMesh(entity)
    }
    entities.length = 0
    syncEntitiesSnapshot()
    laneMarks.length = 0
    trackBars.length = 0

    if (scene) {
      disposeObject(scene)
      scene.clear()
    }

    textureCache.forEach((texture) => texture.dispose())
    textureCache.clear()

    renderer?.dispose()
    if (renderer?.domElement.parentElement) {
      renderer.domElement.parentElement.removeChild(renderer.domElement)
    }

    scene = null
    camera = null
    renderer = null
    playerGroup = null
    lastFrameAt = 0
  }

  function disposeObject(object: THREE.Object3D) {
    object.traverse((child: THREE.Object3D) => {
      if (child instanceof THREE.Mesh || child instanceof THREE.Sprite) {
        const mesh = child as THREE.Mesh | THREE.Sprite
        const material = mesh.material
        if ('geometry' in mesh) {
          mesh.geometry.dispose()
        }
        if (Array.isArray(material)) {
          material.forEach((item) => item.dispose())
        } else {
          material.dispose()
        }
      }
    })
  }

  function getTrackSpeed() {
    const distanceBonus = Math.min(distancePx.value / 20, 260)
    const sprintBonus = sprintRemaining.value > 0 ? 130 : 0
    return BASE_SPEED + distanceBonus + sprintBonus
  }

  function getCollectibleBonus(kind: ThreeRunnerCollectibleKind) {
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

  function getCollectibleColor(kind: ThreeRunnerCollectibleKind) {
    switch (kind) {
      case 'starlight':
        return 0xffffff
      case 'neonShield':
        return 0x6efff1
      case 'speedShoes':
        return 0xffd84c
      case 'reviveBadge':
        return 0xff84b5
      case 'magnetBracelet':
        return 0x9edfff
    }
  }

  function emitEvent(event: ThreeRunnerEvent) {
    lastEvent.value = event
  }

  function syncEntitiesSnapshot() {
    entitiesSnapshot.value = entities.map((entity) => ({
      id: entity.id,
      lane: entity.lane,
      z: entity.z,
      xShift: entity.xShift,
      kind: entity.kind,
      collectibleKind: entity.collectibleKind,
      obstacleKind: entity.obstacleKind,
    }))
  }

  function clampLane(value: number) {
    return Math.max(0, Math.min(LANE_COUNT - 1, value)) as 0 | 1 | 2
  }

  function randomInt(min: number, max: number) {
    return Math.floor(min + Math.random() * (max - min + 1))
  }

  return {
    playerLane: readonly(playerLane),
    playerState,
    score,
    distance,
    hitCount: readonly(hitCount),
    collisionsLeft,
    elapsedSeconds,
    speedPxPerSecond: readonly(speedPxPerSecond),
    shieldRemaining: readonly(shieldRemaining),
    sprintRemaining: readonly(sprintRemaining),
    magnetRemaining: readonly(magnetRemaining),
    jumpRemaining: readonly(jumpRemaining),
    slideRemaining: readonly(slideRemaining),
    reviveCharges: readonly(reviveCharges),
    isGameOver: readonly(isGameOver),
    lastEvent: readonly(lastEvent),
    entitiesSnapshot: readonly(entitiesSnapshot),
    mount,
    destroy,
    moveLeft,
    moveRight,
    moveToLane,
    jump,
    slide,
    requestManualFinish,
    finishGame,
  }
}
