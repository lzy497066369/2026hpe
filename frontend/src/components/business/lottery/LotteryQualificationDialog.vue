<script setup lang="ts">
import { computed } from 'vue'

import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
  qualified: boolean
}

const props = defineProps<Props>()

const title = computed(() => (props.qualified ? '获得抽奖资格' : '暂不可抽奖'))
</script>

<template>
  <PixelDialog :title="title" :open="open">
    <p class="lottery-qualification-dialog">P6-4 / P7-1 抽奖资格弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.lottery-qualification-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
