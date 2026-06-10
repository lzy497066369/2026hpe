<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import InteractiveOverlay from '@/components/layout/InteractiveOverlay.vue'
import { registrationStatusActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const route = useRoute()
const activityStore = useActivityStore()

const statusImage = computed(() => {
  if (route.query.status === 'approved') {
    return 'registration-approved.png'
  }

  if (route.query.status === 'submitted') {
    return 'registration-submitted.png'
  }

  return 'registration-reviewing.png'
})
</script>

<template>
  <DesignScreenPage title="资料审核状态" :image="statusImage" :actions="registrationStatusActions" />
  <InteractiveOverlay>
    <div class="overlay-grid">
      <h2 class="overlay-title">审核状态：{{ activityStore.registrationStatus }}</h2>
      <button class="overlay-button" type="button" @click="activityStore.approveRegistrationForDemo()">演示通过审核</button>
      <p class="overlay-note">审核通过后，可上传多个作品。正式版本以后端审核状态为准。</p>
    </div>
  </InteractiveOverlay>
</template>
