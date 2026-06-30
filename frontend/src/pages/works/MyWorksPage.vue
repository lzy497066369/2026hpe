<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import workFrameUrl from '@/assets/image/common/work-frame.png'
import infoPanelUrl from '@/assets/image/common/info-bg.png'
import infoItemUrl from '@/assets/image/common/info-item-bg.png'
import infoTextareaUrl from '@/assets/image/common/info-item-bg2.png'
import backButtonBgUrl from '@/assets/image/common/buttom-bg-5.png'
import editButtonBgUrl from '@/assets/image/common/buttom-bg.png'
import multiEditButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import multiReturnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import workInfoBgUrl from '@/assets/image/my-work/info-bg.png'
import duoWorkInfoBgUrl from '@/assets/image/my-work/duo-info-bg.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkItem } from '@/types/work'
import { getAppErrorMessage, showAppError } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const loadError = shallowRef('')
const failedCoverIds = shallowRef<string[]>([])

const works = computed(() => activityStore.works)
const singleWork = computed(() => (works.value.length === 1 ? works.value[0] : null))
const hasMultipleWorks = computed(() => works.value.length > 1)

onMounted(() => {
  void loadMyWorks()
})

async function loadMyWorks() {
  isLoading.value = true
  loadError.value = ''

  try {
    await activityStore.loadMyWorks({ page: 1, pageSize: 20 })
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '我的作品加载失败，请稍后重试')
    showAppError(loadError.value)
  } finally {
    isLoading.value = false
  }
}

function statusLabel(status: WorkItem['auditStatus']) {
  if (status === 'approved') {
    return '审核通过'
  }

  if (status === 'rejected') {
    return '审核未通过'
  }

  return '审核中'
}

function typeLabel(work: WorkItem) {
  return work.type === 'ai' ? '智能创作' : '传统创作'
}

function groupLabel(work: WorkItem) {
  return work.group === 'children' ? '儿童组' : '员工组'
}

function coverSrc(work: WorkItem) {
  return work.coverUrl || work.contentUrl || ''
}

function shouldShowCover(work: WorkItem) {
  return Boolean(coverSrc(work)) && !failedCoverIds.value.includes(work.id)
}

function markCoverFailed(work: WorkItem) {
  if (failedCoverIds.value.includes(work.id)) {
    return
  }

  failedCoverIds.value = [...failedCoverIds.value, work.id]
}

function openWork(work: WorkItem) {
  activityStore.selectWorkForDetail(work)
  void router.push(`/works/detail/${work.type}/${work.id}`)
}

function editWork(work: WorkItem) {
  activityStore.selectWorkForDetail(work)
  void router.push(`/works/edit/${work.type}/${work.id}`)
}

function go(path: string) {
  void router.push(path)
}
</script>

