<script setup lang="ts">
interface Props {
  label?: string
}

withDefaults(defineProps<Props>(), {
  label: '音频作品',
})
</script>

<template>
  <div class="work-audio-list-cover" role="img" :aria-label="label">
    <div class="work-audio-list-cover__disc" aria-hidden="true">
      <span class="work-audio-list-cover__shine work-audio-list-cover__shine--one" />
      <span class="work-audio-list-cover__shine work-audio-list-cover__shine--two" />
      <span class="work-audio-list-cover__core" />
      <span class="work-audio-list-cover__pin" />
    </div>
  </div>
</template>

<style scoped>
.work-audio-list-cover {
  position: relative;
  width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
  background:
    linear-gradient(180deg, rgba(72, 195, 255, 0.24), rgba(0, 103, 217, 0.18)),
    #1daaff;
}

.work-audio-list-cover__disc {
  position: absolute;
  right: -2%;
  bottom: -80%;
  left: -2%;
  aspect-ratio: 1;
  border-radius: 50%;
  background:
    radial-gradient(circle at 50% 50%, #19151d 0 17%, transparent 17.7%),
    repeating-radial-gradient(circle at 50% 50%, #09070d 0 2px, #201923 2px 4px, #0c0910 4px 7px),
    #0b090f;
  box-shadow:
    inset 0 0 0 clamp(4px, 1vw, 8px) rgba(255, 255, 255, 0.08),
    inset 0 0 clamp(20px, 5vw, 46px) rgba(255, 255, 255, 0.08),
    0 clamp(7px, 1.5vw, 13px) clamp(16px, 3.2vw, 28px) rgba(0, 17, 88, 0.38);
}

.work-audio-list-cover__disc::before,
.work-audio-list-cover__disc::after {
  position: absolute;
  inset: 8%;
  content: "";
  border: 1px solid rgba(103, 89, 110, 0.42);
  border-radius: 50%;
}

.work-audio-list-cover__disc::after {
  inset: 18%;
  border-color: rgba(103, 89, 110, 0.3);
}

.work-audio-list-cover__shine {
  position: absolute;
  width: 34%;
  height: 12%;
  border-radius: 50%;
  background: linear-gradient(90deg, transparent, rgba(112, 92, 113, 0.5), transparent);
  transform: rotate(28deg);
}

.work-audio-list-cover__shine--one {
  top: 15%;
  right: 22%;
}

.work-audio-list-cover__shine--two {
  top: 27%;
  right: 12%;
  width: 43%;
  opacity: 0.56;
}

.work-audio-list-cover__core {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 31%;
  aspect-ratio: 1;
  border-radius: 50%;
  background:
    radial-gradient(circle at 50% 50%, #121016 0 43%, #241c28 44% 100%);
  transform: translate(-50%, -50%);
}

.work-audio-list-cover__pin {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 3.6%;
  aspect-ratio: 1;
  border-radius: 50%;
  background: #9a9a84;
  box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.2);
  transform: translate(-50%, -50%);
}
</style>
