<script setup lang="ts">
import { computed, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import infoBgUrl from '@/assets/image/common/info-bg.png'
import infoItemBgUrl from '@/assets/image/common/info-item-bg.png'
import infoItemLargeBgUrl from '@/assets/image/common/info-item-bg2.png'
import primaryButtonUrl from '@/assets/image/common/submit-buttom.png'
import workFrameUrl from '@/assets/image/common/work-frame.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/return-buttom.png'
import confirmVotingUrl from '@/assets/image/work-detail/confirm-voting.png'
import votesBgUrl from '@/assets/image/work-detail/votes-bg.png'
import workCoverUrl from '@/assets/image/talent-competition/work-lishi.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkType } from '@/types/work'

interface DetailWork {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName: string
  promptText: string
  voteCount: number
}

interface InfoRow {
  label: string
  value: string
  large?: boolean
}

const router = useRouter()
const activityStore = useActivityStore()
const showVoteDialog = shallowRef(false)
const fallbackVoteDelta = shallowRef(0)

const fallbackWork = computed<DetailWork>(() => ({
  id: 'default-work',
  type: 'traditional',
  group: 'children',
  title: '像素音乐家',
  description: '这是一段作品描述',
  toolName: '这是一个创作工具',
  promptText: '这是一段作品提示词',
  voteCount: 9999,
}))

const work = computed<DetailWork>(() => {
  const selected = activityStore.selectedWork
  const current = selected
    ? (activityStore.works.find((item) => item.id === selected.id) ?? selected)
    : null

  if (!current) {
    return {
      ...fallbackWork.value,
      voteCount: fallbackWork.value.voteCount + fallbackVoteDelta.value,
    }
  }

  return {
    id: current.id,
    type: current.type,
    group: current.group,
    title: current.title,
    description: current.description,
    toolName: current.toolName || '未填写',
    promptText: current.promptText || '未填写',
    voteCount: current.voteCount,
  }
})

const infoRows = computed<InfoRow[]>(() => {
  const commonRows: InfoRow[] = [
    { label: '标题', value: work.value.title },
    { label: '分组', value: groupLabel(work.value.group) },
    { label: '分类', value: typeLabel(work.value.type) },
  ]

  if (work.value.type === 'ai') {
    return [
      ...commonRows,
      { label: '创作工具', value: work.value.toolName },
      { label: '提示词', value: work.value.promptText, large: true },
    ]
  }

  return [...commonRows, { label: '描述', value: work.value.description, large: true }]
})

function groupLabel(group: WorkGroup) {
  return group === 'children' ? '儿童组' : '员工组'
}

function typeLabel(type: WorkType) {
  return type === 'ai' ? 'AI创作' : '传统创作'
}

function openVoteDialog() {
  showVoteDialog.value = true
}

function closeVoteDialog() {
  showVoteDialog.value = false
}

function confirmVote() {
  const voted = activityStore.vote(work.value.id)
  if (voted && work.value.id === fallbackWork.value.id) {
    fallbackVoteDelta.value += 1
  }
  closeVoteDialog()
}

function goBack() {
  const previousPath = window.history.state?.back
  if (typeof previousPath === 'string' && previousPath.startsWith('/works/home')) {
    void router.back()
    return
  }

  void router.replace('/works/home')
}
</script>

<template>
  <main class="work-detail-page" :aria-label="work.type === 'ai' ? 'AI作品详情' : '传统作品详情'">
    <section class="work-detail-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="work-detail-header">
        <img class="work-detail-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="work-detail-content">
        <figure class="work-detail-cover" :style="{ backgroundImage: `url(${workFrameUrl})` }">
          <span class="work-detail-cover__viewport">
            <img class="work-detail-cover__image" :src="workCoverUrl" :alt="work.title" />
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
            :style="{ backgroundImage: `url(${row.large ? infoItemLargeBgUrl : infoItemBgUrl})` }"
          >
            <span class="work-detail-info__label">{{ row.label }}</span>
            <span class="work-detail-info__value">{{ row.value }}</span>
          </div>
        </section>

        <button
          class="work-detail-action work-detail-action--vote"
          type="button"
          :style="{ backgroundImage: `url(${primaryButtonUrl})` }"
          aria-label="投票"
          @click="openVoteDialog"
        >
          投票
        </button>

        <button class="work-detail-action" type="button" aria-label="返回才艺大赛首页" @click="goBack">
          <img :src="returnButtonUrl" alt="" aria-hidden="true" />
        </button>
      </section>

      <div v-if="showVoteDialog" class="work-detail-dialog" role="dialog" aria-modal="true" aria-label="确认投票">
        <button class="work-detail-dialog__backdrop" type="button" aria-label="关闭确认投票" @click="closeVoteDialog" />
        <section class="work-detail-dialog__panel">
          <img class="work-detail-dialog__image" :src="confirmVotingUrl" alt="" aria-hidden="true" />
          <p class="work-detail-dialog__text">确认给{{ work.title }}投票?</p>
          <button class="work-detail-dialog__confirm" type="button" aria-label="确定投票" @click="confirmVote" />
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
  --detail-content-width: min(calc(var(--stage-width) * 0.68), 640px);

  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  align-content: start;
  gap: clamp(13px, 2.4vw, 23px);
  width: var(--detail-content-width);
  margin: 0 auto;
  padding: clamp(6px, 1.1vw, 12px) 0 clamp(20px, 3.5vw, 34px);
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

.work-detail-cover__viewport {
  position: relative;
  display: block;
  width: 100%;
  height: 100%;
  overflow: hidden;
}

.work-detail-cover__image {
  position: absolute;
  top: 0;
  left: 50%;
  display: block;
  width: 138%;
  max-width: none;
  height: auto;
  transform: translateX(-50%);
  user-select: none;
  -webkit-user-drag: none;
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
  gap: clamp(10px, 2vw, 18px);
  width: 98%;
  aspect-ratio: 706 / 708;
  padding: 6.4% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-info__row {
  display: grid;
  grid-template-columns: 26% minmax(0, 1fr);
  align-items: center;
  width: 100%;
  aspect-ratio: 622 / 102;
  padding: 0 6%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-detail-info__row--large {
  align-items: start;
  aspect-ratio: 622 / 164;
  padding-top: 4.6%;
}

.work-detail-info__label,
.work-detail-info__value {
  overflow: hidden;
  color: #071962;
  font-size: clamp(17px, 3.4vw, 32px);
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
  -webkit-line-clamp: 3;
}

.work-detail-action {
  width: min(calc(var(--stage-width) * 0.6), 424px);
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.work-detail-action--vote {
  width: min(calc(var(--stage-width) * 0.6), 433px);
  aspect-ratio: 636 / 130;
  color: #3c2100;
  font-size: clamp(24px, 4.8vw, 44px);
  font-weight: 900;
  line-height: 1;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  text-shadow:
    0 2px 0 rgba(255, 255, 255, 0.6),
    0 0 8px rgba(255, 255, 255, 0.45);
}

.work-detail-action:active {
  transform: translateY(2px) scale(0.99);
}

.work-detail-action:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.work-detail-action img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
  padding: clamp(22px, 7vw, 66px);
}

.work-detail-dialog__backdrop {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 16, 55, 0.62);
  border: 0;
}

.work-detail-dialog__panel {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.76), 644px);
}

.work-detail-dialog__image {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-detail-dialog__text {
  position: absolute;
  top: 42%;
  right: 10%;
  left: 10%;
  padding: 0;
  margin: 0;
  overflow: hidden;
  color: #08216f;
  font-size: clamp(22px, 3.8vw, 34px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  text-overflow: ellipsis;
  white-space: nowrap;
  text-shadow:
    0 2px 0 rgba(255, 255, 255, 0.9),
    0 0 8px rgba(255, 255, 255, 0.75);
}

.work-detail-dialog__confirm {
  position: absolute;
  right: 14.5%;
  bottom: 11.5%;
  left: 14.5%;
  height: 26%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

@media (min-aspect-ratio: 3 / 4) {
  .work-detail-stage {
    --stage-width: min(calc(100dvh * 941 / 1670), 941px);
  }
}

@media (max-height: 720px) {
  .work-detail-content {
    gap: clamp(8px, 1.6vw, 15px);
    --detail-content-width: min(calc(var(--stage-width) * 0.64), 610px);
  }

  .work-detail-info {
    gap: clamp(7px, 1.4vw, 12px);
    padding-top: 5%;
    padding-bottom: 5%;
  }
}
</style>