<template>
  <main class="my-works-page" aria-label="我的作品">
    <section class="my-works-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="my-works-header">
        <img class="my-works-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="my-works-content">
        <p v-if="isLoading" class="my-works-state">作品加载中...</p>
        <p v-else-if="loadError" class="my-works-state my-works-state--error" role="alert">{{ loadError }}</p>
        <p v-else-if="works.length === 0" class="my-works-state">暂未上传作品，先去发布你的创作吧。</p>

        <section v-else-if="singleWork" class="my-works-single" aria-label="单个作品信息">
          <div class="my-works-single__frame" :style="{ backgroundImage: `url(${workFrameUrl})` }">
            <img
              v-if="shouldShowCover(singleWork)"
              class="my-works-single__cover"
              :src="coverSrc(singleWork)"
              alt=""
              aria-hidden="true"
              @error="markCoverFailed(singleWork)"
            />
            <div v-else class="my-works-single__cover-fallback" aria-hidden="true">暂无图片</div>
          </div>

          <div class="my-works-votes" :style="{ backgroundImage: `url(${infoItemUrl})` }">
            <span>获得票数</span>
            <strong>{{ singleWork.voteCount }}</strong>
          </div>

          <section
            class="my-works-detail"
            :class="{ 'my-works-detail--ai': singleWork.type === 'ai' }"
            :style="{ backgroundImage: `url(${infoPanelUrl})` }"
            aria-label="作品详情"
          >
            <div class="my-works-detail__row" :style="{ backgroundImage: `url(${infoItemUrl})` }">
              <span>作品标题</span>
              <strong>{{ singleWork.title || '未填写' }}</strong>
            </div>
            <div class="my-works-detail__row" :style="{ backgroundImage: `url(${infoItemUrl})` }">
              <span>作品分组</span>
              <strong>{{ groupLabel(singleWork) }}</strong>
            </div>
            <div class="my-works-detail__row" :style="{ backgroundImage: `url(${infoItemUrl})` }">
              <span>作品分类</span>
              <strong>{{ typeLabel(singleWork) }}</strong>
            </div>
            <div
              v-if="singleWork.type === 'ai'"
              class="my-works-detail__row"
              :style="{ backgroundImage: `url(${infoItemUrl})` }"
            >
              <span>创作工具</span>
              <strong>{{ singleWork.toolName || '未填写' }}</strong>
            </div>
            <div class="my-works-detail__row my-works-detail__row--large" :style="{ backgroundImage: `url(${infoTextareaUrl})` }">
              <span>{{ singleWork.type === 'ai' ? '提示词' : '作品描述' }}</span>
              <strong>{{ singleWork.type === 'ai' ? singleWork.promptText || '未填写' : singleWork.description || '未填写' }}</strong>
            </div>
          </section>

          <div class="my-works-single-actions">
            <button class="my-works-single-actions__return" type="button" aria-label="返回首页" @click="go('/home')">
              <span class="my-works-single-actions__bg" :style="{ backgroundImage: `url(${backButtonBgUrl})` }" />
              <span class="my-works-single-actions__text">返回</span>
            </button>
            <button class="my-works-single-actions__edit" type="button" aria-label="编辑作品信息" @click="editWork(singleWork)">
              <span class="my-works-single-actions__bg" :style="{ backgroundImage: `url(${editButtonBgUrl})` }" />
              <span class="my-works-single-actions__text">编辑信息</span>
            </button>
          </div>
        </section>

        <section v-else-if="hasMultipleWorks" class="my-works-multiple" aria-label="多个作品列表">
          <article
            v-for="work in works"
            :key="work.id"
            class="my-works-card"
            :style="{ backgroundImage: `url(${duoWorkInfoBgUrl})` }"
          >
            <div class="my-works-card__cover-wrap">
              <img
                v-if="shouldShowCover(work)"
                class="my-works-card__cover"
                :src="coverSrc(work)"
                alt=""
                aria-hidden="true"
                @error="markCoverFailed(work)"
              />
              <div v-else class="my-works-card__cover-fallback" aria-hidden="true">
                暂无图片
              </div>
            </div>
            <div class="my-works-card__body">
              <span>获得票数</span>
              <strong>{{ work.voteCount }}</strong>
            </div>
            <button
              class="my-works-card__button"
              type="button"
              :style="{ backgroundImage: `url(${multiEditButtonUrl})` }"
              @click="editWork(work)"
            >
              编辑信息
            </button>
          </article>
        </section>
      </section>

      <footer v-if="hasMultipleWorks" class="my-works-actions">
        <button class="my-works-return" type="button" @click="go('/home')">
          <span class="my-works-return__bg" :style="{ backgroundImage: `url(${multiReturnButtonUrl})` }" />
          <span>返回首页</span>
        </button>
      </footer>
    </section>
  </main>
</template>

<style scoped>
.my-works-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #006bff 0%, #159bff 56%, #004fc8 100%);
}

