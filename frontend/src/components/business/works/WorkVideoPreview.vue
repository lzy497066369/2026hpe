<script setup lang="ts">
import { computed, nextTick, shallowRef, useTemplateRef, watch } from 'vue'

interface Props {
  src: string
  poster?: string
  label?: string
  interactive?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  poster: '',
  label: '作品视频',
  interactive: true,
})

const videoRef = useTemplateRef<HTMLVideoElement>('video')
const hasStarted = shallowRef(false)
const previewSrc = computed(() => (props.poster ? props.src : withFirstFrameHint(props.src)))

watch(
  () => props.src,
  () => {
    hasStarted.value = false
  }
)

async function playVideo() {
  if (!props.interactive) {
    return
  }

  hasStarted.value = true
  await nextTick()
  void videoRef.value?.play()
}

function withFirstFrameHint(src: string) {
  if (!src || src.includes('#')) {
    return src
  }

  return `${src}#t=0.001`
}
</script>

<template>
  <div class="work-video-preview" :class="{ 'work-video-preview--started': hasStarted }">
    <template v-if="!hasStarted">
      <img
        v-if="poster"
        class="work-video-preview__media"
        :src="poster"
        :alt="label"
      />
      <video
        v-else
        class="work-video-preview__media"
        :src="previewSrc"
        :aria-label="label"
        preload="metadata"
        playsinline
        muted
      />
      <button
        v-if="interactive"
        class="work-video-preview__button"
        type="button"
        :aria-label="`播放${label}`"
        @click.stop="playVideo"
      >
        <span class="work-video-preview__play" aria-hidden="true" />
      </button>
      <span v-else class="work-video-preview__badge" aria-hidden="true">
        <span class="work-video-preview__play work-video-preview__play--badge" />
      </span>
    </template>

    <video
      v-else
      ref="video"
      class="work-video-preview__media"
      :src="src"
      :poster="poster"
      :aria-label="label"
      controls
      preload="metadata"
      playsinline
    />
  </div>
</template>

<style scoped>
.work-video-preview {
  position: relative;
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.18), rgba(104, 223, 255, 0.18)),
    rgba(0, 47, 160, 0.55);
}

.work-video-preview__media {
  display: block;
  width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.work-video-preview__button,
.work-video-preview__badge {
  position: absolute;
  top: 50%;
  left: 50%;
  display: grid;
  place-items: center;
  width: clamp(44px, 13%, 72px);
  aspect-ratio: 1;
  padding: 0;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.32), rgba(60, 105, 255, 0.12)),
    #10237d;
  border: clamp(2px, 0.55vw, 4px) solid #ffffff;
  border-radius: 32%;
  box-shadow:
    0 0 0 clamp(2px, 0.45vw, 4px) #283bb0,
    0 4px 0 rgba(0, 14, 80, 0.62);
  transform: translate(-50%, -50%);
}

.work-video-preview__button {
  cursor: pointer;
}

.work-video-preview__button:active {
  transform: translate(-50%, calc(-50% + 2px));
  box-shadow:
    0 0 0 clamp(2px, 0.45vw, 4px) #283bb0,
    0 2px 0 rgba(0, 14, 80, 0.62);
}

.work-video-preview__play {
  width: 0;
  height: 0;
  border-top: clamp(8px, 2vw, 13px) solid transparent;
  border-bottom: clamp(8px, 2vw, 13px) solid transparent;
  border-left: clamp(13px, 3vw, 21px) solid #ffffff;
  transform: translateX(12%);
}

.work-video-preview__play--badge {
  border-top-width: clamp(6px, 1.5vw, 10px);
  border-bottom-width: clamp(6px, 1.5vw, 10px);
  border-left-width: clamp(10px, 2.2vw, 16px);
}

.work-video-preview__badge {
  width: clamp(32px, 11%, 54px);
  pointer-events: none;
}
</style>
