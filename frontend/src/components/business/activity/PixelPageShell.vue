<script setup lang="ts">
interface Props {
  title: string
}

defineProps<Props>()
</script>

<template>
  <section class="pixel-shell" :aria-label="title">
    <slot />
  </section>
</template>

<style scoped>
.pixel-shell {
  width: min(100%, 390px);
  min-height: 100vh;
  margin: 0 auto;
  background: var(--activity-blue-700);
}
</style>
