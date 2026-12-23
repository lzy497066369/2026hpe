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
import promptTextBgUrl from '@/assets/image/release-work/zuopinmiaoshu-2.png'
import votesBgUrl from '@/assets/image/work-detail/votes-bg.png'
import voteSuccessIconUrl from '@/assets/image/work-detail/votes-icon.png'
import WorkAudioTurntable from '@/components/business/works/WorkAudioTurntable.vue'
import WorkVideoPreview from '@/components/business/works/WorkVideoPreview.vue'
import { useStableViewport } from '@/composables/useStableViewport'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkType } from '@/types/work'
import { ACTIVITY_ENDED_MESSAGE, isActivityEnded } from '@/utils/activityDeadline'
import { resolveWorkMedia } from '@/utils/workMedia'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'

interface DetailWork {
  id: string
  serial?: number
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
  coverMimeType?: string
  contentUrl?: string
  contentMimeType?: string
}

interface InfoRow {
  label: string
  value: string
  large?: boolean
  variant?: 'description' | 'prompt'
}

const router = useRouter()
const route = useRoute()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const isVoting = shallowRef(false)
const loadError = shallowRef('')
const voteSucceeded = shallowRef(false)
const { isCompactHeight, isWideAspect, viewportStyle } = useStableViewport()

const work = computed<DetailWork | null>(() => {
  const selected = activityStore.selectedWork
  const listWork = selected ? activityStore.works.find((item) => item.id === selected.id) : null
  const current = selected ? { ...listWork, ...selected } : null

  if (!current) {
    return null
  }

  return {
    id: current.id,
    serial: current.serial,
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
    coverMimeType: current.coverMimeType,
    contentUrl: current.contentUrl,
    contentMimeType: current.contentMimeType,
  }
})

const workMedia = computed(() => resolveWorkMedia(work.value ?? {}))
const serialLabel = computed(() => {
  if (!work.value) {
    return ''
  }

  const serial = work.value.serial ?? (Number(work.value.id) || 0)
  return serial.toString().padStart(3, '0')
})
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
      { label: '提示词', value: work.value.promptText, large: true, variant: 'prompt' },
    ]
  }

  return [...commonRows, { label: '作品描述', value: work.value.description, large: true, variant: 'description' }]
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

  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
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
  return type === 'ai' ? 'AI 创作' : '传统创作'
}

function goBack() {
  navigateBack(router)
}

function closeVoteSuccessDialog() {
  voteSucceeded.value = false
}

function rowBackground(row: InfoRow) {
  if (row.variant === 'prompt') {
    return promptTextBgUrl
  }

  return row.large ? descriptionBgUrl : infoItemBgUrl
}

</script>

<template>
  <main
    class="work-detail-page"
    :class="{
      'work-detail-page--compact': isCompactHeight,
      'work-detail-page--wide': isWideAspect,
    }"
    :aria-label="work?.type === 'ai' ? 'AI 创作作品详情' : '传统作品详情'"
    :style="{ ...viewportStyle, backgroundImage: `url(${bgUrl})` }"
  >
    <section class="work-detail-stage">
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
              v-if="workMedia && workMedia.kind === 'image'"
              class="work-detail-cover__image"
              :src="workMedia.displayUrl"
              :alt="work.title"
            />
            <WorkVideoPreview
              v-else-if="workMedia && workMedia.kind === 'video'"
              class="work-detail-cover__image"
              :src="workMedia.displayUrl"
              :poster="workMedia.posterUrl"
              :label="work.title"
            />
            <WorkAudioTurntable v-else-if="workMedia && workMedia.kind === 'audio'" class="work-detail-audio" :src="workMedia.displayUrl" />
            <span v-else class="work-detail-cover__empty">暂无作品图片</span>
            <span class="work-detail-cover__serial" aria-hidden="true">{{ serialLabel }}</span>
          </span>
        </figure>

        <div class="work-detail-votes" :style="{ backgroundImage: `url(${votesBgUrl})` }">
          <span class="work-detail-votes__label">获得票数</span>
          <strong class="work-detail-votes__count">{{ work.voteCount }}</strong>
        </div>

        <section
          class="work-detail-info"
          :class="{ 'work-detail-info--ai': work.type === 'ai' }"
          :style="{ backgroundImage: `url(${infoBgUrl})` }"
          aria-label="作品信息"
        >
          <div
            v-for="row in infoRows"
            :key="row.label"
            class="work-detail-info__row"
            :class="{ 'work-detail-info__row--large': row.large }"
            :style="{ backgroundImage: `url(${rowBackground(row)})` }"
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
            aria-label="返回"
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
  --work-detail-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--work-detail-height);
  overflow: hidden;
  overscroll-behavior: none;
  background:
    linear-gradient(180deg, #006bff 0%, #169eff 58%, #004fcc 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: var(--work-detail-height);
  margin: 0 auto;
  overflow: hidden;
}

