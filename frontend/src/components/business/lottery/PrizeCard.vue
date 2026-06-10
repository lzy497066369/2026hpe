<script setup lang="ts">
import type { Prize } from '@/types/lottery'

interface Props {
  prize?: Prize
}

defineProps<Props>()
</script>

<template>
  <article class="prize-card">
    <h2 class="prize-card__title">{{ prize?.name ?? '奖品卡片' }}</h2>
    <p class="prize-card__text">P6-2 我的奖品卡片占位。</p>
  </article>
</template>

<style scoped>
.prize-card {
  width: 100%;
}

.prize-card__title {
  margin: 0 0 var(--space-3);
  font-size: 20px;
}

.prize-card__text {
  margin: 0;
  font-size: 14px;
}
</style>
