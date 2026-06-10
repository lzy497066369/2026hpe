<script setup lang="ts">
import type { PrizeClaimType } from '@/types/lottery'

interface Props {
  claimType: PrizeClaimType
}

defineProps<Props>()
</script>

<template>
  <section class="prize-claim-form">
    <h2 class="prize-claim-form__title">领奖信息</h2>
    <p class="prize-claim-form__text">领取方式：{{ claimType === 'shipping' ? '邮寄' : '现场领取' }}</p>
  </section>
</template>

<style scoped>
.prize-claim-form__title {
  margin: 0 0 var(--space-3);
  font-size: 20px;
}

.prize-claim-form__text {
  margin: 0;
  font-size: 14px;
}
</style>
