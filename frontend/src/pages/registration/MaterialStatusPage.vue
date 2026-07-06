<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRoute } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { registrationStatusActions, registrationSubmittedActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'
import { REGISTRATION_SUBMITTED_FLASH_KEY, type RegistrationAuditStatus } from '@/types/registration'
import { getAppErrorMessage, showAppError } from '@/utils/message'

const route = useRoute()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const loadError = shallowRef('')
const shouldShowSubmittedFlash = shallowRef(false)

onMounted(() => {
  consumeSubmittedFlash()
  void loadStatus()
})

const isSubmittedEntry = computed(() => route.query.status === 'submitted' && shouldShowSubmittedFlash.value)
const effectiveStatus = computed<RegistrationAuditStatus>(() => activityStore.registrationStatus)
const statusImage = computed(() => {
  if (isSubmittedEntry.value) {
    return 'registration-submitted.png'
  }

  if (effectiveStatus.value === 'approved') {
    return 'registration-approved.png'
  }

  if (effectiveStatus.value === 'submitted' || effectiveStatus.value === 'under_review') {
    return 'registration-submitted.png'
  }

  return 'registration-reviewing.png'
})
const actions = computed(() => (isSubmittedEntry.value ? registrationSubmittedActions : registrationStatusActions))

async function loadStatus() {
  isLoading.value = true
  loadError.value = ''

  try {
    await activityStore.loadRegistrationStatus()
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '审核状态获取失败，请稍后重试')
    showAppError(loadError.value)
  } finally {
    isLoading.value = false
  }
}

function consumeSubmittedFlash() {
  if (typeof window === 'undefined' || route.query.status !== 'submitted') {
    return
  }

  shouldShowSubmittedFlash.value = window.sessionStorage.getItem(REGISTRATION_SUBMITTED_FLASH_KEY) === '1'
  window.sessionStorage.removeItem(REGISTRATION_SUBMITTED_FLASH_KEY)
}
</script>

<template>
  <DesignScreenPage title="资料审核状态" :image="statusImage" :actions="actions" />
  <div v-if="isLoading || loadError" class="material-status-feedback" aria-live="polite">
    {{ loadError || '正在同步审核状态...' }}
  </div>
</template>

<style scoped>
.material-status-feedback {
  --stage-width: min(100vw, 941px);

  position: fixed;
  top: 5.8%;
  left: 50%;
  z-index: 12;
  width: calc(var(--stage-width) * 0.7);
  padding: clamp(10px, 2vw, 18px) clamp(16px, 3vw, 28px);
  color: #071962;
  font-size: clamp(13px, calc(var(--stage-width) * 0.026), 24px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  background: rgba(255, 247, 217, 0.92);
  border: 3px solid #071962;
  border-radius: 12px;
  box-shadow: 0 5px 0 #071962;
  transform: translateX(-50%);
}

@media (min-aspect-ratio: 3 / 4) {
  .material-status-feedback {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
