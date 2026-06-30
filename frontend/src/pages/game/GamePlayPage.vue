<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, shallowRef, useTemplateRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import gameOkBgUrl from '@/assets/image/game/game-ok-bg.png'
import personPaoUrl from '@/assets/image/game/peroson-pao.gif'
import defenUrl from '@/assets/image/game/defen.png'
import juliItemUrl from '@/assets/image/game/juli-itme.png'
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
import bgmUrl from '@/assets/image/game/sound/游戏背景音乐-动感.mp3'
import { useActivityStore } from '@/stores/activity'
import type { GameRecordPayload } from '@/types/game'
import {
  usePixelRunnerGame,
  type PixelRunnerCollectibleKind,
  type PixelRunnerObstacleKind,
} from '@/composables/game/usePixelRunnerGame'

const router = useRouter()
const activityStore = useActivityStore()
const arenaRef = useTemplateRef<HTMLElement>('arena')
const touchStart = shallowRef<{ x: number; y: number } | null>(null)
const isSyncing = shallowRef(false)

const game = usePixelRunnerGame({ stageRef: arenaRef })

const backgroundOffset = computed(() => game.backgroundOffset.value)
const stageStyle = computed(() => ({
  backgroundImage: `url(${gameOkBgUrl})`,
  backgroundPosition: `center ${backgroundOffset.value}px`,
}))

const scoreValue = computed(() => game.score.value)
const distanceValue = computed(() => game.distance.value)
const remainingHits = computed(() => game.collisionsLeft.value)
const shieldSeconds = computed(() => Math.ceil(game.shieldRemaining.value))
const sprintSeconds = computed(() => Math.ceil(game.sprintRemaining.value))
const magnetSeconds = computed(() => Math.ceil(game.magnetRemaining.value))
const speedLabel = computed(() => `${Math.round(game.speedPxPerSecond.value)} m/s`)
const playerVisual = computed(() => ({
  ...game.playerStyle.value,
  backgroundImage: `url(${personPaoUrl})`,
}))
const entities = computed(() => game.entitiesSnapshot.value)
const activeState = computed(() => game.playerState.value)
const reviveCharges = computed(() => game.reviveCharges.value)

let backgroundAudio: HTMLAudioElement | null = null
let finishAudio: HTMLAudioElement | null = null
let scoreAudio: HTMLAudioElement | null = null
let queuedRoute = false

onMounted(() => {
  playBackgroundMusic()
  window.addEventListener('keydown', handleKeydown)
  window.addEventListener('pointerup', handlePointerEnd, { passive: true })
})

onBeforeUnmount(() => {
  stopAudio(backgroundAudio)
  stopAudio(finishAudio)
  stopAudio(scoreAudio)
  window.removeEventListener('keydown', handleKeydown)
  window.removeEventListener('pointerup', handlePointerEnd)
})

