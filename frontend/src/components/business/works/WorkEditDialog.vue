<script setup lang="ts">
import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <PixelDialog title="编辑作品信息" :open="open">
    <p class="work-edit-dialog">P6-3 编辑作品信息弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.work-edit-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
