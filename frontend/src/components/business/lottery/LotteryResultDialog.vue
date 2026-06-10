<script setup lang="ts">
import { computed } from 'vue'

import PixelDialog from '@/components/business/activity/PixelDialog.vue'
import type { LotteryResultStatus } from '@/types/lottery'

interface Props {
  open?: boolean
  status: LotteryResultStatus
}

const props = defineProps<Props>()

const title = computed(() => (props.status === 'won' ? '中奖啦' : '未中奖'))
</script>

<template>
  <PixelDialog :title="title" :open="open">
    <p class="lottery-result-dialog">P7-2 / P7-3 抽奖结果弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.lottery-result-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
