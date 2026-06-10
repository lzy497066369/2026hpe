<script setup lang="ts">
import type { WorkItem } from '@/types/work'

interface Props {
  work?: WorkItem
}

defineProps<Props>()
</script>

<template>
  <article class="work-card">
    <h2 class="work-card__title">{{ work?.title ?? '作品卡片' }}</h2>
    <p class="work-card__meta">P3-2 作品列表卡片占位。</p>
  </article>
</template>

<style scoped>
.work-card {
  width: 100%;
  padding: var(--space-4);
  background: var(--activity-white);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-md);
}

.work-card__title {
  margin: 0 0 var(--space-2);
  font-size: 18px;
}

.work-card__meta {
  margin: 0;
  font-size: 13px;
}
</style>
