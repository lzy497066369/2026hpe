<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, shallowRef, useTemplateRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/game/bg.png'
import defenUrl from '@/assets/image/game/defen.png'
import juliItemUrl from '@/assets/image/game/juli-itme.png'
import runnerSpriteUrl from '@/assets/image/game/peroson-pao.gif'
import shengmingUrl from '@/assets/image/game/shengming.png'
import starFragmentUrl from '@/assets/image/game/prop/星光碎片.png'
import neonShieldUrl from '@/assets/image/game/prop/霓虹护盾.png'
import speedShoesUrl from '@/assets/image/game/prop/疾风跑鞋.png'
import reviveBadgeUrl from '@/assets/image/game/prop/续命徽章.png'
import magnetBraceletUrl from '@/assets/image/game/prop/磁力手环.png'
import oilBarrelUrl from '@/assets/image/game/prop/油桶.png'
import bikeUrl from '@/assets/image/game/prop/单车.png'
import bollardUrl from '@/assets/image/game/prop/路障墩.png'
import metalBoxUrl from '@/assets/image/game/prop/铁皮箱.png'
import crashSoundUrl from '@/assets/image/game/sound/游戏音效-碰撞障碍.mp3'
import eatSoundUrl from '@/assets/image/game/sound/游戏音效-吃道具.mp3'
import finishSoundUrl from '@/assets/image/game/sound/游戏音效-游戏结束.mp3'
import scoreSoundUrl from '@/assets/image/game/sound/游戏音效-结算得分.mp3'
import bgmUrl from '@/assets/image/game/sound/游戏背景音乐-欢快.mp3'
import { useThreeRunnerGame } from '@/composables/game/useThreeRunnerGame'
import { useActivityStore } from '@/stores/activity'
import type {
  ThreeRunnerCollectibleKind,
  ThreeRunnerEntitySnapshot,
  ThreeRunnerObstacleKind,
} from '@/composables/game/useThreeRunnerGame'
import type { GameRecordPayload } from '@/types/game'

const router = useRouter()
const activityStore = useActivityStore()
const stageRef = useTemplateRef<HTMLElement>('stage')
const touchStart = shallowRef<{ x: number; y: number } | null>(null)
const isSyncing = shallowRef(false)

const game = useThreeRunnerGame({
  textures: {
    starlight: starFragmentUrl,
    neonShield: neonShieldUrl,
    speedShoes: speedShoesUrl,
    reviveBadge: reviveBadgeUrl,
    magnetBracelet: magnetBraceletUrl,
  },
})

const scoreValue = computed(() => game.score.value)
const distanceValue = computed(() => game.distance.value)
const remainingHits = computed(() => game.collisionsLeft.value)
const shieldSeconds = computed(() => Math.ceil(game.shieldRemaining.value))
const sprintSeconds = computed(() => Math.ceil(game.sprintRemaining.value))
const magnetSeconds = computed(() => Math.ceil(game.magnetRemaining.value))
const jumpSeconds = computed(() => Math.ceil(game.jumpRemaining.value * 10) / 10)
const slideSeconds = computed(() => Math.ceil(game.slideRemaining.value * 10) / 10)
const speedLabel = computed(() => `${Math.round(game.speedPxPerSecond.value)} m/s`)
const activeState = computed(() => game.playerState.value)
const stageBackdropStyle = computed(() => ({
  backgroundImage: `url(${bgUrl})`,
}))
const visibleEntities = computed(() => [...game.entitiesSnapshot.value].sort((a, b) => a.z - b.z))
const runnerStyle = computed(() => {
  const jumpProgress = game.jumpRemaining.value > 0 ? 1 - game.jumpRemaining.value / 0.72 : 0
  const jumpLift = game.jumpRemaining.value > 0 ? Math.sin(jumpProgress * Math.PI) * 7.2 : 0
  const x = projectLaneX(game.playerLane.value, 1, 0)
  const height = activeState.value.isSliding ? 17.2 : 21.8

  return {
    left: `${x * 100}%`,
    top: `calc(91.8% - ${jumpLift}%)`,
    height: `clamp(154px, ${height}%, 236px)`,
    transform: `translate(-50%, -100%) scaleY(${activeState.value.isSliding ? 0.72 : 1})`,
  }
})

const collectibleSprites: Record<ThreeRunnerCollectibleKind, string> = {
  starlight: starFragmentUrl,
  neonShield: neonShieldUrl,
  speedShoes: speedShoesUrl,
  reviveBadge: reviveBadgeUrl,
  magnetBracelet: magnetBraceletUrl,
}

