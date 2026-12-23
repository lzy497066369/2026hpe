<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/game/bg.png'
import firstUrl from '@/assets/image/game/ranking/net1.png'
import secondUrl from '@/assets/image/game/ranking/net2.png'
import thirdUrl from '@/assets/image/game/ranking/net3.png'
import listItemUrl from '@/assets/image/game/ranking/net-itm.png'
import listItemSecondaryUrl from '@/assets/image/game/ranking/net-itm-2.png'
import mineUrl from '@/assets/image/game/ranking/my-net.png'
import rankTitleUrl from '@/assets/image/game/ranking/title.png'
import replayButtonUrl from '@/assets/image/game/ranking/zaiwanyici.png'
import homeButtonUrl from '@/assets/image/game/ranking/fanhuishouye.png'
import tableHeadUrl from '@/assets/image/game/ranking/tr.png'
import { getGameRankings } from '@/services/modules/game'
import { useActivityStore } from '@/stores/activity'
import { useAuthStore } from '@/stores/auth'
import type { GameRankingItem, GameRecord } from '@/types/game'
import { ACTIVITY_ENDED_MESSAGE, isActivityEnded } from '@/utils/activityDeadline'
import { showAppError } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const authStore = useAuthStore()
const RANKING_LIMIT = 30
const onlineRankings = shallowRef<GameRankingItem[]>([])
const apiMineRecord = shallowRef<GameRankingItem | null>(null)
const currentNickname = computed(() => activityStore.loginForm.nickname.trim() || authStore.user?.nickname?.trim() || '')
const currentEmployeeNo = computed(() => activityStore.loginForm.employeeNo.trim() || authStore.user?.employeeNo || '')

const localRankings = computed<GameRankingItem[]>(() =>
  activityStore.rankedGameRecords.map((record) => ({
    rank: record.rank,
    userId: record.userId || record.id,
    nickname: record.nickname?.trim() || currentNickname.value,
    employeeNo: record.employeeNo || currentEmployeeNo.value,
    distance: record.distance,
    score: record.score,
    duration: record.duration,
  })),
)

const rankingItems = computed(() => (onlineRankings.value.length > 0 ? onlineRankings.value : localRankings.value).slice(0, RANKING_LIMIT))
const mineRecord = computed<GameRankingItem | null>(() => {
  if (apiMineRecord.value) {
    return apiMineRecord.value
  }

  const latest = activityStore.latestGameRecord
  if (latest) {
    const latestUserId = latest.userId || latest.id
    const localMatch = localRankings.value.find((item) => item.userId === latestUserId)
    if (localMatch) {
      return localMatch
    }

    return {
      rank: latest.rank || findLocalRank(latestUserId),
      userId: latestUserId,
      nickname: latest.nickname?.trim() || currentNickname.value,
      employeeNo: latest.employeeNo || currentEmployeeNo.value,
      distance: latest.distance,
      score: latest.score,
      duration: latest.duration,
    }
  }

  return null
})
onMounted(() => {
  void loadRankings()
})

async function loadRankings() {
  apiMineRecord.value = null

  try {
    const response = await getGameRankings(RANKING_LIMIT)
    onlineRankings.value = response.data.items.slice(0, RANKING_LIMIT)
    apiMineRecord.value = normalizeMine(response.data.mine)
  } catch {
    onlineRankings.value = []
  }
}

function normalizeMine(mine: GameRecord | null | undefined) {
  if (!mine) {
    return null
  }

  return {
    ...mine,
    userId: mine.userId || mine.id,
    employeeNo: mine.employeeNo || currentEmployeeNo.value,
    nickname: mine.nickname?.trim() || currentNickname.value,
  }
}

function findLocalRank(userId?: string) {
  if (!userId) {
    return 0
  }

  const index = localRankings.value.findIndex((item) => item.userId === userId)
  return index >= 0 ? index + 1 : 0
}

function go(path: string) {
  void router.push(path)
}

function replayGame() {
  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    return
  }

  go('/game/play')
}

function getRankVisual(rank: number) {
  if (rank === 1) {
    return firstUrl
  }

  if (rank === 2) {
    return secondUrl
  }

  if (rank === 3) {
    return thirdUrl
  }

  return rank <= 10 ? listItemUrl : listItemSecondaryUrl
}

