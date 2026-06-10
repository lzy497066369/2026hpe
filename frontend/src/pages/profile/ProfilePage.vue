<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import InteractiveOverlay from '@/components/layout/InteractiveOverlay.vue'
import { profileActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const route = useRoute()
const activityStore = useActivityStore()
const image = computed(() => (route.query.claim === 'pickup' ? 'profile-pickup.png' : 'profile-shipping.png'))

function saveProfile() {
  activityStore.saveProfile(activityStore.profileForm)
}
</script>

<template>
  <DesignScreenPage title="个人中心页" :image="image" :actions="profileActions" />
  <InteractiveOverlay>
    <form class="overlay-grid" @submit.prevent="saveProfile">
      <h2 class="overlay-title">个人信息</h2>
      <select v-model="activityStore.profileForm.claimType" class="overlay-select">
        <option value="shipping">邮寄</option>
        <option value="pickup">现场领取</option>
      </select>
      <input v-model="activityStore.profileForm.receiverName" class="overlay-input" placeholder="姓名" required />
      <input v-model="activityStore.profileForm.receiverPhone" class="overlay-input" placeholder="电话" required />
      <textarea v-model="activityStore.profileForm.receiverAddress" class="overlay-textarea" placeholder="地址" />
      <button class="overlay-button" type="submit">保存个人信息</button>
    </form>
  </InteractiveOverlay>
</template>