watch(
  () => game.lastEvent.value,
  async (event) => {
    if (!event) {
      return
    }

    if (event.type === 'collect') {
      playSound(eatSoundUrl)
      if (event.kind === 'starlight') {
        playSound(scoreSoundUrl)
      }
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

  if (Math.abs(dx) < 20 || Math.abs(dx) < Math.abs(dy)) {
    return
  }

  if (dx > 0) {
    game.moveRight()
  } else {
    game.moveLeft()
  }
}

function handleLaneTap(lane: number) {
  game.moveToLane(lane)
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
    // 结果页保留本机成绩，失败后由结果页兜底重试。
  } finally {
    await nextTick()
    void router.push('/game/result')
  }
}

function getEntityStyle(entity: (typeof entities.value)[number]) {
  return {
    left: `${entity.left}px`,
    top: `${entity.top}px`,
    width: `${entity.width}px`,
    height: `${entity.height}px`,
    backgroundImage: `url(${getEntitySkin(entity.kind === 'collectible' ? entity.collectibleKind : entity.obstacleKind)})`,
    zIndex: `${100 + Math.round(entity.top)}`,
  }
}

function getEntitySkin(kind?: PixelRunnerCollectibleKind | PixelRunnerObstacleKind) {
  switch (kind) {
    case 'starlight':
      return starFragmentUrl
    case 'neonShield':
      return neonShieldUrl
    case 'speedShoes':
      return speedShoesUrl
    case 'reviveBadge':
      return reviveBadgeUrl
    case 'magnetBracelet':
      return magnetBraceletUrl
    case 'oilBarrel':
      return oilBarrelUrl
    case 'bike':
      return bikeUrl
    case 'bollard':
      return bollardUrl
    case 'metalBox':
      return metalBoxUrl
    default:
      return starFragmentUrl
  }
}

function playBackgroundMusic() {
  backgroundAudio = createAudio(bgmUrl, true, 0.48)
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
  <main class="game-play-page" aria-label="像素跑酷" @pointerdown="handlePointerStart">
    <section class="game-play-stage" :style="stageStyle">
      <section ref="arena" class="game-play-arena" aria-label="跑酷赛道">
        <div class="game-play-scanlines" />

        <div
          v-for="entity in entities"
          :key="entity.id"
          class="game-play-entity"
          :class="[
            entity.kind,
            entity.kind === 'collectible' ? `collectible-${entity.collectibleKind}` : `obstacle-${entity.obstacleKind}`,
          ]"
          :style="getEntityStyle(entity)"
        />

        <div
          class="game-play-player"
          :class="{
            'is-shielded': activeState.isShielded,
            'is-sprinting': activeState.isSprinting,
            'has-magnet': activeState.hasMagnet,
          }"
          :style="playerVisual"
        >
          <span class="game-play-player-aura" />
        </div>

        <button
          class="game-play-lane game-play-lane--left"
          type="button"
          aria-label="移动到左侧车道"
          @click="handleLaneTap(0)"
        />
        <button
          class="game-play-lane game-play-lane--center"
          type="button"
          aria-label="移动到中间车道"
          @click="handleLaneTap(1)"
        />
        <button
          class="game-play-lane game-play-lane--right"
          type="button"
          aria-label="移动到右侧车道"
          @click="handleLaneTap(2)"
        />
      </section>

      <header class="game-play-header">
        <button class="game-play-exit" type="button" @click="game.requestManualFinish">结束本局</button>
      </header>

      <section class="game-play-hud" aria-label="游戏状态">
        <div class="game-play-hud-card game-play-hud-card--distance" :style="{ backgroundImage: `url(${juliItemUrl})` }">
          <span class="game-play-sr-only">距离</span>
          <strong>{{ distanceValue }}</strong>
        </div>
        <div class="game-play-hud-card game-play-hud-card--score" :style="{ backgroundImage: `url(${defenUrl})` }">
          <span class="game-play-sr-only">得分</span>
          <strong>{{ scoreValue }}</strong>
        </div>
        <div class="game-play-hud-card game-play-hud-card--life" :style="{ backgroundImage: `url(${shengmingUrl})` }">
          <span class="game-play-sr-only">生命</span>
          <strong>{{ remainingHits }}</strong>
        </div>
      </section>

      <footer class="game-play-footer">
        <div class="game-play-badge" :class="{ active: activeState.isShielded }">
          <img :src="neonShieldUrl" alt="" />
          <span>护盾 {{ shieldSeconds }}s</span>
        </div>
        <div class="game-play-badge" :class="{ active: activeState.isSprinting }">
          <img :src="speedShoesUrl" alt="" />
          <span>冲刺 {{ sprintSeconds }}s</span>
        </div>
        <div class="game-play-badge" :class="{ active: activeState.hasMagnet }">
          <img :src="magnetBraceletUrl" alt="" />
          <span>磁吸 {{ magnetSeconds }}s</span>
        </div>
        <div class="game-play-badge">
          <img :src="reviveBadgeUrl" alt="" />
          <span>续命 {{ reviveCharges }} 次</span>
        </div>
        <div class="game-play-speed">当前速度 {{ speedLabel }}</div>
      </footer>
    </section>
  </main>
