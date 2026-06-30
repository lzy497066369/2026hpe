<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import infoBgUrl from '@/assets/image/common/info-bg.png'
import infoItemBgUrl from '@/assets/image/common/info-item-bg.png'
import backButtonBgUrl from '@/assets/image/common/buttom-bg-5.png'
import popupBgUrl from '@/assets/image/common/pop-up-bg.png'
import voteButtonBgUrl from '@/assets/image/common/buttom-bg.png'
import workFrameUrl from '@/assets/image/common/work-frame.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import descriptionBgUrl from '@/assets/image/release-work/zuopinmiaoshu.png'
import votesBgUrl from '@/assets/image/work-detail/votes-bg.png'
import voteSuccessIconUrl from '@/assets/image/work-detail/votes-icon.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkType } from '@/types/work'
import { getAppErrorMessage, showAppError } from '@/utils/message'

interface DetailWork {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  employeeNo?: string
  authorName?: string
  toolName: string
  promptText: string
  voteCount: number
  coverUrl?: string
  contentUrl?: string
}

interface InfoRow {
  label: string
  value: string
  large?: boolean
}

const router = useRouter()
const route = useRoute()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const isVoting = shallowRef(false)
const loadError = shallowRef('')
const voteSucceeded = shallowRef(false)

const work = computed<DetailWork | null>(() => {
  const selected = activityStore.selectedWork
  const current = selected
    ? (activityStore.works.find((item) => item.id === selected.id) ?? selected)
    : null

  if (!current) {
    return null
  }

  return {
    id: current.id,
    type: current.type,
    group: current.group,
    title: current.title,
    description: current.description,
    employeeNo: current.employeeNo,
    authorName: current.authorName,
    toolName: current.toolName || '未填写',
    promptText: current.promptText || '未填写',
    voteCount: current.voteCount,
    coverUrl: current.coverUrl,
    contentUrl: current.contentUrl,
  }
})

const workImageSrc = computed(() => work.value?.coverUrl || work.value?.contentUrl || '')
const authorName = computed(() => work.value?.authorName?.trim() || work.value?.employeeNo?.trim() || '未填写')

const infoRows = computed<InfoRow[]>(() => {
  if (!work.value) {
    return []
  }

  const commonRows: InfoRow[] = [
    { label: '作品标题', value: work.value.title },
    { label: '作者', value: authorName.value },
    { label: '作品分组', value: groupLabel(work.value.group) },
    { label: '作品分类', value: typeLabel(work.value.type) },
  ]

  if (work.value.type === 'ai') {
    return [
      ...commonRows,
      { label: '创作工具', value: work.value.toolName },
      { label: '提示词', value: work.value.promptText, large: true },
    ]
  }

  return [...commonRows, { label: '作品描述', value: work.value.description, large: true }]
})

onMounted(() => {
  void loadWork()
})

async function loadWork() {
  const routeWorkId = `${route.params.workId ?? ''}`
  const workId = routeWorkId || activityStore.selectedWork?.id || ''

  if (!workId) {
    loadError.value = '未找到作品，请从作品列表重新进入。'
    return
  }

  isLoading.value = true
  loadError.value = ''

  try {
    await activityStore.loadWorkDetail(workId)
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '作品详情加载失败，请稍后重试。')
    showAppError(loadError.value)
  } finally {
    isLoading.value = false
  }
}

async function voteWork() {
  if (!work.value || isVoting.value) {
    return
  }

  isVoting.value = true

  try {
    await activityStore.vote(work.value.id)
    voteSucceeded.value = true
  } catch (error) {
    showAppError(getAppErrorMessage(error, '投票失败，请稍后重试。'))
  } finally {
    isVoting.value = false
  }
}

function groupLabel(group: WorkGroup) {
  return group === 'children' ? '儿童组' : '员工组'
}

function typeLabel(type: WorkType) {
  return type === 'ai' ? '智能创作' : '传统创作'
}

function goBack() {
  const previousPath = window.history.state?.back
  if (typeof previousPath === 'string' && previousPath.startsWith('/works/home')) {
    void router.back()
    return
  }

  void router.replace('/works/home')
}

function closeVoteSuccessDialog() {
  voteSucceeded.value = false
}

</script>

