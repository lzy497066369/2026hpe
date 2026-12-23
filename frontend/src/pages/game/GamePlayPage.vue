<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, shallowRef, useTemplateRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import gameOkBgUrl from '@/assets/image/game/game-ok-bg.png'
import personPaoUrl from '@/assets/image/game/runner-green.gif'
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
import crashSoundUrl from '@/assets/image/game/sound/sfx-collision.mp3'
import eatSoundUrl from '@/assets/image/game/sound/sfx-collect-item.mp3'
import finishSoundUrl from '@/assets/image/game/sound/sfx-game-over.mp3'
import bgmUrl from '@/assets/image/game/sound/bgm-game-dynamic.mp3'
import { useActivityStore } from '@/stores/activity'
import type { GameRecordPayload } from '@/types/game'
import {
  usePixelRunnerGame,
  type PixelRunnerCollectibleKind,
  type PixelRunnerObstacleKind,
} from '@/composables/game/usePixelRunnerGame'
import type { PixelRunnerEvent } from '@/composables/game/usePixelRunnerGame'
import { resolveContinuousHorizontalSwipeStep } from '@/composables/game/runnerSwipe'
import { getCollectibleFeedbackTheme, type GameFeedbackTone } from './gameFeedbackTheme'
import { ACTIVITY_ENDED_MESSAGE, isActivityEnded } from '@/utils/activityDeadline'
import { showAppError } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const arenaRef = useTemplateRef<HTMLElement>('arena')
const touchStart = shallowRef<{ x: number; y: number } | null>(null)
const lastSwipeTriggerAt = shallowRef<number | null>(null)
const isSyncing = shallowRef(false)
const isStageShaking = shallowRef(false)
const isHitFlashVisible = shallowRef(false)
const isPlayerHit = shallowRef(false)
const isPlayerCollecting = shallowRef(false)
const isPlayerBlocking = shallowRef(false)
const isPlayerReviving = shallowRef(false)
const isPlayerDying = shallowRef(false)
const isLifePulsing = shallowRef(false)
const isScorePulsing = shallowRef(false)
const feedbackToast = shallowRef<{ id: number; text: string; tone: GameFeedbackTone | 'warn' } | null>(null)
const floatingScore = shallowRef<{ id: number; text: string; tone: GameFeedbackTone } | null>(null)
const deathOverlay = shallowRef<{ text: string; tone: 'warn'; obstacle?: PixelRunnerObstacleKind } | null>(null)
const impactBurst = shallowRef<{ id: number; x: number; y: number; text: string } | null>(null)
const collectibleEffectTone = shallowRef<GameFeedbackTone | null>(null)
type ImpactCoords = { impactX?: number; impactY?: number }

const SWIPE_INITIAL_TRIGGER_DISTANCE = 32
const SWIPE_REPEAT_TRIGGER_DISTANCE = 44
const SWIPE_REPEAT_COOLDOWN_MS = 120
const SWIPE_AXIS_LOCK_RATIO = 1.25
const RESULT_TRANSITION_DELAY_MS = 2500
const CRASH_ANIMATION_DURATION_MS = 1060

const game = usePixelRunnerGame({ stageRef: arenaRef })

const backgroundOffset = computed(() => game.backgroundOffset.value)
const stageStyle = computed(() => ({
  backgroundImage: `url(${gameOkBgUrl})`,
  backgroundPosition: `center ${backgroundOffset.value}px`,
}))

