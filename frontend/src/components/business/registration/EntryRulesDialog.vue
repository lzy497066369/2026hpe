<script setup lang="ts">
import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <PixelDialog title="活动规则" :open="open">
    <div class="entry-rules-dialog">
      <p class="entry-rules-dialog__text">P1-1 规则（加载完弹出）</p>
      <slot />
    </div>
  </PixelDialog>
</template>

<style scoped>
.entry-rules-dialog__text {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