<template>
  <main class="work-detail-page" :aria-label="work?.type === 'ai' ? '智能创作作品详情' : '传统作品详情'">
    <section class="work-detail-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="work-detail-header">
        <img class="work-detail-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="work-detail-content">
        <p v-if="isLoading" class="work-detail-state">作品加载中...</p>
        <p v-else-if="loadError" class="work-detail-state work-detail-state--error" role="alert">{{ loadError }}</p>

        <template v-else-if="work">
        <figure class="work-detail-cover" :style="{ backgroundImage: `url(${workFrameUrl})` }">
          <span class="work-detail-cover__viewport">
            <img
              v-if="workImageSrc"
              class="work-detail-cover__image"
              :src="workImageSrc"
              :alt="work.title"
            />
            <span v-else class="work-detail-cover__empty">暂无作品图片</span>
          </span>
        </figure>

        <div class="work-detail-votes" :style="{ backgroundImage: `url(${votesBgUrl})` }">
          <span class="work-detail-votes__label">获得票数</span>
          <strong class="work-detail-votes__count">{{ work.voteCount }}</strong>
        </div>

        <section class="work-detail-info" :style="{ backgroundImage: `url(${infoBgUrl})` }" aria-label="作品信息">
          <div
            v-for="row in infoRows"
            :key="row.label"
            class="work-detail-info__row"
            :class="{ 'work-detail-info__row--large': row.large }"
            :style="{ backgroundImage: `url(${row.large ? descriptionBgUrl : infoItemBgUrl})` }"
          >
            <span class="work-detail-info__label">{{ row.label }}</span>
            <span class="work-detail-info__value">{{ row.value }}</span>
          </div>
        </section>

        <div class="work-detail-actions" aria-label="作品详情操作">
          <button
            class="work-detail-action work-detail-action--vote"
            type="button"
            :aria-label="isVoting ? '投票中' : '投票'"
            :disabled="isVoting"
            @click="voteWork"
          >
            <span class="work-detail-action__bg" :style="{ backgroundImage: `url(${voteButtonBgUrl})` }" />
            <span class="work-detail-action__text">{{ isVoting ? '投票中' : '投票' }}</span>
          </button>
          <button
            class="work-detail-action work-detail-action--back"
            type="button"
            aria-label="返回才艺大赛首页"
            @click="goBack"
          >
            <span class="work-detail-action__bg" :style="{ backgroundImage: `url(${backButtonBgUrl})` }" />
            <span class="work-detail-action__text">返回</span>
          </button>
        </div>
        </template>
      </section>

      <div
        v-if="voteSucceeded"
        class="work-detail-vote-dialog"
        role="dialog"
        aria-modal="true"
        aria-label="投票成功"
      >
        <div class="work-detail-vote-dialog__backdrop" aria-hidden="true" />
        <section class="work-detail-vote-dialog__panel">
          <img class="work-detail-vote-dialog__bg" :src="popupBgUrl" alt="" aria-hidden="true" />
          <img class="work-detail-vote-dialog__icon" :src="voteSuccessIconUrl" alt="" aria-hidden="true" />
          <p class="work-detail-vote-dialog__title">投票成功!</p>
          <button
            class="work-detail-vote-dialog__confirm"
            type="button"
            aria-label="确定"
            @click="closeVoteSuccessDialog"
          >
            <span class="work-detail-vote-dialog__confirm-bg" :style="{ backgroundImage: `url(${voteButtonBgUrl})` }" />
            <span class="work-detail-vote-dialog__confirm-text">确定</span>
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.work-detail-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #169eff 58%, #004fcc 100%);
}

.work-detail-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.work-detail-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(30px, 5.4vw, 51px) 0;
}