function getDisplayRank(item: GameRankingItem, index: number) {
  return item.rank || index + 1
}

function getRowKey(item: GameRankingItem, index: number) {
  return `${item.userId}-${item.score}-${getDisplayRank(item, index)}`
}
</script>

<template>
  <main class="game-rank-page" aria-label="游戏排行榜">
    <section class="game-rank-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="game-rank-header">
        <img class="game-rank-title" :src="rankTitleUrl" alt="个人排行" />
      </header>

      <div class="game-rank-table-head" :style="{ backgroundImage: `url(${tableHeadUrl})` }" aria-hidden="true">
        <span />
        <span />
        <span />
      </div>

      <section class="game-rank-list" aria-live="polite">
        <article
          v-for="(item, index) in rankingItems"
          :key="getRowKey(item, index)"
          class="game-rank-row"
          :class="[`game-rank-row--${getDisplayRank(item, index) <= 3 ? getDisplayRank(item, index) : 'normal'}`]"
          :style="{ backgroundImage: `url(${getRankVisual(getDisplayRank(item, index))})` }"
        >
          <div class="game-rank-row__rank">
            <strong v-if="getDisplayRank(item, index) > 3">{{ getDisplayRank(item, index) }}</strong>
          </div>
          <div class="game-rank-row__name">
            <span>{{ item.nickname?.trim() || '' }}</span>
          </div>
          <div class="game-rank-row__score">
            <strong>{{ item.score }}</strong>
          </div>
        </article>
      </section>

      <section class="game-rank-mine" aria-label="我的排名">
        <p class="game-rank-mine__label">我的排名</p>
        <div class="game-rank-mine__content" :style="{ backgroundImage: `url(${mineUrl})` }">
          <span class="game-rank-mine__rank">{{ mineRecord?.rank || '--' }}</span>
          <span class="game-rank-mine__spacer" aria-hidden="true" />
          <span class="game-rank-mine__score">{{ mineRecord?.score ?? 0 }}</span>
        </div>
      </section>

      <footer class="game-rank-actions" aria-label="排行榜操作">
        <button
          class="game-rank-action game-rank-action--image"
          :style="{ backgroundImage: `url(${replayButtonUrl})` }"
          type="button"
          aria-label="再玩一次"
          @click="replayGame"
        />
        <button
          class="game-rank-action game-rank-action--image"
          :style="{ backgroundImage: `url(${homeButtonUrl})` }"
          type="button"
          aria-label="返回首页"
          @click="go('/home')"
        />
      </footer>
    </section>
  </main>
</template>

<style scoped>
.game-rank-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: #0a2b7a;
}

.game-rank-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto auto minmax(0, 1fr) auto auto;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.game-rank-stage::before {
  position: absolute;
  inset: 0;
  z-index: 0;
  content: "";
  background:
    linear-gradient(180deg, rgba(8, 38, 117, 0) 0%, rgba(6, 14, 68, 0.18) 58%, rgba(5, 9, 46, 0.45) 100%),
    radial-gradient(ellipse at 50% 20%, rgba(255, 255, 255, 0.16), transparent 23%);
}

.game-rank-header,
.game-rank-table-head,
.game-rank-list,
.game-rank-mine,
.game-rank-actions {
  position: relative;
  z-index: 1;
}

.game-rank-header {
  display: grid;
  justify-items: center;
  padding: clamp(10px, 1dvh, 92px) 0 0;
}

.game-rank-title {
  width: min(68.4%, 643px);
  user-select: none;
  -webkit-user-drag: none;
  filter: drop-shadow(0 6px 0 rgba(16, 6, 76, 0.46));
  animation: rank-title-in 420ms steps(4, end) both;
}

.game-rank-table-head {

  display: grid;
  grid-template-columns: 28% minmax(0, 1fr) 28%;
  align-items: center;
  width: min(80%, 656px);
  min-height: calc(min(var(--stage-width) * 0.696, 656px) * 77 / 660);
  padding: 0;
  margin: 0 auto;
  margin-top: 10px;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 clamp(3px, 0.58vw, 5px) 0 rgba(10, 11, 62, 0.5));
}

.game-rank-list {
  display: grid;
  align-content: start;
  gap: 0;
  width: min(80%, 650px);
  min-height: 0;
  margin: 0 auto;
  padding: clamp(7px, 0.9dvh, 12px) 0 clamp(8px, 0.95dvh, 12px);
  overflow-x: hidden;
  overflow-y: auto;
  overscroll-behavior: contain;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;
}