const scoreValue = computed(() => game.score.value)
const submittedScoreValue = computed(() => scoreValue.value)
const distanceValue = computed(() => game.distance.value)
const remainingHits = computed(() => game.collisionsLeft.value)
const shieldSeconds = computed(() => Math.ceil(game.shieldRemaining.value))
const sprintSeconds = computed(() => Math.ceil(game.sprintRemaining.value))
const magnetSeconds = computed(() => Math.ceil(game.magnetRemaining.value))
const speedLabel = computed(() => `${Math.round(game.speedPxPerSecond.value)} m/s`)
const playerVisual = computed(() => ({
  ...game.playerStyle.value,
  backgroundImage: `url(${personPaoUrl})`,
  '--runner-visual-scale': '0.88',
}))
const floatingScoreStyle = computed(() => ({
  left: game.playerStyle.value.left,
  bottom: `calc(${game.playerStyle.value.bottom} + ${game.playerStyle.value.height} - 12px)`,
}))
const impactBurstStyle = computed(() => {
  if (!impactBurst.value) {
    return undefined
  }

  return {
    left: `${impactBurst.value.x}px`,
    top: `${impactBurst.value.y}px`,
  }
})
const entities = computed(() => game.entitiesSnapshot.value)
const activeState = computed(() => game.playerState.value)
const reviveCharges = computed(() => game.reviveCharges.value)
const deathAnimationClass = computed(() => {
  const obstacle = deathOverlay.value?.obstacle

  if (obstacle === 'bike') {
    return 'is-dying-bike'
  }

  if (obstacle === 'bollard' || obstacle === 'metalBox') {
    return 'is-dying-crush'
  }

  if (obstacle === 'oilBarrel') {
    return 'is-dying-tumble'
  }

  return ''
})
const playerEffectToneClass = computed(() => {
  if (isPlayerBlocking.value || activeState.value.isShielded) {
    return 'tone-blue'
  }

  if (activeState.value.hasMagnet) {
    return 'tone-red'
  }

  if (isPlayerReviving.value) {
    return 'tone-pink'
  }

  if (activeState.value.isSprinting) {
    return 'tone-green'
  }

  if (collectibleEffectTone.value) {
    return `tone-${collectibleEffectTone.value}`
  }

  return null
})

let backgroundAudio: HTMLAudioElement | null = null
let finishAudio: HTMLAudioElement | null = null
let queuedRoute = false
let feedbackIdSeed = 1
const feedbackTimeouts = new Set<number>()

onMounted(() => {
  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    void router.replace('/game')
    return
  }

  playBackgroundMusic()
  window.addEventListener('keydown', handleKeydown)
  window.addEventListener('pointerup', handlePointerEnd, { passive: true })
})

onBeforeUnmount(() => {
  stopAudio(backgroundAudio)
  stopAudio(finishAudio)
  window.removeEventListener('keydown', handleKeydown)
  window.removeEventListener('pointerup', handlePointerEnd)
  feedbackTimeouts.forEach((timeoutId) => {
    window.clearTimeout(timeoutId)
  })
  feedbackTimeouts.clear()
})

