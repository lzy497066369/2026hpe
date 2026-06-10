<script setup lang="ts">
import PixelDialog from '@/components/business/activity/PixelDialog.vue'

interface Props {
  open?: boolean
}

defineProps<Props>()
</script>

<template>
  <PixelDialog title="联系组委会" :open="open">
    <p class="contact-organizer-dialog">P1-4 联系组委会弹窗</p>
  </PixelDialog>
</template>

<style scoped>
.contact-organizer-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
