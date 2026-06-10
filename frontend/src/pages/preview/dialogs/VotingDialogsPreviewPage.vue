<script setup lang="ts">
import { shallowRef } from 'vue'

import VoteConfirmDialog from '@/components/business/voting/VoteConfirmDialog.vue'
import AppPageLayout from '@/components/layout/AppPageLayout.vue'

const open = shallowRef(true)
</script>

<template>
  <AppPageLayout title="投票弹窗预览">
    <VoteConfirmDialog :open="open" />
  </AppPageLayout>
</template>
