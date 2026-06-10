<script setup lang="ts">
import { shallowRef } from 'vue'

import ContactOrganizerDialog from '@/components/business/registration/ContactOrganizerDialog.vue'
import RegistrationResultDialog from '@/components/business/registration/RegistrationResultDialog.vue'
import AppPageLayout from '@/components/layout/AppPageLayout.vue'

const open = shallowRef(true)
</script>

<template>
  <AppPageLayout title="报名弹窗预览">
    <ContactOrganizerDialog :open="false" />
    <RegistrationResultDialog :open="open" status="under_review" />
  </AppPageLayout>
</template>