watch(
  () => game.lastEvent.value,
  async (event) => {
    if (!event) {
      return
    }

    if (event.type === 'collect') {
      playSound(eatSoundUrl)
      triggerCollectFeedback(event.kind, event.bonus)
      return
    }

    if (event.type === 'hit') {
      playSound(crashSoundUrl)
      triggerHitFeedback(event)
      return
    }

    if (event.type === 'block') {
      playSound(crashSoundUrl)
      triggerBlockFeedback(event)
      return
    }

    if (event.type === 'revive') {
      playSound(crashSoundUrl)
      triggerReviveFeedback(event)
      return
    }

    if (event.type === 'finish') {
      playSound(finishSoundUrl)
      if (event.reason === 'crash') {
        await triggerDeathSequence(event)
        return
      }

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
  if (event.pointerType === 'touch') {
    return
  }

  recordSwipeStart(event.clientX, event.clientY)
}

function handlePointerEnd(event: PointerEvent) {
  if (event.pointerType === 'touch') {
    return
  }

  handleHorizontalSwipeEnd(event.clientX, event.clientY)
}

function handlePointerMove(event: PointerEvent) {
  if (event.pointerType === 'touch') {
    return
  }

  tryMoveBySwipe(event.clientX, event.clientY)
}

function handleTouchStart(event: TouchEvent) {
  const touch = event.changedTouches[0]
  if (!touch) {
    return
  }

  recordSwipeStart(touch.clientX, touch.clientY)
}

function handleTouchEnd(event: TouchEvent) {
  const touch = event.changedTouches[0]
  if (!touch) {
    return
  }

  handleHorizontalSwipeEnd(touch.clientX, touch.clientY)
}

function handleTouchMove(event: TouchEvent) {
  const touch = event.changedTouches[0]
  if (!touch) {
    return
  }

  tryMoveBySwipe(touch.clientX, touch.clientY)
}

function handleTouchCancel() {
  touchStart.value = null
  lastSwipeTriggerAt.value = null
}

function recordSwipeStart(x: number, y: number) {
  touchStart.value = { x, y }
  lastSwipeTriggerAt.value = null
}

function handleHorizontalSwipeEnd(x: number, y: number) {
  tryMoveBySwipe(x, y)
  touchStart.value = null
  lastSwipeTriggerAt.value = null
}

function tryMoveBySwipe(x: number, y: number) {
  const start = touchStart.value
  if (!start) {
    return
  }

  const now = Date.now()
  const direction = resolveContinuousHorizontalSwipeStep(
    start,
    { x, y },
    now,
    {
      initialMinDistance: SWIPE_INITIAL_TRIGGER_DISTANCE,
      repeatMinDistance: SWIPE_REPEAT_TRIGGER_DISTANCE,
      axisLockRatio: SWIPE_AXIS_LOCK_RATIO,
      repeatCooldownMs: SWIPE_REPEAT_COOLDOWN_MS,
      lastTriggerAt: lastSwipeTriggerAt.value,
    },
  )

  if (!direction) {
    return
  }

  touchStart.value = { x, y }
  lastSwipeTriggerAt.value = now

  if (direction === 'right') {
    game.moveRight()
  } else {
    game.moveLeft()
  }
}

function handleLaneTap(lane: number) {
  game.moveToLane(lane)
}

function scheduleFeedbackTimeout(callback: () => void, delay: number) {
  const timeoutId = window.setTimeout(() => {
    feedbackTimeouts.delete(timeoutId)
    callback()
  }, delay)
  feedbackTimeouts.add(timeoutId)
}

async function restartTransient(flag: typeof isStageShaking, duration: number) {
  flag.value = false
  await nextTick()
  flag.value = true
  scheduleFeedbackTimeout(() => {
    flag.value = false
  }, duration)
}

async function restartToneTransient(duration: number, tone: GameFeedbackTone) {
  collectibleEffectTone.value = null
  await nextTick()
  collectibleEffectTone.value = tone
  scheduleFeedbackTimeout(() => {
    collectibleEffectTone.value = null
  }, duration)
}

function showToast(text: string, tone: GameFeedbackTone | 'warn', duration = 920) {
  const id = feedbackIdSeed++
  feedbackToast.value = { id, text, tone }
  scheduleFeedbackTimeout(() => {
    if (feedbackToast.value?.id === id) {
      feedbackToast.value = null
    }
  }, duration)
}

function showFloatingScore(text: string, tone: GameFeedbackTone, duration = 760) {
  const id = feedbackIdSeed++
  floatingScore.value = { id, text, tone }
  scheduleFeedbackTimeout(() => {
    if (floatingScore.value?.id === id) {
      floatingScore.value = null
    }
  }, duration)
}

function showImpactBurst(event: ImpactCoords, duration = 340) {
  const impactX = event.impactX
  const impactY = event.impactY
  if (typeof impactX !== 'number' || typeof impactY !== 'number') {
    return
  }

  const id = feedbackIdSeed++
  impactBurst.value = { id, x: impactX, y: impactY, text: '💥' }
  scheduleFeedbackTimeout(() => {
    if (impactBurst.value?.id === id) {
      impactBurst.value = null
    }
  }, duration)
}

function triggerCollectFeedback(kind: PixelRunnerCollectibleKind, bonus: number) {
  const theme = getCollectibleFeedbackTheme(kind)
  void restartTransient(isPlayerCollecting, 320)
  void restartTransient(isScorePulsing, 320)
  void restartToneTransient(320, theme.tone)
  showToast(theme.toastText, theme.tone)
  showFloatingScore(`+${bonus}`, theme.tone)
}

function triggerHitFeedback(event: Extract<PixelRunnerEvent, { type: 'hit' }>) {
  void restartTransient(isPlayerHit, 360)
  void restartTransient(isStageShaking, 260)
  void restartTransient(isHitFlashVisible, 220)
  void restartTransient(isLifePulsing, 360)
  showImpactBurst(event)
  showToast(`撞到障碍，生命 -1`, 'warn')
  if (event.hits > 0) {
    showFloatingScore(`剩余 ${Math.max(3 - event.hits, 0)} 次`, 'pink')
  }
}

function triggerBlockFeedback(event: Extract<PixelRunnerEvent, { type: 'block' }>) {
  void restartTransient(isPlayerBlocking, 360)
  void restartTransient(isStageShaking, 220)
  void restartTransient(isScorePulsing, 320)
  showImpactBurst(event)
  showToast('护盾抵挡成功', 'blue')
  showFloatingScore(`+${event.bonus}`, 'blue')
}

function triggerReviveFeedback(event: Extract<PixelRunnerEvent, { type: 'revive' }>) {
  void restartTransient(isPlayerReviving, 520)
  void restartTransient(isStageShaking, 240)
  void restartTransient(isLifePulsing, 420)
  showImpactBurst(event)
  showToast('自动续命触发', 'pink')
  showFloatingScore(`续命 ${event.chargesLeft}`, 'pink')
}

async function triggerDeathSequence(event: Extract<PixelRunnerEvent, { type: 'finish' }>) {
  const obstacle = event.obstacle
  isPlayerDying.value = false
  deathOverlay.value = null
  await nextTick()

  void restartTransient(isHitFlashVisible, 320)
  void restartTransient(isLifePulsing, 520)
  void restartTransient(isStageShaking, obstacle === 'bike' ? 520 : 460)

  isPlayerHit.value = false
  isPlayerBlocking.value = false
  isPlayerCollecting.value = false
  isPlayerReviving.value = false
  isPlayerDying.value = true
  showImpactBurst(event, 420)
  deathOverlay.value = { text: '游戏结束', tone: 'warn', obstacle }

  await wait(Math.max(RESULT_TRANSITION_DELAY_MS - CRASH_ANIMATION_DURATION_MS, 0))
  await endAndSync()
}

function wait(duration: number) {
  return new Promise<void>((resolve) => {
    scheduleFeedbackTimeout(resolve, duration)
  })
}

async function endAndSync() {
  if (queuedRoute || isSyncing.value) {
    return
  }

  queuedRoute = true
  isSyncing.value = true

  const payload: GameRecordPayload = {
    distance: distanceValue.value,
    score: submittedScoreValue.value,
    duration: Math.max(game.elapsedSeconds.value, 1),
  }

  activityStore.completeGameRound(payload)

  try {
    await activityStore.syncGameRecord(payload)
  } catch {
    // 结果页保留本机成绩，失败后由结果页兜底重试。
  } finally {
    await wait(RESULT_TRANSITION_DELAY_MS)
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
  <main
    class="game-play-page"
    aria-label="像素跑酷"
    @pointerdown="handlePointerStart"
    @pointermove="handlePointerMove"
    @touchstart.passive="handleTouchStart"
    @touchmove.passive="handleTouchMove"
    @touchend.passive="handleTouchEnd"
    @touchcancel.passive="handleTouchCancel"
  >
    <section class="game-play-stage" :class="{ 'is-shaking': isStageShaking }" :style="stageStyle">
      <section ref="arena" class="game-play-arena" aria-label="跑酷赛道">
        <div class="game-play-scanlines" />
        <div class="game-play-hit-flash" :class="{ active: isHitFlashVisible }" />

        <div
          v-if="feedbackToast"
          :key="feedbackToast.id"
          class="game-play-feedback-toast"
          :class="`is-${feedbackToast.tone}`"
        >
          {{ feedbackToast.text }}
        </div>

        <div
          v-if="floatingScore"
          :key="floatingScore.id"
          class="game-play-floating-score"
          :class="`is-${floatingScore.tone}`"
          :style="floatingScoreStyle"
        >
          {{ floatingScore.text }}
        </div>

        <div
          v-if="impactBurst && impactBurstStyle"
          :key="impactBurst.id"
          class="game-play-impact-burst"
          :style="impactBurstStyle"
        >
          {{ impactBurst.text }}
        </div>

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
            'is-hit': isPlayerHit,
            'is-collecting': isPlayerCollecting,
            'is-blocking': isPlayerBlocking,
            'is-reviving': isPlayerReviving,
            'is-dying': isPlayerDying,
            [deathAnimationClass]: Boolean(deathAnimationClass),
            [playerEffectToneClass ?? '']: Boolean(playerEffectToneClass),
          }"
          :style="playerVisual"
        >
          <span class="game-play-player-aura" />
        </div>

        <div v-if="deathOverlay" class="game-play-death-overlay" :class="`is-${deathOverlay.tone}`">
          <div class="game-play-death-overlay__title">游戏结束</div>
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
        <!-- <button class="game-play-exit" type="button" @click="game.requestManualFinish">结束本局</button> -->
      </header>

      <section class="game-play-hud" aria-label="游戏状态">
        <div class="game-play-hud-card game-play-hud-card--distance" :style="{ backgroundImage: `url(${juliItemUrl})` }">
          <span class="game-play-sr-only">距离</span>
          <strong>{{ distanceValue }}</strong>
        </div>
        <div
          class="game-play-hud-card game-play-hud-card--score"
          :class="{ 'is-pulsing': isScorePulsing }"
          :style="{ backgroundImage: `url(${defenUrl})` }"
        >
          <span class="game-play-sr-only">得分</span>
          <strong>{{ scoreValue }}</strong>
        </div>
        <div
          class="game-play-hud-card game-play-hud-card--life"
          :class="{ 'is-pulsing': isLifePulsing }"
          :style="{ backgroundImage: `url(${shengmingUrl})` }"
        >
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
  touch-action: none;
  user-select: none;
  -webkit-user-select: none;
}

.game-play-stage {
  position: relative;
  width: min(100vw, calc(100dvh * 941 / 1672), 941px);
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
  z-index: 1;
  pointer-events: none;
  background: repeating-linear-gradient(180deg, rgba(255, 255, 255, 0.05) 0 1px, transparent 1px 5px);
  mix-blend-mode: overlay;
  opacity: 0.34;
}

.game-play-hit-flash {
  position: absolute;
  inset: 0;
  z-index: 3;
  pointer-events: none;
  opacity: 0;
  background:
    radial-gradient(circle at center, rgba(255, 120, 120, 0.16), transparent 42%),
    linear-gradient(180deg, rgba(255, 74, 74, 0.16), rgba(255, 74, 74, 0.04));
}

.game-play-hit-flash.active {
  animation: hit-flash 220ms ease-out both;
}

.game-play-feedback-toast {
  position: absolute;
  top: clamp(108px, 16dvh, 154px);
  left: 50%;
  z-index: 7;
  min-width: min(56vw, 280px);
  max-width: min(72vw, 360px);
  padding: 8px 16px;
  color: #ffffff;
  font-size: clamp(14px, 2.2dvh, 24px);
  font-weight: 950;
  line-height: 1;
  text-align: center;
  letter-spacing: 0;
  white-space: nowrap;
  border: 2px solid rgba(255, 255, 255, 0.52);
  border-radius: 999px;
  box-shadow: 0 8px 0 rgba(9, 17, 61, 0.34);
  transform: translateX(-50%);
  animation: toast-pop 920ms ease-out both;
}

.game-play-feedback-toast.is-warn {
  background: rgba(228, 76, 76, 0.92);
}

.game-play-feedback-toast.is-yellow,
.game-play-feedback-toast.is-green,
.game-play-feedback-toast.is-blue,
.game-play-feedback-toast.is-red,
.game-play-feedback-toast.is-pink {
  border-color: rgba(255, 255, 255, 0.76);
}

.game-play-feedback-toast.is-yellow {
  color: #5b3d00;
  background: rgba(255, 216, 78, 0.94);
  box-shadow:
    0 8px 0 rgba(112, 75, 0, 0.32),
    0 0 16px rgba(255, 216, 78, 0.38);
}

.game-play-feedback-toast.is-green {
  color: #103724;
  background: rgba(120, 244, 170, 0.94);
  box-shadow:
    0 8px 0 rgba(6, 62, 32, 0.3),
    0 0 16px rgba(120, 244, 170, 0.36);
}

.game-play-feedback-toast.is-blue {
  background: rgba(20, 117, 255, 0.88);
  box-shadow:
    0 8px 0 rgba(10, 42, 110, 0.34),
    0 0 16px rgba(20, 117, 255, 0.32);
}

.game-play-feedback-toast.is-red {
  background: rgba(255, 92, 92, 0.92);
  box-shadow:
    0 8px 0 rgba(112, 22, 22, 0.34),
    0 0 16px rgba(255, 92, 92, 0.32);
}

.game-play-feedback-toast.is-pink {
  color: #4e1732;
  background: rgba(255, 158, 208, 0.92);
  box-shadow:
    0 8px 0 rgba(116, 35, 71, 0.3),
    0 0 16px rgba(255, 158, 208, 0.32);
}

.game-play-floating-score {
  position: absolute;
  z-index: 7;
  font-size: clamp(18px, 3.2dvh, 34px);
  font-weight: 950;
  line-height: 1;
  text-shadow:
    0 2px 0 rgba(4, 7, 48, 0.7),
    0 0 12px rgba(255, 255, 255, 0.5);
  transform: translate(-50%, 0);
  animation: floating-score-rise 760ms ease-out both;
}

.game-play-floating-score.is-yellow {
  color: #ffd84e;
}

.game-play-floating-score.is-pink {
  color: #ff9ed0;
}

.game-play-floating-score.is-blue {
  color: #7cf3ff;
}

.game-play-floating-score.is-green {
  color: #77f7a7;
  text-shadow:
    0 2px 0 rgba(6, 59, 33, 0.82),
    0 0 14px rgba(119, 247, 167, 0.6);
}

.game-play-floating-score.is-red {
  color: #ff7d7d;
  text-shadow:
    0 2px 0 rgba(96, 16, 16, 0.82),
    0 0 14px rgba(255, 125, 125, 0.62);
}

.game-play-impact-burst {
  position: absolute;
  z-index: 7;
  color: #fff4d8;
  font-size: clamp(22px, 4.2dvh, 46px);
  font-weight: 950;
  line-height: 1;
  text-shadow:
    0 2px 0 rgba(91, 24, 12, 0.78),
    0 0 16px rgba(255, 132, 92, 0.52);
  transform: translate(-50%, -50%);
  pointer-events: none;
  animation: impact-burst-pop 340ms ease-out both;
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
  left: 7vw;
  right: 7vw;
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
  font-size: clamp(15px, 2dvh, 34px);
  font-weight: 950;
  line-height: 1;
  text-align: right;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.game-play-hud-card.is-pulsing {
  animation: hud-card-pop 320ms ease-out;
}

.game-play-hud-card span {
  color: #ffffff;
  font-size: clamp(13px, 2dvh, 26px);
  font-weight: 950;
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
  transform: translate(-50%, 0) scale(var(--runner-visual-scale, 1));
  transform-origin: center bottom;
  animation: runner-bob 320ms steps(2, end) infinite;
}

.game-play-player::before {
  position: absolute;
  inset: 8%;
  content: "";
  border-radius: 18%;
}

.game-play-player::after {
  position: absolute;
  inset: -10%;
  content: "";
  border-radius: 24%;
  opacity: 0;
  pointer-events: none;
}

.game-play-player.tone-yellow::before {
  box-shadow: 0 0 0 4px rgba(255, 220, 92, 0.72), 0 0 24px rgba(255, 220, 92, 0.48);
}

.game-play-player.tone-green::before {
  box-shadow: 0 0 0 4px rgba(119, 247, 167, 0.72), 0 0 24px rgba(119, 247, 167, 0.48);
}

.game-play-player.tone-blue::before {
  box-shadow: 0 0 0 4px rgba(103, 255, 246, 0.72), 0 0 22px rgba(103, 255, 246, 0.5);
}

.game-play-player.tone-red::before {
  box-shadow: 0 0 0 4px rgba(255, 110, 110, 0.72), 0 0 24px rgba(255, 110, 110, 0.48);
}

.game-play-player.tone-pink::before {
  box-shadow: 0 0 0 4px rgba(255, 158, 208, 0.72), 0 0 24px rgba(255, 158, 208, 0.48);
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

.game-play-player.tone-red .game-play-player-aura {
  border-color: rgba(255, 125, 125, 0.82);
}

.game-play-player.is-dying {
  filter:
    drop-shadow(0 16px 12px rgba(4, 7, 30, 0.52))
    saturate(0.92);
}

.game-play-player.is-hit {
  animation:
    runner-bob 320ms steps(2, end) infinite,
    runner-hit-shake 360ms ease-out;
}

.game-play-player.is-hit::after {
  background: radial-gradient(circle at center, rgba(255, 107, 107, 0.72), transparent 68%);
  animation: player-impact-pulse 360ms ease-out;
}

.game-play-player.is-collecting.tone-yellow::after {
  background: radial-gradient(circle at center, rgba(255, 224, 84, 0.8), transparent 68%);
  animation: player-collect-pulse 320ms ease-out;
}

.game-play-player.is-collecting.tone-green::after {
  background: radial-gradient(circle at center, rgba(119, 247, 167, 0.82), transparent 68%);
  animation: player-collect-pulse 320ms ease-out;
}

.game-play-player.is-collecting.tone-blue::after {
  background: radial-gradient(circle at center, rgba(124, 243, 255, 0.82), transparent 68%);
  animation: player-collect-pulse 320ms ease-out;
}

.game-play-player.is-collecting.tone-red::after {
  background: radial-gradient(circle at center, rgba(255, 125, 125, 0.82), transparent 68%);
  animation: player-collect-pulse 320ms ease-out;
}

.game-play-player.is-blocking::after {
  background: radial-gradient(circle at center, rgba(106, 255, 246, 0.82), transparent 70%);
  animation: player-block-pulse 360ms ease-out;
}

.game-play-player.is-reviving::after {
  background: radial-gradient(circle at center, rgba(255, 158, 208, 0.86), transparent 68%);
  animation: player-revive-pulse 520ms ease-out;
}

.game-play-player.is-dying::after {
  opacity: 1;
  background: radial-gradient(circle at center, rgba(255, 97, 97, 0.9), transparent 72%);
}

.game-play-player.is-dying-bike {
  animation: player-death-bike 860ms cubic-bezier(0.18, 0.68, 0.22, 1) both;
}

.game-play-player.is-dying-bike::after {
  animation: player-death-wave 860ms ease-out both;
}

.game-play-player.is-dying-crush {
  animation: player-death-crush 860ms cubic-bezier(0.12, 0.66, 0.18, 1) both;
}

.game-play-player.is-dying-crush::after {
  animation: player-death-wave 860ms ease-out both;
}

.game-play-player.is-dying-tumble {
  animation: player-death-tumble 860ms cubic-bezier(0.18, 0.72, 0.2, 1) both;
}

.game-play-player.is-dying-tumble::after {
  animation: player-death-wave 860ms ease-out both;
}

.game-play-death-overlay {
  position: absolute;
  inset: 0;
  z-index: 8;
  display: grid;
  place-content: center;
  justify-items: center;
  gap: 12px;
  padding: 0 32px;
  text-align: center;
  pointer-events: none;
  background:
    radial-gradient(circle at center, rgba(255, 110, 110, 0.18), transparent 44%),
    linear-gradient(180deg, rgba(0, 0, 0, 0.08), rgba(0, 0, 0, 0.34));
  animation: death-overlay-in 960ms ease-out both;
}

.game-play-death-overlay__title {
  color: #fff3d4;
  font-size: clamp(28px, 4.4dvh, 52px);
  font-weight: 950;
  line-height: 1;
  text-shadow:
    0 4px 0 rgba(70, 16, 16, 0.42),
    0 0 18px rgba(255, 120, 120, 0.4);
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
  font-size: clamp(10px, 1.9dvh, 16px);
  font-weight: 800;
  text-overflow: ellipsis;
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

@keyframes hit-flash {
  0% {
    opacity: 0;
  }

  25% {
    opacity: 1;
  }

  100% {
    opacity: 0;
  }
}

@keyframes toast-pop {
  0% {
    opacity: 0;
    transform: translateX(-50%) translateY(-10px) scale(0.92);
  }

  18%,
  78% {
    opacity: 1;
    transform: translateX(-50%) translateY(0) scale(1);
  }

  100% {
    opacity: 0;
    transform: translateX(-50%) translateY(-16px) scale(0.96);
  }
}

@keyframes floating-score-rise {
  0% {
    opacity: 0;
    transform: translate(-50%, 10px) scale(0.86);
  }

  20% {
    opacity: 1;
    transform: translate(-50%, 0) scale(1);
  }

  100% {
    opacity: 0;
    transform: translate(-50%, -48px) scale(1.04);
  }
}

@keyframes impact-burst-pop {
  0% {
    opacity: 0;
    transform: translate(-50%, -50%) scale(0.56) rotate(-12deg);
  }

  35% {
    opacity: 1;
    transform: translate(-50%, -50%) scale(1.08) rotate(4deg);
  }

  100% {
    opacity: 0;
    transform: translate(-50%, -62%) scale(1.18) rotate(8deg);
  }
}

@keyframes aura-spin {
  to {
    transform: rotate(360deg);
  }
}

@keyframes hud-card-pop {
  40% {
    transform: scale(1.06);
    filter: brightness(1.14) drop-shadow(0 6px 0 rgba(4, 7, 48, 0.48));
  }
}

@keyframes runner-bob {
  50% {
    transform: translate(-50%, 3px) scale(var(--runner-visual-scale, 1));
  }
}

@keyframes runner-hit-shake {
  20% {
    transform: translate(calc(-50% - 4px), 0) scale(var(--runner-visual-scale, 1));
  }

  40% {
    transform: translate(calc(-50% + 3px), -1px) scale(var(--runner-visual-scale, 1));
  }

  60% {
    transform: translate(calc(-50% - 2px), 2px) scale(var(--runner-visual-scale, 1));
  }

  80% {
    transform: translate(calc(-50% + 2px), 0) scale(var(--runner-visual-scale, 1));
  }
}

@keyframes player-impact-pulse {
  0% {
    opacity: 0;
    transform: scale(0.72);
  }

  28% {
    opacity: 0.95;
  }

  100% {
    opacity: 0;
    transform: scale(1.22);
  }
}

@keyframes player-collect-pulse {
  0% {
    opacity: 0;
    transform: scale(0.78);
  }

  30% {
    opacity: 0.85;
  }

  100% {
    opacity: 0;
    transform: scale(1.16);
  }
}

@keyframes player-block-pulse {
  0% {
    opacity: 0;
    transform: scale(0.82);
  }

  24% {
    opacity: 0.95;
  }

  100% {
    opacity: 0;
    transform: scale(1.18);
  }
}

@keyframes player-revive-pulse {
  0% {
    opacity: 0;
    transform: scale(0.74);
  }

  30% {
    opacity: 1;
  }

  100% {
    opacity: 0;
    transform: scale(1.26);
  }
}

@keyframes stage-shake {
  15% {
    transform: translateX(-6px);
  }

  30% {
    transform: translateX(6px);
  }

  45% {
    transform: translateX(-5px);
  }

  60% {
    transform: translateX(5px);
  }

  78% {
    transform: translateX(-2px);
  }

  100% {
    transform: translateX(0);
  }
}

.game-play-stage.is-shaking {
  animation: stage-shake 360ms ease-out;
}

@keyframes player-death-bike {
  0% {
    opacity: 1;
    transform: translate(-50%, 0) scale(var(--runner-visual-scale, 1)) rotate(0deg);
  }

  20% {
    transform: translate(calc(-50% + 22px), -34px) scale(calc(var(--runner-visual-scale, 1) * 1.06)) rotate(24deg);
  }

  46% {
    transform: translate(calc(-50% + 58px), -74px) scale(calc(var(--runner-visual-scale, 1) * 1)) rotate(82deg);
  }

  72% {
    transform: translate(calc(-50% + 86px), -28px) scale(calc(var(--runner-visual-scale, 1) * 0.9)) rotate(138deg);
  }

  100% {
    opacity: 0;
    transform: translate(calc(-50% + 118px), 56px) scale(calc(var(--runner-visual-scale, 1) * 0.72)) rotate(196deg);
  }
}

@keyframes player-death-crush {
  0% {
    opacity: 1;
    transform: translate(-50%, 0) scale(var(--runner-visual-scale, 1));
  }

  12% {
    transform: translate(-50%, 12px) scale(calc(var(--runner-visual-scale, 1) * 1.04), calc(var(--runner-visual-scale, 1) * 0.84));
  }

  32% {
    transform: translate(-50%, 26px) scale(calc(var(--runner-visual-scale, 1) * 1.12), calc(var(--runner-visual-scale, 1) * 0.56));
  }

  56% {
    opacity: 1;
    transform: translate(-50%, 28px) scale(calc(var(--runner-visual-scale, 1) * 1.14), calc(var(--runner-visual-scale, 1) * 0.5));
  }

  100% {
    opacity: 0;
    transform: translate(-50%, 58px) scale(calc(var(--runner-visual-scale, 1) * 0.88), calc(var(--runner-visual-scale, 1) * 0.32));
  }
}

@keyframes player-death-tumble {
  0% {
    opacity: 1;
    transform: translate(-50%, 0) scale(var(--runner-visual-scale, 1)) rotate(0deg);
  }

  28% {
    transform: translate(calc(-50% - 8px), -10px) scale(calc(var(--runner-visual-scale, 1) * 1.02)) rotate(-26deg);
  }

  62% {
    transform: translate(calc(-50% - 12px), 20px) scale(calc(var(--runner-visual-scale, 1) * 0.92)) rotate(-74deg);
  }

  100% {
    opacity: 0;
    transform: translate(calc(-50% - 4px), 48px) scale(calc(var(--runner-visual-scale, 1) * 0.8)) rotate(-118deg);
  }
}

@keyframes player-death-wave {
  0% {
    opacity: 0;
    transform: scale(0.72);
  }

  24% {
    opacity: 1;
  }

  100% {
    opacity: 0;
    transform: scale(1.34);
  }
}

@keyframes death-overlay-in {
  0% {
    opacity: 0;
  }

  22% {
    opacity: 1;
  }

  100% {
    opacity: 1;
  }
}

.game-play-stage.is-shaking {
  animation: stage-shake 360ms ease-out;
}

@media (min-aspect-ratio: 3 / 4) {
  .game-play-stage {
    width: min(calc(100dvh * 941 / 1672), 941px);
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