</template>

<style scoped>
.game-play-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: #07102f;
}

.game-play-stage {
  position: relative;
  width: min(100vw, 941px);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-repeat: repeat-y;
  background-size: 100% auto;
  image-rendering: auto;
}

.game-play-stage::before {
  position: absolute;
  inset: 0;
  z-index: 2;
  pointer-events: none;
  content: "";
  background:
    linear-gradient(180deg, rgba(3, 5, 31, 0.1), transparent 18%, transparent 76%, rgba(3, 5, 31, 0.2)),
    linear-gradient(90deg, rgba(0, 5, 24, 0.24), transparent 17%, transparent 83%, rgba(0, 5, 24, 0.24));
}

.game-play-arena {
  position: absolute;
  inset: 0;
  z-index: 1;
  overflow: hidden;
}

.game-play-scanlines {
  position: absolute;
  inset: 0;
  pointer-events: none;
  background: repeating-linear-gradient(180deg, rgba(255, 255, 255, 0.05) 0 1px, transparent 1px 5px);
  mix-blend-mode: overlay;
  opacity: 0.34;
}

.game-play-header,
.game-play-hud,
.game-play-footer {
  position: absolute;
  z-index: 5;
}

.game-play-header {
  top: clamp(8px, 1.8dvh, 18px);
  right: clamp(10px, 2.8vw, 24px);
}

