<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import logoUrl from '@/assets/image/logo.png'
import titleUrl from '@/assets/image/lottery-center/gognshi/gognshi-title.png'
import tabUrl from '@/assets/image/lottery-center/gognshi/jiangxiang.png'
import activeTabUrl from '@/assets/image/lottery-center/gognshi/jiangxiang_action.png'
import tableHeaderUrl from '@/assets/image/lottery-center/gognshi/table-tr.png'
import tableItemUrl from '@/assets/image/lottery-center/gognshi/table-item.png'
import { getLotteryAnnouncements } from '@/services/modules/lottery'
import type { LotteryAnnouncement, LotteryAnnouncementWinner } from '@/types/lottery'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { isBeforeLotteryAnnouncementOpen } from './lotteryHomeState'

type AnnouncementKind = 'fragrance' | 'dream'

interface AnnouncementRow {
  id: string
  nickname: string
  employeeNo: string
}

const router = useRouter()
const activeKind = shallowRef<AnnouncementKind>('fragrance')
const announcements = shallowRef<LotteryAnnouncement>({
  fragrance: [],
  dream: [],
})
const isLoading = shallowRef(false)
const loadError = shallowRef('')

const currentWinners = computed(() => announcements.value[activeKind.value])
const tableRows = computed<AnnouncementRow[]>(() => currentWinners.value.map(toAnnouncementRow))

onMounted(() => {
  if (isBeforeLotteryAnnouncementOpen()) {
    loadError.value = '获奖公示暂未开放'
    showAppError(loadError.value)
    return
  }

  void loadAnnouncements()
})

async function loadAnnouncements() {
  isLoading.value = true
  loadError.value = ''

  try {
    const response = await getLotteryAnnouncements()
    announcements.value = response.data
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '获奖公示加载失败，请稍后重试')
    showAppError(loadError.value)
  } finally {
    isLoading.value = false
  }
}

function toAnnouncementRow(winner: LotteryAnnouncementWinner): AnnouncementRow {
  return {
    id: winner.id,
    nickname: winner.nickname,
    employeeNo: winner.employeeNo,
  }
}

function selectKind(kind: AnnouncementKind) {
  activeKind.value = kind
}

function goBack() {
  void router.go(-1)
}
</script>

<template>
  <main class="lottery-announcement-page" aria-label="获奖公示">
    <section class="lottery-announcement-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="lottery-announcement-header">
        <img class="lottery-announcement-logo" :src="logoUrl" alt="HPE" />
      </header>

      <img class="lottery-announcement-title" :src="titleUrl" alt="获奖公示" />

      <div class="lottery-announcement-tabs" role="tablist" aria-label="奖项分类">
        <button
          class="lottery-announcement-tab"
          :class="{ 'lottery-announcement-tab--active': activeKind === 'fragrance' }"
          type="button"
          role="tab"
          :aria-selected="activeKind === 'fragrance'"
          :style="{ backgroundImage: `url(${activeKind === 'fragrance' ? activeTabUrl : tabUrl})` }"
          @click="selectKind('fragrance')"
        >
          <span class="lottery-announcement-tab__text">手有余香奖</span>
        </button>
        <button
          class="lottery-announcement-tab"
          :class="{ 'lottery-announcement-tab--active': activeKind === 'dream' }"
          type="button"
          role="tab"
          :aria-selected="activeKind === 'dream'"
          :style="{ backgroundImage: `url(${activeKind === 'dream' ? activeTabUrl : tabUrl})` }"
          @click="selectKind('dream')"
        >
          <span class="lottery-announcement-tab__text">逐梦乐园奖</span>
        </button>
      </div>

      <section class="lottery-announcement-table" aria-live="polite">
        <div class="lottery-announcement-table__header" :style="{ backgroundImage: `url(${tableHeaderUrl})` }">
        </div>

        <div class="lottery-announcement-table__body">
          <p v-if="isLoading" class="lottery-announcement-state">公示加载中...</p>
          <p v-else-if="loadError" class="lottery-announcement-state lottery-announcement-state--error">{{ loadError }}</p>
          <p v-else-if="tableRows.length === 0" class="lottery-announcement-state">暂未有中奖人员</p>
          <div
            v-for="row in tableRows"
            v-else
            :key="row.id"
            class="lottery-announcement-row"
            :style="{ backgroundImage: `url(${tableItemUrl})` }"
          >
            <span>{{ row.nickname }}</span>
            <span>{{ row.employeeNo }}</span>
          </div>
        </div>
      </section>

      <button class="lottery-announcement-return" type="button" aria-label="返回" @click="goBack">
        <span class="lottery-announcement-return__bg" :style="{ backgroundImage: `url(${returnButtonUrl})` }" aria-hidden="true" />
        <span class="lottery-announcement-return__text">返回</span>
      </button>
    </section>
  </main>