const obstacleSprites: Record<ThreeRunnerObstacleKind, string> = {
  oilBarrel: oilBarrelUrl,
  bike: bikeUrl,
  bollard: bollardUrl,
  metalBox: metalBoxUrl,
}

const obstacleLabel: Record<ThreeRunnerObstacleKind, string> = {
  oilBarrel: '油桶',
  bike: '单车',
  bollard: '路障墩',
  metalBox: '铁皮箱',
}

const collectibleLabel: Record<ThreeRunnerCollectibleKind, string> = {
  starlight: '星光碎片',
  neonShield: '霓虹护盾',
  speedShoes: '疾风跑鞋',
  reviveBadge: '续命徽章',
  magnetBracelet: '磁力手环',
}

let backgroundAudio: HTMLAudioElement | null = null
let finishAudio: HTMLAudioElement | null = null
let scoreAudio: HTMLAudioElement | null = null
let queuedRoute = false

onMounted(() => {
  if (stageRef.value) {
    game.mount(stageRef.value)
  }

  playBackgroundMusic()
  window.addEventListener('keydown', handleKeydown)
})

onBeforeUnmount(() => {
  game.destroy()
  stopAudio(backgroundAudio)
  stopAudio(finishAudio)
  stopAudio(scoreAudio)
  window.removeEventListener('keydown', handleKeydown)
})

watch(
  () => game.lastEvent.value,
  async (event) => {
    if (!event) {
      return
    }

    if (event.type === 'collect') {
      playSound(event.kind === 'starlight' ? scoreSoundUrl : eatSoundUrl)
      return
    }

    if (event.type === 'dodge') {
      playSound(scoreSoundUrl)
      return
    }

    if (event.type === 'hit') {
      playSound(crashSoundUrl)
      return
    }

    if (event.type === 'finish') {
      playSound(finishSoundUrl)
      await endAndSync()
    }
  },
  { immediate: true },
)

function handleKeydown(event: KeyboardEvent) {
  if (event.key === 'ArrowLeft') {
    event.preventDefault()
    game.moveLeft()
  }
  if (event.key === 'ArrowRight') {
    event.preventDefault()
    game.moveRight()
  }
  if (event.key === 'ArrowUp' || event.key === ' ') {
    event.preventDefault()
    game.jump()
  }
  if (event.key === 'ArrowDown') {
    event.preventDefault()
    game.slide()
  }
  if (event.key === 'Escape') {
    event.preventDefault()
    game.requestManualFinish()
  }
}

function handlePointerStart(event: PointerEvent) {
  touchStart.value = { x: event.clientX, y: event.clientY }
}

function handlePointerEnd(event: PointerEvent) {
  const start = touchStart.value
  if (!start) {
    return
  }

  const dx = event.clientX - start.x
  const dy = event.clientY - start.y
  touchStart.value = null

  if (Math.max(Math.abs(dx), Math.abs(dy)) < 24) {
    return
  }

  if (Math.abs(dx) > Math.abs(dy)) {
    if (dx > 0) {
      game.moveRight()
    } else {
      game.moveLeft()
    }
    return
  }

  if (dy < 0) {
    game.jump()
  } else {
    game.slide()
  }
}

function getEntitySkin(entity: ThreeRunnerEntitySnapshot) {
  if (entity.kind === 'collectible') {
    return collectibleSprites[entity.collectibleKind ?? 'starlight']
  }

  return obstacleSprites[entity.obstacleKind ?? 'oilBarrel']
}

function getEntityLabel(entity: ThreeRunnerEntitySnapshot) {
  if (entity.kind === 'collectible') {
    return collectibleLabel[entity.collectibleKind ?? 'starlight']
  }

  return obstacleLabel[entity.obstacleKind ?? 'oilBarrel']
}

function getEntityStyle(entity: ThreeRunnerEntitySnapshot) {
  const depth = clamp((entity.z + 78) / (4.8 + 78), 0, 1.08)
  const roadProgress = Math.pow(depth, 1.72)
  const laneX = projectLaneX(entity.lane, roadProgress, entity.xShift)
  const roadY = lerp(76.8, 89.8, roadProgress)
  const floatLift = entity.kind === 'collectible' ? lerp(1.6, 3.2, roadProgress) : 0
  const baseSize = entity.kind === 'collectible' ? 4.6 : 5.2
  const size = baseSize + roadProgress * (entity.kind === 'collectible' ? 4.8 : 6.6)
  const opacity = clamp(0.78 + roadProgress * 0.28, 0, 1)

  return {
    left: `${laneX * 100}%`,
    top: `${roadY - floatLift}%`,
    width: `clamp(24px, ${size}%, ${entity.kind === 'collectible' ? 96 : 122}px)`,
    opacity,
    zIndex: Math.round(30 + roadProgress * 120),
    '--shadow-scale': String(0.56 + roadProgress * 0.82),
    '--shadow-opacity': String(entity.kind === 'collectible' ? 0.18 + roadProgress * 0.18 : 0.22 + roadProgress * 0.3),
  }
}