.game-play-exit {
  width: clamp(42px, 9vw, 70px);
  height: clamp(42px, 9vw, 70px);
  padding: 0;
  color: transparent;
  font-size: 0;
  cursor: pointer;
  background:
    linear-gradient(90deg, transparent 33%, #eef8ff 33% 41%, transparent 41% 59%, #eef8ff 59% 67%, transparent 67%),
    linear-gradient(180deg, #3965d8 0%, #142a7c 100%);
  border: clamp(2px, 0.5vw, 4px) solid #dff5ff;
  border-radius: 999px;
  box-shadow:
    0 clamp(3px, 0.8vw, 6px) 0 #071450,
    inset 0 0 0 clamp(2px, 0.4vw, 4px) rgba(255, 255, 255, 0.22);
}

.game-play-hud {
  top: clamp(42px, 7dvh, 70px);
  left: clamp(6px, 2vw, 18px);
  right: clamp(54px, 12vw, 96px);
  display: grid;
  grid-template-columns: minmax(0, 1.08fr) minmax(0, 1fr) minmax(58px, 0.55fr);
  gap: clamp(6px, 1.6vw, 12px);
}

.game-play-hud-card {
  display: grid;
  align-items: center;
  min-height: clamp(36px, 9vw, 66px);
  padding: 0 clamp(8px, 2.2vw, 22px);
  color: #ffffff;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 4px 0 rgba(4, 7, 48, 0.48));
}

.game-play-hud-card strong {
  overflow: hidden;
  color: #ffdc42;
  font-size: clamp(15px, 4.4vw, 34px);
  font-weight: 950;
  line-height: 1;
  text-align: right;
  text-overflow: ellipsis;
  text-shadow: 0 2px 0 #5b3511;
  white-space: nowrap;
}

.game-play-hud-card span {
  color: #ffffff;
  font-size: clamp(13px, 3vw, 26px);
  font-weight: 950;
  text-shadow: 0 2px 0 #172058;
}

.game-play-hud-card--distance strong {
  padding-right: 18%;
  padding-left: 36%;
}

.game-play-hud-card--score strong {
  padding-left: 46%;
}

.game-play-hud-card--life strong {
  padding-left: 58%;
}

.game-play-sr-only {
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

.game-play-entity,
.game-play-player {
  position: absolute;
  background-position: center;
  background-repeat: no-repeat;
  background-size: contain;
  transform: translate(-50%, 0);
  pointer-events: none;
  image-rendering: auto;
}

.game-play-entity {
  filter: drop-shadow(0 8px 5px rgba(4, 7, 30, 0.34));
  animation: item-pop 240ms steps(2, end) both;
}

.game-play-entity.collectible {
  filter: drop-shadow(0 0 10px rgba(255, 255, 255, 0.7));
}

.collectible-neonShield {
  filter: drop-shadow(0 0 12px rgba(90, 255, 240, 0.76));
}

.collectible-speedShoes,
.collectible-starlight {
  filter: drop-shadow(0 0 12px rgba(255, 223, 80, 0.76));
}

.collectible-reviveBadge {
  filter: drop-shadow(0 0 12px rgba(255, 132, 180, 0.74));
}

.collectible-magnetBracelet {
  filter: drop-shadow(0 0 12px rgba(113, 215, 255, 0.74));
}

.game-play-entity::after {
  position: absolute;
  bottom: -8%;
  left: 50%;
  width: 64%;
  height: 14%;
  content: "";
  background: rgba(1, 6, 24, 0.26);
  filter: blur(5px);
  border-radius: 50%;
  transform: translateX(-50%);
}

.game-play-player {
  z-index: 600;
  filter: drop-shadow(0 10px 7px rgba(4, 7, 30, 0.44));
  animation: runner-bob 320ms steps(2, end) infinite;
}

.game-play-player::before {
  position: absolute;
  inset: 8%;
  content: "";
  border-radius: 18%;
}

.game-play-player.is-shielded::before {
  box-shadow: 0 0 0 4px rgba(103, 255, 246, 0.72), 0 0 22px rgba(103, 255, 246, 0.5);
}

.game-play-player.is-sprinting::before {
  box-shadow: 0 0 0 4px rgba(255, 220, 92, 0.72), 0 0 24px rgba(255, 220, 92, 0.48);
}

.game-play-player-aura {
  position: absolute;
  inset: -9%;
  display: none;
  border: 3px dashed rgba(255, 255, 255, 0.66);
  border-radius: 22%;
  animation: aura-spin 1.2s linear infinite;
}

.game-play-player.has-magnet .game-play-player-aura {
  display: block;
}

.game-play-lane {
  position: absolute;
  top: 0;
  bottom: 0;
  z-index: 4;
  width: 33.333%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.game-play-lane--left {
  left: 0;
}

.game-play-lane--center {
  left: 33.333%;
}

.game-play-lane--right {
  right: 0;
}

.game-play-footer {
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

.game-play-badge {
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

.game-play-badge.active {
  background: rgba(17, 107, 223, 0.84);
  box-shadow: 0 0 12px rgba(78, 220, 255, 0.5);
}

.game-play-badge img {
  width: clamp(16px, 4.2vw, 26px);
  height: clamp(16px, 4.2vw, 26px);
}

.game-play-badge span,
.game-play-speed {
  overflow: hidden;
  font-size: clamp(10px, 2.4vw, 16px);
  font-weight: 800;
  text-overflow: ellipsis;
  text-shadow: 0 2px 0 #07306f;
  white-space: nowrap;
}

.game-play-speed {
  padding: 5px 8px;
  color: #fff9c9;
  background: rgba(6, 15, 58, 0.54);
  border-radius: 999px;
}

@keyframes item-pop {
  from {
    opacity: 0.4;
    transform: translate(-50%, -6px) scale(0.92);
  }
}

@keyframes aura-spin {
  to {
    transform: rotate(360deg);
  }
}

@keyframes runner-bob {
  50% {
    transform: translate(-50%, 3px);
  }
}

@media (min-aspect-ratio: 3 / 4) {
  .game-play-stage {
    width: min(calc(100dvh * 941 / 1671), 941px);
  }
}

@media (max-height: 740px) {
  .game-play-hud {
    top: 44px;
  }

  .game-play-footer {
    bottom: 8px;
  }
}
</style>
