<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, shallowRef, watch } from 'vue'
import { useRoute } from 'vue-router'

import pageBgmUrl from '@/assets/image/game/sound/bgm-page-happy.mp3'

const GLOBAL_BGM_ENABLED_STORAGE_KEY = 'hpe_global_bgm_enabled'
const WORK_AUDIO_PLAY_EVENT = 'hpe:work-audio-play'

const route = useRoute()
const isPlaying = shallowRef(false)
const isBusy = shallowRef(false)
const shouldAutoPlay = shallowRef(readStoredAutoPlayPreference())
let audio: HTMLAudioElement | null = null

const shouldHideControl = computed(() => route.path.startsWith('/game'))
const shouldPauseForGame = computed(() => route.name === 'game-play')
const buttonLabel = computed(() => (isPlaying.value ? '暂停' : '播放'))

watch(
  () => route.fullPath,
  () => {
    if (shouldPauseForGame.value) {
      pauseAudio()
      removeResumeListeners()
      return
    }

    if (shouldAutoPlay.value) {
      void playAudio()
    }
  },
)

watch(shouldPauseForGame, (shouldPause) => {
  if (shouldPause) {
    pauseAudio()
    removeResumeListeners()
  }
})

onMounted(() => {
  window.addEventListener(WORK_AUDIO_PLAY_EVENT, pauseForWorkAudio)

  if (!shouldPauseForGame.value && shouldAutoPlay.value) {
    void playAudio()
  }
})

function readStoredAutoPlayPreference() {
  if (typeof window === 'undefined') {
    return true
  }

  const storedValue = window.localStorage.getItem(GLOBAL_BGM_ENABLED_STORAGE_KEY)
  return storedValue !== '0'
}

function writeStoredAutoPlayPreference(enabled: boolean) {
  if (typeof window === 'undefined') {
    return
  }

  window.localStorage.setItem(GLOBAL_BGM_ENABLED_STORAGE_KEY, enabled ? '1' : '0')
}

function getAudio() {
  if (audio) {
    return audio
  }

  audio = new Audio(pageBgmUrl)
  audio.loop = true
  audio.volume = 0.38
  audio.preload = 'auto'
  audio.addEventListener('pause', syncPausedState)
  audio.addEventListener('play', syncPlayingState)
  audio.addEventListener('ended', syncPausedState)
  return audio
}

async function toggleAudio() {
  if (isBusy.value || shouldHideControl.value || shouldPauseForGame.value) {
    return
  }

  if (isPlaying.value) {
    shouldAutoPlay.value = false
    writeStoredAutoPlayPreference(false)
    removeResumeListeners()
    pauseAudio()
    return
  }

  shouldAutoPlay.value = true
  writeStoredAutoPlayPreference(true)
  await playAudio()
}

async function playAudio() {
  isBusy.value = true
  try {
    await getAudio().play()
    isPlaying.value = true
    removeResumeListeners()
  } catch {
    isPlaying.value = false
    if (shouldAutoPlay.value) {
      addResumeListeners()
    }
  } finally {
    isBusy.value = false
  }
}

function pauseAudio() {
  if (!audio) {
    isPlaying.value = false
    return
  }

  audio.pause()
  isPlaying.value = false
}

function syncPlayingState() {
  isPlaying.value = true
}

function syncPausedState() {
  isPlaying.value = false
}

function addResumeListeners() {
  window.addEventListener('pointerdown', resumeFromGesture, { once: true, passive: true })
  window.addEventListener('touchstart', resumeFromGesture, { once: true, passive: true })
  window.addEventListener('click', resumeFromGesture, { once: true, passive: true })
}

function removeResumeListeners() {
  window.removeEventListener('pointerdown', resumeFromGesture)
  window.removeEventListener('touchstart', resumeFromGesture)
  window.removeEventListener('click', resumeFromGesture)
}

function resumeFromGesture() {
  if (!shouldAutoPlay.value || shouldPauseForGame.value || isPlaying.value) {
    return
  }

  void playAudio()
}

function pauseForWorkAudio() {
  shouldAutoPlay.value = false
  writeStoredAutoPlayPreference(false)
  removeResumeListeners()
  pauseAudio()
}