function projectLaneX(lane: 0 | 1 | 2, progress: number, xShift: number) {
  const laneOffset = lane - 1
  const spread = lerp(0.018, 0.108, Math.pow(progress, 0.86))
  const shift = xShift * 0.014 * progress
  return clamp(0.5 + laneOffset * spread + shift, 0.29, 0.71)
}

function lerp(start: number, end: number, progress: number) {
  return start + (end - start) * progress
}

function clamp(value: number, min: number, max: number) {
  return Math.max(min, Math.min(max, value))
}

async function endAndSync() {
  if (queuedRoute || isSyncing.value) {
    return
  }

  queuedRoute = true
  isSyncing.value = true

  const payload: GameRecordPayload = {
    distance: distanceValue.value,
    score: scoreValue.value,
    duration: Math.max(game.elapsedSeconds.value, 1),
  }

  activityStore.completeGameRound(payload)

  try {
    await activityStore.syncGameRecord(payload)
  } catch {
    // 结果页会展示本地成绩，并允许用户重新同步。
  } finally {
    await nextTick()
    void router.push('/game/result')
  }
}

function playBackgroundMusic() {
  backgroundAudio = createAudio(bgmUrl, true, 0.42)
  void backgroundAudio.play().catch(() => undefined)
}

function playSound(url: string) {
  const audio = createAudio(url, false, 1)
  void audio.play().catch(() => undefined)
  if (url === finishSoundUrl) {
    finishAudio = audio
  } else if (url === scoreSoundUrl) {
    scoreAudio = audio
  }
}

function createAudio(url: string, loop: boolean, volume: number) {
  const audio = new Audio(url)
  audio.loop = loop
  audio.volume = volume
  return audio
}

function stopAudio(audio: HTMLAudioElement | null) {
  if (!audio) {
    return
  }
  audio.pause()
  audio.currentTime = 0
}
</script>

<template>
  <main class="game-three-page" aria-label="3D 跑酷试玩" @pointerdown="handlePointerStart" @pointerup="handlePointerEnd">
    <section class="game-three-stage-shell" :style="stageBackdropStyle">
      <section ref="stage" class="game-three-stage" aria-label="3D 跑酷赛道" />

      <section class="game-three-road-layer" aria-label="跑酷道路">
        <div class="game-three-vanish-glow" aria-hidden="true" />
        <img class="game-three-runner" :src="runnerSpriteUrl" alt="奔跑角色" :style="runnerStyle" />
        <div
          v-for="entity in visibleEntities"
          :key="entity.id"
          class="game-three-road-entity"
          :class="`game-three-road-entity--${entity.kind}`"
          :style="getEntityStyle(entity)"
        >
          <span class="game-three-entity-shadow" aria-hidden="true" />
          <img :src="getEntitySkin(entity)" :alt="getEntityLabel(entity)" />
        </div>
      </section>

      <header class="game-three-header">
        <button class="game-three-exit" type="button" @click="game.requestManualFinish">结束</button>
      </header>

      <section class="game-three-hud" aria-label="游戏状态">
        <div class="game-three-hud-card game-three-hud-card--distance" :style="{ backgroundImage: `url(${juliItemUrl})` }">
          <span class="game-three-sr-only">距离</span>
          <strong>{{ distanceValue }}</strong>
        </div>
        <div class="game-three-hud-card game-three-hud-card--score" :style="{ backgroundImage: `url(${defenUrl})` }">
          <span class="game-three-sr-only">得分</span>
          <strong>{{ scoreValue }}</strong>
        </div>
        <div class="game-three-hud-card game-three-hud-card--life" :style="{ backgroundImage: `url(${shengmingUrl})` }">
          <span class="game-three-sr-only">生命</span>
          <strong>{{ remainingHits }}</strong>
        </div>
      </section>

      <footer class="game-three-footer">
        <div class="game-three-badge" :class="{ active: activeState.isShielded }">
          <img :src="neonShieldUrl" alt="" />
          <span>护盾 {{ shieldSeconds }}s</span>
        </div>
        <div class="game-three-badge" :class="{ active: activeState.isSprinting }">
          <img :src="speedShoesUrl" alt="" />
          <span>冲刺 {{ sprintSeconds }}s</span>
        </div>
        <div class="game-three-badge" :class="{ active: activeState.hasMagnet }">
          <img :src="magnetBraceletUrl" alt="" />
          <span>磁吸 {{ magnetSeconds }}s</span>
        </div>
        <div class="game-three-badge" :class="{ active: activeState.isJumping }">
          <span>跳跃 {{ jumpSeconds }}s</span>
        </div>
        <div class="game-three-badge" :class="{ active: activeState.isSliding }">
          <span>下滑 {{ slideSeconds }}s</span>
        </div>
        <div class="game-three-badge">
          <img :src="reviveBadgeUrl" alt="" />
          <span>续命 {{ activeState.reviveCharges }} 次</span>
        </div>
        <div class="game-three-speed">速度 {{ speedLabel }}</div>
      </footer>
    </section>
  </main>
