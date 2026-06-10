<script setup lang="ts">
import { useRouter } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { gamePlayActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const router = useRouter()
const activityStore = useActivityStore()

function finishGame() {
  activityStore.markGamePlayed()
  void router.push('/game/result')
}
</script>

<template>
  <DesignScreenPage title="游戏中" image="home.png" :actions="gamePlayActions" />
  <button class="game-finish" type="button" @click="finishGame">完成游戏</button>
</template>

<style scoped>
.game-finish {
  position: fixed;
  right: 12px;
  bottom: 88px;
  left: 12px;
  z-index: 30;
  width: min(calc(100vw - 24px), 620px);
  min-height: 44px;
  margin: 0 auto;
  color: #10213f;
  font-weight: 800;
  background: #ffd94a;
  border: 2px solid #10213f;
  border-radius: 8px;
}
</style>