.work-detail-header__logo {
  display: block;
  width: clamp(116px, 23.2vw, 218px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-content {
  --detail-content-width: min(calc(var(--stage-width) * 0.7), 659px);

  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  align-content: start;
  gap: clamp(9px, 1.65vw, 16px);
  width: var(--detail-content-width);
  margin: 0 auto;
  padding: clamp(2px, 0.6vw, 6px) 0 clamp(16px, 2.8vw, 27px);
}

.work-detail-cover {
  display: grid;
  place-items: center;
  width: 100%;
  aspect-ratio: 712 / 484;
  padding: 3.8% 4%;
  margin: 0;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-state {
  width: 100%;
  padding: clamp(34px, 7vw, 66px) clamp(20px, 4vw, 38px);
  margin: clamp(80px, 16vw, 150px) 0 0;
  color: #071962;
  font-size: clamp(24px, 5vw, 48px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  background: rgba(255, 247, 217, 0.94);
  border: 4px solid #071962;
  border-radius: 18px;
  box-shadow: 0 8px 0 #071962;
}

.work-detail-state--error {
  color: #b31616;
}

.work-detail-cover__viewport {
  position: relative;
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  overflow: hidden;
  background: rgba(255, 255, 255, 0.36);
  border-radius: clamp(8px, 1.6vw, 16px);
}

.work-detail-cover__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-cover__empty {
  color: #1265ff;
  font-size: clamp(22px, 4.5vw, 42px);
  font-weight: 900;
  text-shadow: 0 2px 0 rgba(255, 255, 255, 0.82);
}

.work-detail-votes {
  display: flex;
  align-items: center;
  justify-content: space-between;
  width: 98%;
  aspect-ratio: 704 / 121;
  padding: 0 11% 0 12%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-votes__label {
  color: #071962;
  font-size: clamp(20px, 4vw, 38px);
  font-weight: 900;
}

.work-detail-votes__count {
  color: #f28c00;
  font-size: clamp(34px, 6.4vw, 60px);
  font-weight: 900;
  line-height: 1;
}

.work-detail-info {
  display: grid;
  align-content: start;
  gap: clamp(8px, 1.55vw, 15px);
  width: 98%;
  aspect-ratio: 706 / 708;
  padding: 5.6% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-info__row {
  display: grid;
  grid-template-columns: 29% minmax(0, 1fr);
  align-items: center;
  width: 100%;
  aspect-ratio: 622 / 86;
  padding: 0 6%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-info__row--large {
  align-items: start;
  aspect-ratio: 650 / 188;
  padding-top: 4.2%;
}

.work-detail-info__label,
.work-detail-info__value {
  overflow: hidden;
  color: #071962;
  font-size: clamp(15px, 3vw, 28px);
  font-weight: 900;
  line-height: 1.25;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.work-detail-info__value {
  color: #1265ff;
}

.work-detail-info__row--large .work-detail-info__value {
  display: -webkit-box;
  white-space: normal;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 4;
}

.work-detail-actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(24px, 4.2vw, 40px);
  width: 98%;
  align-items: end;
}

.work-detail-action {
  position: relative;
  display: block;
  width: 100%;
  aspect-ratio: 390 / 120;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.work-detail-action__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-action__text {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: #ffffff;
  padding-bottom: 0.04em;
  font-size: clamp(24px, 4.8vw, 44px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    3px 0 0 #000000,
    -3px 0 0 #000000,
    0 3px 0 #000000,
    0 -3px 0 #000000,
    0 5px 0 rgba(0, 0, 0, 0.35);
}

.work-detail-action--vote .work-detail-action__text {
  color: #ffffff;
}

.work-detail-action:disabled {
  cursor: pointer;
  filter: none;
  opacity: 1;
}

.work-detail-action:active {
  transform: translateY(2px) scale(0.99);
}

.work-detail-action:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.work-detail-vote-dialog {
  position: absolute;
  inset: 0;
  z-index: 30;
  display: grid;
  place-items: center;
  padding: clamp(20px, 5vw, 48px);
}

.work-detail-vote-dialog__backdrop {
  position: absolute;
  inset: 0;
  background: rgba(0, 20, 74, 0.45);
}

.work-detail-vote-dialog__panel {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.82), 660px);
  filter: drop-shadow(0 clamp(10px, 2.8vw, 26px) clamp(20px, 5vw, 46px) rgba(0, 22, 97, 0.36));
}

.work-detail-vote-dialog__bg {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-vote-dialog__icon {
  position: absolute;
  top: 20%;
  left: 50%;
  width: 22.5%;
  height: auto;
  image-rendering: pixelated;
  transform: translateX(-50%);
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-vote-dialog__title {
  position: absolute;
  top: 43%;
  right: 10%;
  left: 10%;
  margin: 0;
  color: #071962;
  font-size: clamp(32px, 7vw, 66px);
  font-weight: 900;
  line-height: 1.1;
  text-align: center;
}

.work-detail-vote-dialog__confirm {
  position: absolute;
  right: 19%;
  bottom: 7%;
  left: 19%;
  display: block;
  height: 18%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.work-detail-vote-dialog__confirm-bg,
.work-detail-vote-dialog__confirm-text {
  position: absolute;
  inset: 0;
}

.work-detail-vote-dialog__confirm-bg {
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-vote-dialog__confirm-text {
  display: grid;
  place-items: center;
  color: #ffffff;
  font-size: clamp(26px, 5.4vw, 50px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    3px 0 0 #000000,
    -3px 0 0 #000000,
    0 3px 0 #000000,
    0 -3px 0 #000000,
    0 5px 0 rgba(0, 0, 0, 0.35);
}

.work-detail-vote-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

@media (min-aspect-ratio: 3 / 4) {
  .work-detail-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .work-detail-content {
    gap: clamp(8px, 1.6vw, 15px);
    --detail-content-width: min(calc(var(--stage-width) * 0.68), 640px);
  }

  .work-detail-info {
    gap: clamp(6px, 1.15vw, 11px);
    padding-top: 5.2%;
    padding-bottom: 5.2%;
  }
}
</style>