</template>

<style scoped>
.game-three-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: #07102f;
}

.game-three-stage-shell {
  position: relative;
  width: min(100vw, calc(100dvh * 941 / 1671));
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border-inline: 1px solid rgba(255, 255, 255, 0.22);
  box-shadow: 0 0 48px rgba(5, 14, 62, 0.34);
}

.game-three-stage-shell::before {
  position: absolute;
  inset: 0;
  z-index: 2;
  pointer-events: none;
  content: "";
  background:
    linear-gradient(180deg, rgba(255, 255, 255, 0.03), transparent 24%, transparent 74%, rgba(8, 6, 48, 0.1)),
    repeating-linear-gradient(180deg, rgba(255, 255, 255, 0.024) 0 1px, transparent 1px 5px);
  mix-blend-mode: screen;
}

.game-three-stage-shell::after {
  position: absolute;
  inset: auto 0 0;
  z-index: 2;
  height: 28%;
  pointer-events: none;
  content: "";
  background: linear-gradient(180deg, transparent, rgba(16, 12, 78, 0.28));
}

.game-three-stage {
  position: absolute;
  inset: 0;
  z-index: 1;
  pointer-events: none;
  opacity: 0;
}

.game-three-stage :deep(canvas) {
  display: block;
  width: 100%;
  height: 100%;
}

.game-three-road-layer {
  position: absolute;
  inset: 0;
  z-index: 3;
  pointer-events: none;
  perspective: 900px;
}

.game-three-road-layer::before,
.game-three-road-layer::after {
  position: absolute;
  top: 69.2%;
  bottom: 2.6%;
  z-index: 0;
  width: 1px;
  pointer-events: none;
  content: "";
  background: linear-gradient(180deg, rgba(255, 255, 255, 0.03), rgba(255, 255, 255, 0.18), rgba(255, 255, 255, 0));
  opacity: 0.38;
  transform-origin: top;
}

.game-three-road-layer::before {
  left: 50%;
  transform: rotate(21deg);
}

.game-three-road-layer::after {
  left: 50%;
  transform: rotate(-21deg);
}

.game-three-vanish-glow {
  position: absolute;
  top: 63.5%;
  left: 50%;
  z-index: 0;
  width: 54%;
  height: 22%;
  pointer-events: none;
  background: radial-gradient(ellipse at center, rgba(255, 253, 214, 0.08), rgba(95, 244, 255, 0.04) 42%, transparent 72%);
  filter: blur(2px);
  transform: translate(-50%, -50%);
  mix-blend-mode: screen;
}

.game-three-runner {
  position: absolute;
  z-index: 190;
  height: auto;
  width: auto;
  pointer-events: none;
  transform-origin: 50% 100%;
  filter: drop-shadow(0 3px 0 rgba(28, 13, 72, 0.34)) drop-shadow(0 18px 12px rgba(18, 22, 70, 0.42));
  animation: game-three-runner-bob 0.46s steps(2) infinite;
}

.game-three-road-entity {
  position: absolute;
  pointer-events: none;
  transform: translate(-50%, -100%);
  transform-origin: 50% 100%;
  animation: game-three-entity-arrive 0.18s ease-out both;
}

.game-three-road-entity img {
  position: relative;
  z-index: 2;
  display: block;
  width: 100%;
  height: auto;
  image-rendering: auto;
  filter: drop-shadow(0 3px 0 rgba(34, 13, 71, 0.28)) drop-shadow(0 8px 8px rgba(20, 20, 78, 0.22));
}

.game-three-road-entity--collectible img {
  animation: game-three-collectible-float 1.1s ease-in-out infinite alternate;
  filter: drop-shadow(0 0 7px rgba(255, 249, 185, 0.8)) drop-shadow(0 6px 5px rgba(19, 30, 102, 0.26));
}