onBeforeUnmount(() => {
  removeResumeListeners()
  window.removeEventListener(WORK_AUDIO_PLAY_EVENT, pauseForWorkAudio)

  if (!audio) {
    return
  }

  audio.pause()
  audio.removeEventListener('pause', syncPausedState)
  audio.removeEventListener('play', syncPlayingState)
  audio.removeEventListener('ended', syncPausedState)
  audio = null
})
</script>

<template>
  <button
    v-if="!shouldHideControl"
    class="global-bgm-control"
    type="button"
    :class="{ 'global-bgm-control--playing': isPlaying }"
    :aria-label="`${buttonLabel}背景音乐`"
    :aria-pressed="isPlaying"
    :disabled="isBusy"
    @click="toggleAudio"
  >
    <span class="global-bgm-control__icon" aria-hidden="true">
      <span v-if="isPlaying" class="global-bgm-control__pause" />
      <span v-else class="global-bgm-control__play" />
    </span>
  </button>
</template>

<style scoped>
.global-bgm-control {
  position: fixed;
  top: max(14px, env(safe-area-inset-top));
  right: max(
    14px,
    calc(
      (
        var(--stable-viewport-width, 100vw) -
        min(var(--stable-viewport-width, 100vw), calc(var(--stable-viewport-height, 100dvh) * 941 / 1672), 941px)
      ) / 2 + 14px
    )
  );
  z-index: 10000;
  display: grid;
  place-items: center;
  width: clamp(35px, 8vw, 40px);
  height:clamp(35px, 8vw, 40px);
  padding: 0;
  color: #ffffff;
  line-height: 1;
  cursor: pointer;
  background:
    radial-gradient(circle at 34% 22%, rgba(255, 255, 255, 0.82) 0 13%, transparent 14%),
    linear-gradient(180deg, #fff268 0%, #ffbf2d 46%, #f26a18 100%);
  border: clamp(2px, 0.58vw, 4px) solid #ffffff;
  border-radius: 999px;
  transition:
    filter 160ms ease,
    opacity 160ms ease,
    transform 160ms ease;
  -webkit-tap-highlight-color: transparent;
}

.global-bgm-control::before {
  position: absolute;
  inset: clamp(4px, 1vw, 6px);
  z-index: 0;
  content: "";
  background:
    linear-gradient(180deg, rgba(255, 255, 255, 0.36), transparent 42%),
    rgba(255, 255, 255, 0.08);
  border: clamp(1px, 0.35vw, 2px) solid rgba(255, 255, 255, 0.72);
  border-radius: inherit;
  box-shadow: inset 0 0 0 clamp(1px, 0.35vw, 2px) rgba(43, 93, 221, 0.12);
}

.global-bgm-control--playing {
  background:
    radial-gradient(circle at 34% 22%, rgba(255, 255, 255, 0.82) 0 13%, transparent 14%),
    linear-gradient(180deg, #6eeaff 0%, #268dff 50%, #1748d3 100%);
}

.global-bgm-control__icon {
  position: relative;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 50%;
  height: 50%;
  filter:
    drop-shadow(0 clamp(1px, 0.35vw, 2px) 0 #0f2476)
    drop-shadow(0 clamp(2px, 0.55vw, 3px) 0 rgba(38, 16, 102, 0.38));
}

.global-bgm-control__play {
  width: 0;
  height: 0;
  margin-left: 12%;
  margin-top: -10%;
  border-top: clamp(8px, 2.05vw, 12px) solid transparent;
  border-bottom: clamp(8px, 2.05vw, 12px) solid transparent;
  border-left: clamp(13px, 3.35vw, 20px) solid #ffffff;
}

.global-bgm-control__pause {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: clamp(5px, 1.2vw, 7px);
  width: 72%;
  height: 82%;
}

.global-bgm-control__pause::before,
.global-bgm-control__pause::after {
  content: "";
  background: #ffffff;
  border-radius: 999px;
}

.global-bgm-control:hover {
  filter: brightness(1.06) drop-shadow(0 6px 0 rgba(39, 21, 116, 0.2));
}

.global-bgm-control:active {
  transform: translateY(clamp(2px, 0.7vw, 4px)) scale(0.98);
}

.global-bgm-control:disabled {
  cursor: wait;
  opacity: 0.72;
}

.global-bgm-control:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 3px;
}
</style>
