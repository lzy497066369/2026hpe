<script setup lang="ts">
interface Props {
  title: string
  subtitle?: string
}

defineProps<Props>()
</script>

<template>
  <section class="scaffold-block">
    <p class="scaffold-eyebrow">待实现</p>
    <h1 class="scaffold-title">{{ title }}</h1>
    <p v-if="subtitle" class="scaffold-subtitle">{{ subtitle }}</p>
  </section>
</template>

<style scoped>
.scaffold-block {
  width: min(100%, 360px);
  padding: var(--space-6);
  color: var(--activity-ink);
  background: var(--activity-paper);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-panel);
}

.scaffold-eyebrow {
  margin: 0 0 var(--space-2);
  color: var(--activity-red-500);
  font-size: 12px;
  font-weight: 700;
}

.scaffold-title {
  margin: 0;
  font-size: 24px;
  line-height: 1.25;
}

.scaffold-subtitle {
  margin: var(--space-3) 0 0;
  font-size: 14px;
  line-height: 1.7;
}
</style>