.work-detail-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.work-detail-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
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
  min-height: 0;
  max-height: 100%;
  margin: 0 auto;
  padding: clamp(2px, 0.6vw, 6px) 0 clamp(16px, 2.8vw, 27px);
  overflow-x: hidden;
  overflow-y: auto;
  overscroll-behavior: contain;
  -webkit-overflow-scrolling: touch;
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
  font-size: clamp(24px, calc(var(--detail-content-width) * 0.071), 48px);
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
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.66), rgba(104, 223, 255, 0.2)),
    rgba(255, 255, 255, 0.38);
  border-radius: clamp(8px, 1.6vw, 16px);
}

.work-detail-cover__image {
  display: block;
  width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-audio {
  width: 100%;
  height: 100%;
}

.work-detail-cover__empty {
  color: #1265ff;
  font-size: clamp(22px, calc(var(--detail-content-width) * 0.064), 42px);
  font-weight: 900;
}

.work-detail-cover__serial {
  position: absolute;
  right: clamp(8px, calc(var(--detail-content-width) * 0.018), 14px);
  bottom: clamp(8px, calc(var(--detail-content-width) * 0.018), 14px);
  z-index: 4;
  display: grid;
  place-items: center;
  min-width: clamp(32px, calc(var(--detail-content-width) * 0.068), 45px);
  height: clamp(25px, calc(var(--detail-content-width) * 0.052), 35px);
  padding: 0 0.42em;
  color: #ffffff;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(15px, calc(var(--detail-content-width) * 0.035), 23px);
  font-weight: 950;
  line-height: 1;
  background: rgba(7, 25, 98, 0.78);
  border: 2px solid rgba(255, 255, 255, 0.82);
  border-radius: 999px;
  box-shadow: 0 2px 0 rgba(0, 0, 0, 0.22);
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
  font-size: clamp(20px, calc(var(--detail-content-width) * 0.057), 38px);
  font-weight: 900;
}

.work-detail-votes__count {
  color: #f28c00;
  font-size: clamp(34px, calc(var(--detail-content-width) * 0.091), 60px);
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

.work-detail-info--ai {
  gap: clamp(5px, 1vw, 10px);
  padding-top: 5.1%;
  padding-bottom: 5.1%;
}

.work-detail-info__row {
  display: grid;
  grid-template-columns: 31% minmax(0, 1fr);
  align-items: center;
  width: 100%;
  aspect-ratio: 622 / 86;
  padding: 0 6%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-info--ai .work-detail-info__row {
  aspect-ratio: 622 / 76;
}

.work-detail-info__row--large {
  align-items: start;
  aspect-ratio: 650 / 188;
  padding-top: 3%;
  padding-bottom: 3%;
}

.work-detail-info--ai .work-detail-info__row--large {
  aspect-ratio: 650 / 164;
  padding-top: 3.8%;
}

.work-detail-info__label,
.work-detail-info__value {
  color: #071962;
  font-size: clamp(15px, calc(var(--detail-content-width) * 0.040), 28px);
  font-weight: 900;
  line-height: 1.25;
  white-space: nowrap;
}

.work-detail-info__label {
  overflow: visible;
}

.work-detail-info__value {
  display: block;
  min-width: 0;
  overflow-x: auto;
  overflow-y: hidden;
  color: #1265ff;
  -ms-overflow-style: none;
  scrollbar-width: none;
  overscroll-behavior: contain;
  -webkit-overflow-scrolling: touch;
}

.work-detail-info__value::-webkit-scrollbar {
  display: none;
}

.work-detail-info__row--large .work-detail-info__value {
  align-self: stretch;
  height: 100%;
  padding-right: 0.3em;
  overflow-x: hidden;
  overflow-y: auto;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
  word-break: break-word;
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
  font-size: clamp(24px, calc(var(--detail-content-width) * 0.069), 44px);
  font-weight: 900;
  line-height: 1;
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
  width: min(calc(var(--stage-width) * 0.6), 660px);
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
  font-size: clamp(32px, calc(var(--stage-width) * 0.07), 66px);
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
  font-size: clamp(26px, calc(var(--stage-width) * 0.054), 50px);
  font-weight: 900;
  line-height: 1;
}

.work-detail-vote-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

.work-detail-page--compact .work-detail-content {
  --detail-content-width: min(calc(var(--stage-width) * 0.7), 640px);

  gap: clamp(8px, 1.6vw, 15px);
}

.work-detail-page--compact .work-detail-info {
  gap: clamp(6px, 1.15vw, 11px);
  padding-top: 5.2%;
  padding-bottom: 5.2%;
}
</style>
