<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import InteractiveOverlay from '@/components/layout/InteractiveOverlay.vue'
import { lotteryActions, lotteryDialogActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const route = useRoute()
const router = useRouter()
const activityStore = useActivityStore()

const image = computed(() => {
  if (route.query.dialog === 'eligible') {
    return 'lottery-eligible.png'
  }

  if (route.query.dialog === 'ineligible') {
    return 'lottery-ineligible.png'
  }

  if (route.query.dialog === 'win') {
    return 'lottery-win.png'
  }

  if (route.query.dialog === 'lose') {
    return 'lottery-lose.png'
  }

  return 'lottery-home.png'
})

const actions = computed(() => (route.query.dialog ? lotteryDialogActions : lotteryActions))

function draw(kind: 'fragrance' | 'dream') {
  const prize = activityStore.drawLottery(kind)
  void router.push(prize ? '/lottery?dialog=win' : '/lottery?dialog=ineligible')
}
</script>

<template>
  <DesignScreenPage title="抽奖中心" :image="image" :actions="actions" />
  <InteractiveOverlay v-if="!route.query.dialog">
    <div class="overlay-grid">
      <h2 class="overlay-title">抽奖资格</h2>
      <button class="overlay-button" type="button" @click="draw('fragrance')">抽手有余香奖</button>
      <button class="overlay-button" type="button" @click="draw('dream')">抽逐梦乐园奖</button>
      <p class="overlay-note">手有余香奖：给别人投过票。逐梦乐园奖：上传作品 + 玩过游戏 + 给别人投过票。</p>
    </div>
  </InteractiveOverlay>
</template>
