<script setup lang="ts">
import { shallowRef } from 'vue'

import EntryRulesDialog from '@/components/business/registration/EntryRulesDialog.vue'
import AppPageLayout from '@/components/layout/AppPageLayout.vue'

const open = shallowRef(true)
</script>

<template>
  <AppPageLayout title="规则弹窗预览">
    <EntryRulesDialog :open="open" />
  </AppPageLayout>
</template>
