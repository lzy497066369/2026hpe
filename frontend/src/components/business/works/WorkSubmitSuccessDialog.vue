<script setup lang="ts">
import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <PixelDialog title="提交成功" :open="open">
    <p class="work-submit-success-dialog">P4-4 提交作品成功弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.work-submit-success-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