.game-rank-list::-webkit-scrollbar {
  display: none;
}

.game-rank-row {
  display: grid;
  grid-template-columns: 70px 1fr 65px;
  align-items: center;
  width: 100%;
  min-height: calc(min(var(--stage-width) * 0.65, 650px) * 85 / 660);
  padding: 0 clamp(26px, 4.7vw, 45px);
  color: #0d1052;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 clamp(3px, 0.58vw, 5px) 0 rgba(10, 11, 62, 0.5));
}

.game-rank-row--normal {
  color: #111454;
}

.game-rank-row__rank,
.game-rank-row__score {
  display: flex;
  align-items: center;
}

.game-rank-row__rank strong,
.game-rank-row__score strong {
  width: 100%;
  color: inherit;
  font-size: clamp(16px, calc(var(--stage-width) * 0.03), 22px);
  font-weight: 950;
  line-height: 1;
  text-align: right;
}

.game-rank-row__rank strong{

  text-align: left;
  margin-left: 10px;
}

.game-rank-row__name {
  display: grid;
  min-width: 0;
}

.game-rank-row__name span {
  overflow: hidden;
  color: #111454;
  font-size: clamp(16px, calc(var(--stage-width) * 0.035), 22px);
  font-weight: 950;
  line-height: 1.05;
  text-align: center;
  white-space: nowrap;
}

.game-rank-mine {
  display: grid;
  justify-items: start;
  width: min(68.8%, 650px);
  padding: clamp(7px, 0.85dvh, 10px) 0 0;
  margin: 0 auto;
}

.game-rank-mine__label {
  margin: 0 0 clamp(2px, 0.35dvh, 4px) clamp(6px, 1.1vw, 10px);
  color: #ffe141;
  font-size: clamp(20px, calc(var(--stage-width) * 0.042), 39px);
  font-weight: 950;
  line-height: 0.95;
}

.game-rank-mine__content {
  display: grid;
  grid-template-columns: 28% minmax(0, 1fr) 34%;
  align-items: center;
  width: 100%;
  min-height: calc(min(var(--stage-width) * 0.688, 650px) * 100 / 656);
  padding: 0 clamp(26px, 4.7vw, 45px);
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 clamp(3px, 0.58vw, 5px) 0 rgba(10, 11, 62, 0.58));
}

.game-rank-mine__rank {
  color: #ffeb35;
  font-size: clamp(25px, calc(var(--stage-width) * 0.05), 47px);
  font-weight: 950;
  text-align: center;
}

.game-rank-mine__score {
  color: #ffef69;
  font-size: clamp(24px, calc(var(--stage-width) * 0.047), 44px);
  font-weight: 950;
  text-align: center;
}

.game-rank-actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(31px, 6.4vw, 61px);
  width: min(68.8%, 650px);
  padding: clamp(10px, 1.35dvh, 16px) 0 clamp(34px, 4.7dvh, 56px);
  margin: 0 auto;
}

.game-rank-action {
  display: grid;
  place-items: center;
  min-height: calc(((min(var(--stage-width) * 0.688, 650px) - clamp(31px, 6.4vw, 61px)) / 2) * 127 / 327);
  padding: 0;
  color: #ffffff;
  font-size: 0;
  font-weight: 950;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  filter: drop-shadow(0 clamp(5px, 0.9vw, 8px) 0 rgba(20, 12, 77, 0.46));
  transition:
    filter 150ms ease,
    transform 150ms ease;
}

.game-rank-action:hover {
  filter: brightness(1.06) drop-shadow(0 8px 0 rgba(32, 14, 106, 0.26));
}

.game-rank-action:active {
  transform: translateY(5px) scale(0.99);
}

@keyframes rank-title-in {
  from {
    opacity: 0;
    transform: translateY(-10px) scale(0.94);
  }

  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

@media (min-aspect-ratio: 3 / 4) {
  .game-rank-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .game-rank-header {
    padding-top: 38px;
  }

  .game-rank-list {
    gap: 4px;
    padding-top: 5px;
  }

  .game-rank-mine {
    padding-top: 6px;
  }

  .game-rank-actions {
    padding-top: 8px;
    padding-bottom: 32px;
  }
}
</style>