.game-three-entity-shadow {
  position: absolute;
  left: 50%;
  bottom: -4px;
  z-index: 1;
  width: 74%;
  height: 16%;
  background: radial-gradient(ellipse at center, rgba(34, 15, 85, var(--shadow-opacity)), transparent 68%);
  transform: translateX(-50%) scaleX(var(--shadow-scale));
}

.game-three-header,
.game-three-hud,
.game-three-footer {
  position: absolute;
  z-index: 5;
}

.game-three-header {
  top: clamp(8px, 1.8dvh, 18px);
  right: clamp(10px, 2.8vw, 24px);
}

.game-three-exit {
  min-width: clamp(46px, 12vw, 76px);
  height: clamp(32px, 7vw, 48px);
  padding: 0 10px;
  color: #ffffff;
  font-size: clamp(12px, 2.8vw, 16px);
  font-weight: 900;
  cursor: pointer;
  background: linear-gradient(180deg, #385dce, #10186e);
  border: 2px solid #e7fbff;
  border-radius: 8px;
  box-shadow: 0 4px 0 #06114e, inset 0 0 0 2px rgba(255, 255, 255, 0.18);
}

.game-three-hud {
  top: clamp(42px, 7dvh, 70px);
  left: clamp(6px, 2vw, 18px);
  right: clamp(56px, 13vw, 96px);
  display: grid;
  grid-template-columns: minmax(0, 1.08fr) minmax(0, 1fr) minmax(56px, 0.55fr);
  gap: clamp(6px, 1.6vw, 12px);
}

.game-three-hud-card {
  display: grid;
  align-items: center;
  min-height: clamp(34px, 8.4vw, 62px);
  padding: 0 clamp(8px, 2.2vw, 22px);
  color: #ffffff;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 4px 0 rgba(4, 7, 48, 0.48));
}

.game-three-hud-card strong {
  overflow: hidden;
  color: #ffdc42;
  font-size: clamp(15px, 4.2vw, 32px);
  font-weight: 950;
  line-height: 1;
  text-align: right;
  text-overflow: ellipsis;
  text-shadow: 0 2px 0 #5b3511;
  white-space: nowrap;
}

.game-three-hud-card--distance strong,
.game-three-hud-card--score strong {
  padding-left: 46%;
}

.game-three-hud-card--life strong {
  padding-left: 58%;
}

.game-three-sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  white-space: nowrap;
  border: 0;
  clip: rect(0, 0, 0, 0);
}

.game-three-footer {
  right: clamp(8px, 2vw, 18px);
  bottom: clamp(10px, 2.4dvh, 22px);
  left: clamp(8px, 2vw, 18px);
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  align-items: center;
  justify-content: center;
  pointer-events: none;
}

.game-three-badge {
  display: flex;
  align-items: center;
  gap: 5px;
  max-width: 42%;
  padding: 5px 8px;
  color: #ffffff;
  background: rgba(6, 15, 58, 0.66);
  border: 1px solid rgba(255, 255, 255, 0.24);
  border-radius: 999px;
  backdrop-filter: blur(4px);
}

.game-three-badge.active {
  background: rgba(17, 107, 223, 0.84);
  box-shadow: 0 0 12px rgba(78, 220, 255, 0.5);
}

.game-three-badge img {
  width: clamp(16px, 4.2vw, 26px);
  height: clamp(16px, 4.2vw, 26px);
}

.game-three-badge span,
.game-three-speed {
  overflow: hidden;
  font-size: clamp(10px, 2.4vw, 16px);
  font-weight: 800;
  text-overflow: ellipsis;
  text-shadow: 0 2px 0 #07306f;
  white-space: nowrap;
}

.game-three-speed {
  padding: 5px 8px;
  color: #fff9c9;
  background: rgba(6, 15, 58, 0.54);
  border-radius: 999px;
}

@media (max-height: 740px) {
  .game-three-hud {
    top: 44px;
  }

  .game-three-footer {
    bottom: 8px;
  }
}

@keyframes game-three-runner-bob {
  from {
    margin-top: 0;
  }

  to {
    margin-top: -2px;
  }
}

@keyframes game-three-entity-arrive {
  from {
    transform: translate(-50%, -100%) scale(0.94);
  }

  to {
    transform: translate(-50%, -100%) scale(1);
  }
}

@keyframes game-three-collectible-float {
  from {
    transform: translateY(0) rotate(-2deg);
  }

  to {
    transform: translateY(-8%) rotate(2deg);
  }
}
</style>
