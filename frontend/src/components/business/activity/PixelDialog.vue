<script setup lang="ts">
interface Props {
  title: string
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <div v-if="open" class="pixel-dialog" role="dialog" aria-modal="true" :aria-label="title">
    <div class="pixel-dialog__panel">
      <h2 class="pixel-dialog__title">{{ title }}</h2>
      <slot />
    </div>
  </div>
</template>

<style scoped>
.pixel-dialog {
  position: fixed;
  inset: 0;
  z-index: var(--z-dialog);
  display: grid;
  padding: var(--space-5);
  place-items: center;
  background: rgba(0, 31, 78, 0.58);
}

.pixel-dialog__panel {
  width: min(100%, 340px);
  padding: var(--space-5);
  background: var(--activity-paper);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-panel);
}

.pixel-dialog__title {
  margin: 0 0 var(--space-4);
  font-size: 22px;
  line-height: 1.25;
  text-align: center;
}
</style>
