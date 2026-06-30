<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import talentPrizeUrl from '@/assets/image/my-lottery/caiyi.png'
import fragrancePrizeUrl from '@/assets/image/my-lottery/shouliu.png'
import titleUrl from '@/assets/image/my-lottery/title.png'
import sunshinePrizeUrl from '@/assets/image/my-lottery/yangguang.png'
import gamePrizeUrl from '@/assets/image/my-lottery/youxi.png'
import dreamPrizeUrl from '@/assets/image/my-lottery/zhumeng.png'
import logoUrl from '@/assets/image/logo.png'
import { useActivityStore } from '@/stores/activity'
import type { Prize, PrizeClaimRecord, PrizeClaimType } from '@/types/lottery'
import { getAppErrorMessage, showAppError } from '@/utils/message'

interface PrizeCard {
  key: string
  name: string
  imageUrl: string
  recordId?: string
  claimType?: PrizeClaimType
  claimStatus?: string
}

const router = useRouter()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const loadError = shallowRef('')

const prizeCards: PrizeCard[] = [
  { key: 'talent', name: '才艺大赛奖', imageUrl: talentPrizeUrl },
  { key: 'game', name: '线上小游戏奖', imageUrl: gamePrizeUrl },
  { key: 'sunshine', name: '阳光普照奖', imageUrl: sunshinePrizeUrl },
  { key: 'fragrance', name: '手有余香奖', imageUrl: fragrancePrizeUrl },
  { key: 'dream', name: '逐梦乐园奖', imageUrl: dreamPrizeUrl },
]

onMounted(() => {
  void loadMyPrizes()
})

const visiblePrizes = computed(() => {
  return prizeCards.map((card) => {
    const record = activityStore.prizeRecords.find((item) => isPrizeMatchCard(item.prize, card))

    if (!record) {
      return card
    }

    return {
      ...card,
      key: record.prize.id,
      name: record.prize.name || card.name,
      recordId: record.id,
      claimType: record.claimType ?? 'shipping',
      claimStatus: record.claimStatus,
    }
  })
})

async function loadMyPrizes() {
  isLoading.value = true
  loadError.value = ''

  try {
    await activityStore.loadMyPrizes()
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '奖品记录加载失败，请稍后重试')
    showAppError(loadError.value)
  } finally {
    isLoading.value = false
  }
}

function matchPrizeCard(record: PrizeClaimRecord) {
  const prize: Prize = record.prize
  const matched =
    prizeCards.find((item) => isPrizeMatchCard(prize, item)) ??
    prizeCards[2]

  return {
    ...matched,
    key: prize.id,
    name: prize.name || matched.name,
    recordId: record.id,
    claimType: record.claimType ?? 'shipping',
    claimStatus: record.claimStatus,
  }
}

function isPrizeMatchCard(prize: Prize, card: PrizeCard) {
  return (
    prize.level.includes(card.key) ||
    prize.name.includes(card.name) ||
    (prize.name.includes('才艺') && card.key === 'talent') ||
    (prize.name.includes('游戏') && card.key === 'game') ||
    (prize.name.includes('阳光') && card.key === 'sunshine') ||
    (prize.name.includes('手有余香') && card.key === 'fragrance') ||
    (prize.name.includes('逐梦乐园') && card.key === 'dream')
  )
}

function openPrize(card: PrizeCard) {
  if (!card.recordId) {
    return
  }

  void router.push(card.claimType === 'pickup' ? `/lottery/claim/pickup/${card.recordId}` : `/lottery/claim/shipping/${card.recordId}`)
}

function go(path: string) {
  void router.push(path)
}
</script>

<template>
  <main class="my-prize-page" aria-label="我的奖品">
    <section class="my-prize-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <img class="my-prize-logo" :src="logoUrl" alt="HPE" />
      <img class="my-prize-title" :src="titleUrl" alt="我的奖品" />

      <section v-if="isLoading" class="my-prize-state" aria-live="polite">奖品加载中...</section>
      <section v-else-if="loadError" class="my-prize-state my-prize-state--error" aria-live="polite">
        {{ loadError }}
      </section>
      <section v-else class="my-prize-list" aria-label="奖品列表">
        <button
          v-for="prize in visiblePrizes"
          :key="prize.key"
          class="my-prize-card"
          type="button"
          :aria-label="`${prize.name}，填写领奖信息`"
          @click="openPrize(prize)"
        >
          <img :src="prize.imageUrl" :alt="prize.name" />
        </button>
      </section>

      <button class="my-prize-return" type="button" @click="go('/profile')">
        <span class="my-prize-return__bg" :style="{ backgroundImage: `url(${returnButtonUrl})` }" aria-hidden="true" />
        <span class="my-prize-return__text">返回</span>
      </button>
    </section>
  </main>
</template>

<style scoped>
.my-prize-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #0074ff 0%, #20a8ff 58%, #0b75d9 100%);
}

.my-prize-stage {
  --stage-width: min(100vw, 941px);
  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-prize-logo {
  position: absolute;
  top: 2.8%;
  left: 5.3%;
  width: calc(var(--stage-width) * 0.2);
  user-select: none;
  -webkit-user-drag: none;
}

.my-prize-title {
  position: absolute;
  top: 8.2%;
  left: 28.3%;
  width: 48.2%;
  user-select: none;
  -webkit-user-drag: none;
}

.my-prize-list {
  position: absolute;
  top: 21.2%;
  right: 16.5%;
  left: 16.5%;
  display: grid;
  gap: clamp(10px, 2vw, 19px);
}

.my-prize-state {
  position: absolute;
  top: 41%;
  right: 15.2%;
  left: 15.2%;
  padding: clamp(16px, 4vw, 36px);
  color: #071962;
  font-size: clamp(18px, 4.2vw, 38px);
  font-weight: 900;
  line-height: 1.4;
  text-align: center;
  background: rgba(255, 255, 255, 0.76);
  border: 2px solid rgba(18, 101, 255, 0.25);
  border-radius: clamp(14px, 3vw, 28px);
}

.my-prize-state--error {
  color: #d32828;
}

.my-prize-card,
.my-prize-return {
  display: block;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-prize-card img {
  display: block;
  width: 100%;
  user-select: none;
  -webkit-user-drag: none;
}

.my-prize-card:active,
.my-prize-return:active {
  transform: translateY(2px) scale(0.99);
}

.my-prize-return {
  position: absolute;
  right: 21.8%;
  bottom: 4.3%;
  display: grid;
  place-items: center;
  width: 56.4%;
  aspect-ratio: 518 / 126;
}

.my-prize-return__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-prize-return__text {
  position: relative;
  z-index: 1;
  color: #ffffff;
  font-size: clamp(30px, 6.8vw, 64px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    3px 0 0 #000000,
    -3px 0 0 #000000,
    0 3px 0 #000000,
    0 -3px 0 #000000,
    0 5px 0 rgba(0, 0, 0, 0.42);
}

@media (min-aspect-ratio: 3 / 4) {
  .my-prize-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
