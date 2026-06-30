<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'

export interface DesignAction {
  label: string
  to?: string
  variant?: 'primary' | 'secondary'
  top?: number
  left?: number
  width?: number
  height?: number
}

interface Props {
  title: string
  image: string
  actions?: DesignAction[]
  showActionBar?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  actions: () => [],
  showActionBar: false,
})

const router = useRouter()

const imageUrl = computed(() => `/design-screens/${props.image}`)

function go(action: DesignAction) {
  if (action.to) {
    void router.push(action.to)
  }
}
</script>

<template>
  <main class="design-page" :aria-label="title">
    <section class="design-stage">
      <img class="design-stage__image" :src="imageUrl" :alt="title" />
      <button
        v-for="action in actions.filter((item) => item.top !== undefined)"
        :key="action.label"
        class="design-stage__hotspot"
        type="button"
        :style="{
          top: `${action.top}px`,
          left: `${action.left ?? 0}px`,
          width: `${action.width ?? 941}px`,
          height: `${action.height ?? 96}px`,
        }"
        :aria-label="action.label"
        @click="go(action)"
      />
    </section>

    <nav v-if="showActionBar && actions.length > 0" class="design-actions" aria-label="页面跳转">
      <button
        v-for="action in actions"
        :key="`bar-${action.label}`"
        class="design-actions__button"
        :class="{ 'design-actions__button--secondary': action.variant === 'secondary' }"
        type="button"
        @click="go(action)"
      >
        {{ action.label }}
      </button>
    </nav>
  </main>
</template>

<style scoped>
.design-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #0178ff 0%, #006be8 48%, #013f94 100%);
}

.design-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
}

.design-stage__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center center;
  user-select: none;
  -webkit-user-drag: none;
}

.design-stage__hotspot {
  position: absolute;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transform: scale(calc(var(--stage-width) / 941px));
  transform-origin: top left;
}

.design-actions {
  position: fixed;
  right: 0;
  bottom: 0;
  left: 0;
  display: flex;
  gap: 8px;
  width: min(100vw, 941px);
  margin: 0 auto;
  padding: 10px max(12px, env(safe-area-inset-right)) max(12px, env(safe-area-inset-bottom)) max(12px, env(safe-area-inset-left));
  overflow-x: auto;
  background: rgba(0, 31, 78, 0.72);
  backdrop-filter: blur(10px);
}

.design-actions__button {
  flex: 0 0 auto;
  min-height: 38px;
  padding: 0 14px;
  color: #10213f;
  font-size: 13px;
  font-weight: 800;
  white-space: nowrap;
  background: #ffd94a;
  border: 2px solid #10213f;
  border-radius: 8px;
}

.design-actions__button--secondary {
  color: #ffffff;
  background: #006be8;
}

@media (min-aspect-ratio: 3 / 4) {
  .design-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
