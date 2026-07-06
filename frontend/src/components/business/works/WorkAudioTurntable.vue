<script setup lang="ts">
import { computed, shallowRef, useTemplateRef, watch } from 'vue'

interface Props {
  src: string
  label?: string
  size?: 'normal' | 'compact'
  interactive?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  label: '音频作品',
  size: 'normal',
  interactive: true,
})

const audioRef = useTemplateRef<HTMLAudioElement>('audio')
const isPlaying = shallowRef(false)
const audioToggleLabel = computed(() => (isPlaying.value ? '暂停音频' : '播放音频'))
const WORK_AUDIO_PLAY_EVENT = 'hpe:work-audio-play'

watch(
  () => props.src,
  () => {
    const audio = audioRef.value
    if (audio) {
      audio.pause()
      audio.currentTime = 0
    }
    isPlaying.value = false
  }
)

async function toggleAudio() {
  if (!props.interactive) {
    return
  }

  const audio = audioRef.value
  if (!audio) {
    return
  }

  if (!audio.paused) {
    audio.pause()
    return
  }

  try {
    await audio.play()
  } catch {
    isPlaying.value = false
  }
}

function markAudioPlaying() {
  isPlaying.value = true
  window.dispatchEvent(new CustomEvent(WORK_AUDIO_PLAY_EVENT))
}

function markAudioPaused() {
  isPlaying.value = false
}
</script>

<template>
  <div
    class="work-audio-turntable"
    :class="{
      'work-audio-turntable--playing': isPlaying,
      'work-audio-turntable--compact': size === 'compact',
      'work-audio-turntable--readonly': !interactive,
    }"
  >
    <div class="work-audio-turntable__disc" aria-hidden="true">
      <span class="work-audio-turntable__disc-light work-audio-turntable__disc-light--top" />
      <span class="work-audio-turntable__disc-light work-audio-turntable__disc-light--bottom" />
      <span class="work-audio-turntable__disc-core" />
    </div>

    <div class="work-audio-turntable__arm" aria-hidden="true">
      <span class="work-audio-turntable__arm-head" />
      <span class="work-audio-turntable__arm-bar" />
      <span class="work-audio-turntable__arm-elbow" />
      <span class="work-audio-turntable__arm-needle" />
    </div>

    <button
      v-if="interactive"
      class="work-audio-turntable__button"
      type="button"
      :aria-label="audioToggleLabel"
      @click.stop="toggleAudio"
    >
      <span v-if="!isPlaying" class="work-audio-turntable__play" aria-hidden="true" />
      <span v-else class="work-audio-turntable__pause" aria-hidden="true" />
    </button>

    <span class="work-audio-turntable__label">{{ label }}</span>
    <audio
      v-if="interactive"
      ref="audio"
      class="work-audio-turntable__audio"
      :src="src"
      preload="metadata"
      @play="markAudioPlaying"
      @pause="markAudioPaused"
      @ended="markAudioPaused"
    />
  </div>
</template>

<style scoped>
.work-audio-turntable {
  position: relative;
  width: 100%;
  height: 100%;
  min-height: 0;
  overflow: hidden;
  color: #ffffff;
  background:
    linear-gradient(180deg, rgba(0, 117, 255, 0.22), rgba(0, 44, 170, 0.52)),
    repeating-linear-gradient(0deg, rgba(255, 255, 255, 0.035) 0 2px, transparent 2px 8px),
    repeating-linear-gradient(90deg, rgba(255, 255, 255, 0.03) 0 2px, transparent 2px 8px),
    #0049d9;
}

.work-audio-turntable::before,
.work-audio-turntable::after {
  position: absolute;
  width: 8%;
  aspect-ratio: 1;
  content: "";
  border-color: #47f8ff;
  border-style: solid;
  filter: drop-shadow(0 0 5px rgba(71, 248, 255, 0.75));
}

.work-audio-turntable::before {
  top: 7%;
  left: 5%;
  border-width: clamp(2px, 0.7vw, 4px) 0 0 clamp(2px, 0.7vw, 4px);
}

.work-audio-turntable::after {
  right: 5%;
  bottom: 7%;
  border-width: 0 clamp(2px, 0.7vw, 4px) clamp(2px, 0.7vw, 4px) 0;
}

