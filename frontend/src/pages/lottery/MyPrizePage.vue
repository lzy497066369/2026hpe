<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import InteractiveOverlay from '@/components/layout/InteractiveOverlay.vue'
import { prizeActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const activityStore = useActivityStore()
</script>

<template>
  <DesignScreenPage title="我的奖品" image="my-prizes.png" :actions="prizeActions" />
  <InteractiveOverlay>
    <div class="overlay-grid">
      <h2 class="overlay-title">已获得奖品</h2>
      <p v-if="activityStore.prizes.length === 0" class="overlay-note">暂无奖品，完成投票或活动条件后可参与抽奖。</p>
      <p v-for="prize in activityStore.prizes" :key="prize.id" class="overlay-note">{{ prize.name }}</p>
    </div>
  </InteractiveOverlay>
</template>
