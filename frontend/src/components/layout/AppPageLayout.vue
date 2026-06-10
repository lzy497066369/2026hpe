<script setup lang="ts">
interface Props {
  title: string
  sequence?: string
}

defineProps<Props>()
</script>

<template>
  <main class="app-page page-enter" :aria-label="title">
    <div class="app-page__inner">
      <span v-if="sequence" class="app-page__sequence">{{ sequence }}</span>
      <slot />
    </div>
  </main>
</template>

<style scoped>
.app-page {
  min-height: 100vh;
  padding: max(var(--space-6), env(safe-area-inset-top)) var(--space-4) max(var(--space-8), env(safe-area-inset-bottom));
  background:
    linear-gradient(180deg, rgba(255, 255, 255, 0.15), transparent 22%),
    linear-gradient(180deg, var(--activity-blue-500), var(--activity-blue-900));
}

.app-page__inner {
  position: relative;
  display: grid;
  min-height: calc(100vh - 64px);
  place-items: center;
}

.app-page__sequence {
  position: absolute;
  top: 0;
  left: 0;
  padding: 4px 8px;
  color: var(--activity-white);
  font-size: 12px;
  font-weight: 700;
  background: rgba(0, 0, 0, 0.24);
  border-radius: var(--radius-sm);
}
</style>