.work-audio-turntable__disc {
  position: absolute;
  top: 50%;
  left: 43%;
  width: min(46%, 260px);
  aspect-ratio: 1;
  border-radius: 50%;
  background:
    radial-gradient(circle at 50% 50%, #eafcff 0 1.6%, transparent 1.8%),
    radial-gradient(circle at 50% 50%, #352b36 0 18%, transparent 18.6%),
    repeating-radial-gradient(circle at 50% 50%, #15121b 0 2px, #2b2530 2px 4px, #0d0b12 4px 6px),
    #100e15;
  box-shadow:
    inset 0 0 0 clamp(5px, 1.4vw, 10px) rgba(0, 0, 0, 0.52),
    inset 0 0 clamp(24px, 6vw, 52px) rgba(255, 255, 255, 0.08),
    0 clamp(8px, 2vw, 18px) clamp(18px, 4vw, 38px) rgba(0, 15, 80, 0.45);
  transform: translate(-50%, -50%);
}

.work-audio-turntable--playing .work-audio-turntable__disc {
  animation: work-audio-disc-spin 1.8s linear infinite;
}

.work-audio-turntable__disc-light {
  position: absolute;
  left: 20%;
  width: 46%;
  height: 15%;
  border-radius: 50%;
  background: linear-gradient(90deg, transparent, rgba(255, 221, 225, 0.34), transparent);
  transform: rotate(-22deg);
}

.work-audio-turntable__disc-light--top {
  top: 22%;
}

.work-audio-turntable__disc-light--bottom {
  bottom: 20%;
}

.work-audio-turntable__disc-core {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 30%;
  aspect-ratio: 1;
  border-radius: 50%;
  background: #302936;
  transform: translate(-50%, -50%);
}

.work-audio-turntable__arm {
  position: absolute;
  top: 13%;
  right: 17%;
  width: 26%;
  height: 62%;
  transform-origin: 19% 12%;
  transition: transform 420ms ease;
}

.work-audio-turntable--playing .work-audio-turntable__arm {
  transform: rotate(20deg);
}

.work-audio-turntable__arm-head {
  position: absolute;
  top: 0;
  left: 0;
  width: 24%;
  aspect-ratio: 1;
  border-radius: 50%;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.75), rgba(38, 45, 68, 0.42)),
    #bfc6d2;
  border: clamp(1px, 0.3vw, 2px) solid rgba(13, 20, 58, 0.78);
  box-shadow: 0 3px 0 rgba(7, 25, 98, 0.42);
}

.work-audio-turntable__arm-bar,
.work-audio-turntable__arm-elbow {
  position: absolute;
  width: 6%;
  background: linear-gradient(90deg, #27365c, #7b8799, #1d2a49);
  border-radius: 999px;
  box-shadow: 0 2px 0 rgba(0, 12, 54, 0.5);
}

.work-audio-turntable__arm-bar {
  top: 13%;
  left: 16%;
  height: 55%;
  transform: rotate(-18deg);
  transform-origin: top center;
}

.work-audio-turntable__arm-elbow {
  top: 52%;
  left: 39%;
  height: 34%;
  transform: rotate(29deg);
  transform-origin: top center;
}

.work-audio-turntable__arm-needle {
  position: absolute;
  right: 23%;
  bottom: 7%;
  width: 14%;
  aspect-ratio: 1;
  background: linear-gradient(135deg, #ffffff, #9aa5ba);
  border: clamp(1px, 0.3vw, 2px) solid rgba(13, 20, 58, 0.72);
  transform: rotate(26deg);
}

.work-audio-turntable__button {
  position: absolute;
  right: 7%;
  bottom: 23%;
  display: grid;
  place-items: center;
  width: clamp(34px, 10%, 58px);
  aspect-ratio: 1;
  padding: 0;
  cursor: pointer;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.3), rgba(60, 105, 255, 0.12)),
    #10237d;
  border: clamp(2px, 0.55vw, 4px) solid #ffffff;
  border-radius: 32%;
  box-shadow:
    0 0 0 clamp(2px, 0.45vw, 4px) #283bb0,
    0 4px 0 rgba(0, 14, 80, 0.62);
}

.work-audio-turntable__button:active {
  transform: translateY(2px);
  box-shadow:
    0 0 0 clamp(2px, 0.45vw, 4px) #283bb0,
    0 2px 0 rgba(0, 14, 80, 0.62);
}

.work-audio-turntable__play {
  width: 0;
  height: 0;
  border-top: clamp(7px, 2vw, 12px) solid transparent;
  border-bottom: clamp(7px, 2vw, 12px) solid transparent;
  border-left: clamp(11px, 3vw, 18px) solid #ffffff;
  transform: translateX(12%);
}

.work-audio-turntable__pause {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: clamp(4px, 1vw, 7px);
  width: 42%;
  height: 48%;
}

.work-audio-turntable__pause::before,
.work-audio-turntable__pause::after {
  content: "";
  background: #ffffff;
  border-radius: 999px;
}

.work-audio-turntable__label {
  position: absolute;
  right: 8%;
  bottom: 7%;
  left: 8%;
  overflow: hidden;
  font-size: clamp(12px, 4%, 22px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.work-audio-turntable__audio {
  display: none;
}

.work-audio-turntable--compact .work-audio-turntable__disc {
  left: 41%;
  width: 48%;
}

.work-audio-turntable--compact .work-audio-turntable__arm {
  top: 12%;
  right: 11%;
  width: 31%;
}

.work-audio-turntable--compact .work-audio-turntable__button {
  right: 6%;
  bottom: 18%;
  width: clamp(30px, 13%, 48px);
}

.work-audio-turntable--compact .work-audio-turntable__label {
  display: none;
}

.work-audio-turntable--readonly .work-audio-turntable__disc {
  left: 50%;
}

.work-audio-turntable--readonly .work-audio-turntable__arm {
  right: 14%;
}

@keyframes work-audio-disc-spin {
  from {
    transform: translate(-50%, -50%) rotate(0deg);
  }

  to {
    transform: translate(-50%, -50%) rotate(360deg);
  }
}
</style>
