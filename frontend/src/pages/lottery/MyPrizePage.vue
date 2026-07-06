<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/common/work-page-bg.png'
import confirmButtonUrl from '@/assets/image/common/buttom-bg.png'
import dialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import talentPrizeUrl from '@/assets/image/my-lottery/caiyi.png'
import fragrancePrizeUrl from '@/assets/image/my-lottery/shouliu.png'
import titleUrl from '@/assets/image/my-lottery/title.png'
import sunshinePrizeUrl from '@/assets/image/my-lottery/yangguang.png'
import gamePrizeUrl from '@/assets/image/my-lottery/youxi.png'
import dreamPrizeUrl from '@/assets/image/my-lottery/zhumeng.png'
import logoUrl from '@/assets/image/logo.png'
import { useActivityStore } from '@/stores/activity'
import type { Prize, PrizeClaimRecord } from '@/types/lottery'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'

interface PrizeCard {
  key: string
  name: string
  imageUrl?: string
  recordId?: string
  prizeKind?: string
  claimStatus?: string
}

const router = useRouter()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const loadError = shallowRef('')
const showContactDialog = shallowRef(false)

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
  const visibleCards: PrizeCard[] = []
  let hasTalentPrize = false

  for (const record of activityStore.prizeRecords) {
    const card = matchPrizeCard(record)

    if (card.prizeKind === 'talent') {
      if (hasTalentPrize) {
        continue
      }

      hasTalentPrize = true
    }

    visibleCards.push(card)
  }

  return visibleCards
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
  const matched = prizeCards.find((item) => isPrizeMatchCard(prize, item))

  return {
    key: record.id,
    name: prize.name || matched?.name || '我的奖品',
    imageUrl: prize.imageUrl || matched?.imageUrl,
    recordId: record.id,
    prizeKind: matched?.key,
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
  if (card.prizeKind === 'fragrance' || card.prizeKind === 'dream') {
    showContactDialog.value = true
    return
  }

  void router.push('/profile/gift-receive')
}

function getPrizeActionLabel(card: PrizeCard) {
  if (card.prizeKind === 'fragrance' || card.prizeKind === 'dream') {
    return '查看兑奖联系方式'
  }

  return '填写礼品接收方式'
}

function closeContactDialog() {
  showContactDialog.value = false
}

function goBack() {
  navigateBack(router)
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
      <section v-else-if="visiblePrizes.length === 0" class="my-prize-state" aria-live="polite">
        暂无奖品记录
      </section>
      <section v-else class="my-prize-list" aria-label="奖品列表">
        <button
          v-for="prize in visiblePrizes"
          :key="prize.key"
          class="my-prize-card"
          type="button"
          :aria-label="`${prize.name}，${getPrizeActionLabel(prize)}`"
          @click="openPrize(prize)"
        >
          <img v-if="prize.imageUrl" :src="prize.imageUrl" :alt="prize.name" />
          <span v-else class="my-prize-card__fallback">{{ prize.name }}</span>
        </button>
      </section>

      <div v-if="showContactDialog" class="my-prize-contact-dialog" role="dialog" aria-modal="true" aria-label="兑奖联系项目组邮箱">
        <button class="my-prize-contact-dialog__backdrop" type="button" aria-label="关闭弹窗" @click="closeContactDialog" />

        <section class="my-prize-contact-dialog__panel" :style="{ backgroundImage: `url(${dialogBgUrl})` }">
          <div class="my-prize-contact-dialog__content">
            <h2 class="my-prize-contact-dialog__title">兑奖请联系项目组邮箱</h2>
            <p class="my-prize-contact-dialog__email">hpechina.employeecommunications@hpe.com</p>
          </div>
          <button
            class="my-prize-contact-dialog__button"
            type="button"
            :style="{ backgroundImage: `url(${confirmButtonUrl})` }"
            aria-label="确定"
            @click="closeContactDialog"
          >
            确定
          </button>
        </section>
      </div>

      <button class="my-prize-return" type="button" @click="goBack">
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
  top: clamp(24px, 4.8vw, 45px);
  left: clamp(24px, 4.6vw, 43px);
  width: clamp(80px, 15vw, 172px);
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
  font-size: clamp(18px, calc(var(--stage-width) * 0.042), 38px);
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

.my-prize-card__fallback {
  display: grid;
  place-items: center;
  min-height: clamp(78px, calc(var(--stage-width) * 0.17), 160px);
  padding: 0 8%;
  color: #071962;
  font-size: clamp(18px, calc(var(--stage-width) * 0.04), 38px);
  font-weight: 900;
  line-height: 1.15;
  text-align: center;
  background: rgba(255, 255, 255, 0.86);
  border: 3px solid rgba(18, 101, 255, 0.32);
  border-radius: clamp(14px, calc(var(--stage-width) * 0.03), 28px);
}

.my-prize-card:active,
.my-prize-return:active {
  transform: translateY(2px) scale(0.99);
}

.my-prize-contact-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
}

.my-prize-contact-dialog__backdrop {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 16, 55, 0.62);
  border: 0;
}

.my-prize-contact-dialog__panel {
  position: relative;
  z-index: 1;
  display: grid;
  justify-items: center;
  align-content: start;
  width: min(calc(var(--stage-width) * 0.7), 659px);
  aspect-ratio: 649 / 653;
  padding: 15.5% 10%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-prize-contact-dialog__content {
  display: grid;
  align-content: center;
  justify-items: center;
  width: 100%;
  text-align: center;
}

.my-prize-contact-dialog__title {
  margin: 0 0 clamp(14px, 2.8vw, 26px);
  color: #071962;
  font-size: clamp(19px, calc(var(--stage-width) * 0.037), 34px);
  font-weight: 900;
  line-height: 1.18;
}

.my-prize-contact-dialog__email {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(17px, calc(var(--stage-width) * 0.0345), 32px);
  font-weight: 900;
  line-height: 1.12;
  overflow-wrap: anywhere;
}

.my-prize-contact-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 7%;
  display: grid;
  place-items: center;
  width: min(58%, 330px);
  aspect-ratio: 390 / 120;
  margin: 0;
  padding: 0;
  color: #ffffff;
  font-size: clamp(24px, calc(var(--stage-width) * 0.052), 46px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transform: translateX(-50%);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-prize-contact-dialog__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.my-prize-contact-dialog__button:active {
  transform: translateX(-50%) translateY(2px) scale(0.99);
}

.my-prize-contact-dialog__backdrop:focus-visible,
.my-prize-contact-dialog__button:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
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
  font-size: clamp(22px, calc(var(--stage-width) * 0.04), 64px);
  font-weight: 900;
  line-height: 1;
}

@media (min-aspect-ratio: 3 / 4) {
  .my-prize-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
