<script setup lang="ts">
interface Props {
  title: string
}

defineProps<Props>()
</script>

<template>
  <h2 class="pixel-section-title">{{ title }}</h2>
</template>

<style scoped>
.pixel-section-title {
  margin: 0 0 var(--space-4);
  color: var(--activity-white);
  font-size: 22px;
  line-height: 1.2;
  text-align: center;
  text-shadow: 0 3px 0 var(--activity-ink);
}
</style>
