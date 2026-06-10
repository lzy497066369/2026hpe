<script setup lang="ts">
interface Props {
  disabled?: boolean
}

defineProps<Props>()
</script>

<template>
  <button class="pixel-primary-button" type="button" :disabled="disabled">
    <slot />
  </button>
</template>

<style scoped>
.pixel-primary-button {
  width: 100%;
  min-height: 48px;
  color: var(--activity-ink);
  font-weight: 800;
  background: var(--activity-yellow-500);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-md);
  box-shadow: 0 5px 0 var(--activity-ink);
}

.pixel-primary-button:disabled {
  opacity: 0.55;
}
</style>
