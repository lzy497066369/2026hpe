<script setup lang="ts">
import { shallowRef } from 'vue'

import LotteryQualificationDialog from '@/components/business/lottery/LotteryQualificationDialog.vue'
import LotteryResultDialog from '@/components/business/lottery/LotteryResultDialog.vue'
import AppPageLayout from '@/components/layout/AppPageLayout.vue'

const open = shallowRef(true)
</script>

<template>
  <AppPageLayout title="抽奖弹窗预览">
    <LotteryQualificationDialog :open="false" :qualified="true" />
    <LotteryResultDialog :open="open" status="won" />
  </AppPageLayout>
</template>
