<script setup lang="ts">
import { useRouter } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import InteractiveOverlay from '@/components/layout/InteractiveOverlay.vue'
import { registrationUploadActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const router = useRouter()
const activityStore = useActivityStore()

function submitRegistration() {
  activityStore.submitRegistration(activityStore.registrationForm)
  void router.push('/registration/status?status=submitted')
}
</script>

<template>
  <DesignScreenPage title="资料上传页" image="registration-upload.png" :actions="registrationUploadActions" />
  <InteractiveOverlay>
    <form class="overlay-grid" @submit.prevent="submitRegistration">
      <h2 class="overlay-title">多作品资料审核</h2>
      <input v-model="activityStore.registrationForm.childrenCount" class="overlay-input" placeholder="多孩家庭说明/孩子数量" required />
      <input v-model="activityStore.registrationForm.materialFileName" class="overlay-input" placeholder="材料文件名（演示）" required />
      <button class="overlay-button" type="submit">提交材料并进入审核</button>
      <p class="overlay-note">当前为本地演示状态：提交后进入“材料提交成功/审核状态”。</p>
    </form>
  </InteractiveOverlay>
</template>
