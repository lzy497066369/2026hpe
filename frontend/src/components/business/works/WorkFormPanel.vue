<script setup lang="ts">
import type { WorkType } from '@/types/work'

interface Props {
  workType: WorkType
}

defineProps<Props>()
</script>

<template>
  <section class="work-form-panel">
    <h2 class="work-form-panel__title">上传作品</h2>
    <p class="work-form-panel__text">当前类型：{{ workType === 'ai' ? 'AI 创作' : '传统创作' }}</p>
  </section>
</template>

<style scoped>
.work-form-panel__title {
  margin: 0 0 var(--space-3);
  font-size: 20px;
}

.work-form-panel__text {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
}
</style>