</template>

<style scoped>
.lottery-announcement-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #0074ff 0%, #20a8ff 58%, #0b75d9 100%);
}

.lottery-announcement-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-announcement-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.lottery-announcement-logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-announcement-title {
  display: block;
  width: min(55.8%, 526px);
  height: auto;
  margin: 2vh auto 0;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-announcement-tabs {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(18px, calc(var(--stage-width) * 0.048), 45px);
  width: min(66.3%, 624px);
  margin: 1.7vh auto 1.8vh;
}

.lottery-announcement-tab {
  position: relative;
  display: grid;
  place-items: center;
  width: 100%;
  aspect-ratio: 297 / 92;
  padding: 0;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-announcement-tab:active {
  transform: translateY(2px) scale(0.99);
}

.lottery-announcement-tab__text {
  position: relative;
  z-index: 1;
  display: block;
  color: #ffffff;
  font-size: clamp(20px, calc(var(--stage-width) * 0.038), 36px);
  font-weight: 900;
  line-height: 1;
  letter-spacing: 0.02em;
  text-align: center;
  transform: translateY(-3px);
  pointer-events: none;
  user-select: none;
}

.lottery-announcement-table {
  width: min(66.7%, 628px);
  margin: 0 auto;
}

.lottery-announcement-table__header,
.lottery-announcement-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  width: 100%;
  aspect-ratio: 630 / 82;
  color: #2c261d;
  font-size: clamp(15px, calc(var(--stage-width) * 0.033), 31px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-announcement-table__header {
  color: #2f2a22;
  font-size: clamp(14px, calc(var(--stage-width) * 0.029), 27px);
}

.lottery-announcement-table__body {
  display: grid;
  gap: clamp(2px, calc(var(--stage-width) * 0.006), 6px);
}

.lottery-announcement-row span {
  overflow: hidden;
  padding: 0 0.4em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.lottery-announcement-state {
  margin: clamp(18px, 3vw, 28px) 0;
  color: #ffffff;
  font-size: clamp(18px, calc(var(--stage-width) * 0.04), 38px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
}

.lottery-announcement-state--error {
  color: #ffeb3b;
}

.lottery-announcement-return {
  position: absolute;
  right: 21.8%;
  bottom: 4.3%;
  z-index: 3;
  display: grid;
  place-items: center;
  width: 56.4%;
  aspect-ratio: 518 / 100;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-announcement-return__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-announcement-return__text {
  position: relative;
  z-index: 1;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--stage-width) * 0.04), 64px);
  font-weight: 900;
  line-height: 1;
}

.lottery-announcement-return:hover {
  filter: brightness(1.04) drop-shadow(0 8px 12px rgba(0, 58, 180, 0.22));
}

.lottery-announcement-return:active {
  transform: translateY(2px) scale(0.99);
}

.lottery-announcement-tab:focus-visible,
.lottery-announcement-return:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

@media (min-aspect-ratio: 3 / 4) {
  .lottery-announcement-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .lottery-announcement-title {
    width: min(51%, 500px);
    margin-top: 1vh;
  }

  .lottery-announcement-tabs {
    margin-top: 1vh;
    margin-bottom: 0.7vh;
  }

  .lottery-announcement-table__body {
    gap: 2px;
  }
}
</style>