.my-works-stage {
  --stage-width: min(100vw, 941px);
  --content-width: min(calc(var(--stage-width) * 0.75), 706px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr) auto;
  justify-items: center;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.my-works-header {
  position: relative;
  z-index: 2;
  width: 100%;
  box-sizing: border-box;
  padding: clamp(24px, 4.8vw, 45px) clamp(30px, 5.4vw, 51px) 0;
}

.my-works-header__logo {
  display: block;
  width: clamp(116px, 23.2vw, 218px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.my-works-content {
  position: relative;
  z-index: 2;
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  justify-items: center;
  align-content: start;
  gap: clamp(13px, 2.4vw, 23px);
  width: var(--content-width);
  max-width: calc(var(--stage-width) - clamp(22px, 4.8vw, 45px));
  box-sizing: border-box;
  justify-self: center;
  min-height: 0;
  margin: 0 auto;
  overflow: visible;
  padding: clamp(6px, 1.1vw, 12px) 0 clamp(20px, 3.5vw, 34px);
}

.my-works-single {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  align-content: start;
  grid-template-rows: auto auto auto auto;
  justify-items: center;
  gap: inherit;
  width: 100%;
  max-width: 100%;
  min-width: 0;
  min-height: 0;
}

.my-works-single__frame {
  position: relative;
  display: grid;
  place-items: center;
  width: 100%;
  max-width: 100%;
  min-width: 0;
  aspect-ratio: 712 / 484;
  min-height: 0;
  box-sizing: border-box;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-works-single__cover {
  position: absolute;
  top: 4%;
  left: 4.4%;
  display: block;
  width: 91.2%;
  height: 92%;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.my-works-single__cover-fallback {
  position: absolute;
  top: 4%;
  left: 4.4%;
  display: grid;
  place-items: center;
  width: 91.2%;
  height: 92%;
  color: #ffffff;
  font-size: clamp(28px, 5vw, 46px);
  font-weight: 900;
  letter-spacing: 0.08em;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.12), rgba(104, 223, 255, 0.24)),
    rgba(0, 47, 160, 0.75);
  text-shadow: 0 3px 0 #071962;
}

.my-works-votes,
.my-works-detail__row {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  align-items: center;
  box-sizing: border-box;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-works-votes {
  grid-template-columns: minmax(0, 1fr) auto;
  width: 98%;
  max-width: 100%;
  min-width: 0;
  aspect-ratio: 704 / 121;
  padding: 0 11% 0 12%;
}

.my-works-votes span,
.my-works-votes strong,
.my-works-detail__row span,
.my-works-detail__row strong {
  font-size: clamp(18px, 3.6vw, 36px);
  font-weight: 900;
  line-height: 1.15;
}

.my-works-votes strong {
  color: #f28a00;
  font-size: clamp(35px, 7vw, 66px);
}

.my-works-detail {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  align-content: start;
  gap: clamp(10px, 2vw, 18px);
  width: 98%;
  max-width: 100%;
  min-width: 0;
  min-height: 0;
  aspect-ratio: 706 / 708;
  box-sizing: border-box;
  padding: 6.4% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-works-detail--ai {
  gap: clamp(7px, 1.4vw, 12px);
  padding-top: 5%;
  padding-bottom: 5%;
}

.my-works-detail__row {
  min-height: 0;
  min-width: 0;
  width: 100%;
  max-width: 100%;
  aspect-ratio: 622 / 102;
  height: auto;
  padding: 0 6%;
  column-gap: clamp(14px, 2.8vw, 26px);
}

.my-works-detail__row--large {
  align-items: start;
  height: auto;
  min-height: 0;
  aspect-ratio: 622 / 164;
  padding-top: 4.6%;
}

.my-works-detail__row strong {
  min-width: 0;
  overflow: hidden;
  color: #1265ff;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.my-works-detail__row--large strong {
  display: -webkit-box;
  white-space: normal;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
}

.my-works-single-actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(24px, 4.2vw, 40px);
  align-items: end;
  width: min(98%, 646px);
  max-width: 100%;
  min-width: 0;
  padding-top: clamp(2px, 0.6vw, 8px);
}

.my-works-single-actions__return,
.my-works-single-actions__edit {
  position: relative;
  display: block;
  width: 100%;
  aspect-ratio: 390 / 120;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  min-width: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-works-single-actions__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-works-single-actions__text {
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

.my-works-single-actions__return:active,
.my-works-single-actions__edit:active {
  transform: translateY(2px) scale(0.99);
}

.my-works-single-actions__return:hover,
.my-works-single-actions__edit:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.my-works-multiple {
  display: grid;
  align-content: start;
  justify-items: center;
  gap: clamp(16px, 3.6vw, 34px);
  width: 100%;
  min-height: 0;
  max-height: calc(100dvh - clamp(88px, 14vw, 132px) - clamp(64px, 9vw, 88px));
  overflow-x: hidden;
  overflow-y: auto;
  padding: clamp(2px, 0.6vw, 6px) 0 clamp(6px, 1.2vw, 12px);
  scrollbar-color: rgba(255, 255, 255, 0.78) rgba(7, 25, 98, 0.3);
  scrollbar-width: thin;
}

.my-works-multiple::-webkit-scrollbar {
  width: 6px;
}

.my-works-multiple::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.78);
  border-radius: 999px;
}

.my-works-multiple::-webkit-scrollbar-track {
  background: rgba(7, 25, 98, 0.3);
  border-radius: 999px;
}

.my-works-card {
  --card-image-top: 8.8%;
  --card-image-left: 6.3%;
  --card-image-width: 87.4%;
  --card-image-height: 50%;
  --card-vote-top: 63%;
  --card-vote-left: 6.7%;
  --card-vote-width: 86.6%;
  --card-vote-height: 15.6%;
  --card-button-left: 7.8%;
  --card-button-bottom: 5.1%;
  --card-button-width: 84.4%;
  --card-button-height: 11.7%;

  position: relative;
  display: block;
  width: min(100%, 614px);
  max-width: 100%;
  aspect-ratio: 614 / 643;
  box-sizing: border-box;
  padding: 0;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.my-works-card__cover-wrap {
  position: absolute;
  top: var(--card-image-top);
  left: var(--card-image-left);
  display: grid;
  place-items: center;
  width: var(--card-image-width);
  height: var(--card-image-height);
  overflow: hidden;
  background: rgba(255, 255, 255, 0.22);
  border-radius: clamp(6px, 1.3vw, 12px);
}

.my-works-card__cover {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.my-works-card__cover-fallback {
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  color: #1265ff;
  font-size: clamp(28px, 5vw, 46px);
  font-weight: 900;
  letter-spacing: 0.08em;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.7), rgba(104, 223, 255, 0.28)),
    repeating-linear-gradient(45deg, rgba(18, 101, 255, 0.12) 0 8px, transparent 8px 16px);
}

.my-works-card__body {
  position: absolute;
  top: var(--card-vote-top);
  left: var(--card-vote-left);
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  align-items: center;
  width: var(--card-vote-width);
  height: var(--card-vote-height);
  box-sizing: border-box;
  padding: 0 5.4%;
  font-weight: 900;
  background: transparent;
  border: 0;
}

.my-works-card__body strong {
  color: #f28a00;
  font-size: clamp(25px, 5.2vw, 49px);
  line-height: 1;
}

.my-works-card__body span {
  color: #071962;
  font-size: clamp(18px, 3.6vw, 34px);
  line-height: 1;
}

.my-works-card__button {
  position: absolute;
  bottom: var(--card-button-bottom);
  left: var(--card-button-left);
  display: grid;
  place-items: center;
  width: var(--card-button-width);
  height: var(--card-button-height);
  padding: 0 0 0.08em;
  color: #ffffff;
  font-size: clamp(22px, 4.3vw, 41px);
  font-weight: 900;
  letter-spacing: 0.04em;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    3px 0 0 #000000,
    -3px 0 0 #000000,
    0 3px 0 #000000,
    0 -3px 0 #000000,
    0 5px 0 rgba(0, 0, 0, 0.35);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-works-card__button:active {
  transform: translateY(2px) scale(0.99);
}

.my-works-card__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.my-works-state {
  color: #071962;
  background: rgba(255, 247, 217, 0.94);
  border: 4px solid #071962;
  border-radius: 18px;
  box-shadow: 0 8px 0 #071962;
}

.my-works-state {
  padding: clamp(38px, 7vw, 70px) clamp(22px, 4vw, 40px);
  margin: clamp(40px, 8vw, 74px) 0 0;
  font-size: clamp(24px, 5vw, 48px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
}

.my-works-state--error {
  color: #b31616;
}

.my-works-actions {
  position: relative;
  z-index: 2;
  display: grid;
  width: var(--content-width);
  max-width: calc(var(--stage-width) - clamp(52px, 10vw, 94px));
  box-sizing: border-box;
  justify-self: center;
  padding: clamp(12px, 2.5vw, 23px) 0 clamp(42px, 6.4vw, 60px);
}

.my-works-return {
  position: relative;
  display: block;
  width: min(100%, 614px);
  aspect-ratio: 518 / 97;
  justify-self: center;
  padding: 0;
  cursor: pointer;
  background-color: transparent;
  border: 0;
}

.my-works-return__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.my-works-return span {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: #ffffff;
  font-size: clamp(27px, 5.7vw, 54px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    2px 0 0 #000000,
    -2px 0 0 #000000,
    0 2px 0 #000000,
    0 -2px 0 #000000,
    0 4px 0 rgba(0, 0, 0, 0.35);
}

@media (min-aspect-ratio: 3 / 4) {
  .my-works-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 760px) {
  .my-works-stage {
    --content-width: min(calc(var(--stage-width) * 0.75), 706px);
  }

  .my-works-single {
    gap: clamp(8px, 1.6vw, 15px);
  }

  .my-works-detail {
    gap: clamp(7px, 1.4vw, 12px);
    padding-top: 5%;
    padding-bottom: 5%;
  }

  .my-works-single-actions {
    padding-top: 0;
  }

  .my-works-multiple {
    max-height: calc(100dvh - clamp(76px, 12vw, 112px) - clamp(54px, 8vw, 78px));
  }
}
</style>
