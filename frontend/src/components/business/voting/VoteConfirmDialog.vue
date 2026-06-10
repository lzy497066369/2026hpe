<script setup lang="ts">
import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <PixelDialog title="确认投票" :open="open">
    <p class="vote-confirm-dialog">P4-1 确认投票弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.vote-confirm-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
