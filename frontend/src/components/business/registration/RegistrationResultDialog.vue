<script setup lang="ts">
import { computed } from 'vue'

import PixelDialog from '@/components/business/activity/PixelDialog.vue'
import { registrationAuditStatusText } from '@/constants/statusMap'
import type { RegistrationAuditStatus } from '@/types/registration'

interface Props {
  open?: boolean
  status: RegistrationAuditStatus
}

const props = defineProps<Props>()

const title = computed(() => registrationAuditStatusText[props.status])
</script>

<template>
  <PixelDialog :title="title" :open="open">
    <p class="registration-result-dialog">P2-1 / P2-2 / P2-3 材料审核结果弹窗占位。</p>
  </PixelDialog>
</template>

<style scoped>
.registration-result-dialog {
  margin: 0;
  font-size: 14px;
  line-height: 1.7;
  text-align: center;
}
</style>
