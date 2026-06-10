<template>
  <section class="pixel-panel">
    <slot />
  </section>
</template>

<style scoped>
.pixel-panel {
  padding: var(--space-5);
  background: var(--activity-paper);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-panel);
}
</style>
