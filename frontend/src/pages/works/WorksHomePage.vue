<script setup lang="ts">
import { computed, onMounted, shallowRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/talent-competition/bg.png'
import buttonBlueBgUrl from '@/assets/image/common/buttom-bg-5.png'
import buttonCenterBgUrl from '@/assets/image/common/buttom-bg.png'
import buttonPurpleBgUrl from '@/assets/image/common/buttom-bg-6.png'
import pullDownBgUrl from '@/assets/image/talent-competition/pull-down-bg.png'
import pullDownUrl from '@/assets/image/talent-competition/pull-down.png'
import searchBgUrl from '@/assets/image/talent-competition/search-bg.png'
import searchIconUrl from '@/assets/image/talent-competition/search-icon.png'
import workBorderUrl from '@/assets/image/talent-competition/work-border-buttom.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { getAppErrorMessage, showAppError } from '@/utils/message'

type CategoryFilter = 'all' | WorkType
type GroupFilter = 'all' | WorkGroup

interface WorkCard {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  employeeNo?: string
  authorName?: string
  voteCount: number
  coverUrl?: string
  contentUrl?: string
}

const categoryOptions: Array<{ label: string; value: CategoryFilter }> = [
  { label: '全部', value: 'all' },
  { label: '智能创作', value: 'ai' },
  { label: '传统创作', value: 'traditional' },
]

const groupOptions: Array<{ label: string; value: GroupFilter }> = [
  { label: '全部', value: 'all' },
  { label: '儿童组', value: 'children' },
  { label: '员工组', value: 'employee' },
]

const router = useRouter()
const activityStore = useActivityStore()
const searchKeyword = shallowRef('')
const categoryFilter = shallowRef<CategoryFilter>('all')
const groupFilter = shallowRef<GroupFilter>('all')
const isLoading = shallowRef(false)
const isLoadingMore = shallowRef(false)
const loadError = shallowRef('')
const page = shallowRef(1)
const pageSize = 10
const hasMore = shallowRef(false)
const total = shallowRef(0)
const loadMoreError = shallowRef('')

const works = computed<WorkCard[]>(() => activityStore.works.map(toWorkCard))
const categoryFilterLabel = computed(() =>
  categoryFilter.value === 'all'
    ? '作品类别'
    : categoryOptions.find((item) => item.value === categoryFilter.value)?.label,
)
const groupFilterLabel = computed(() =>
  groupFilter.value === 'all'
    ? '作品分组'
    : groupOptions.find((item) => item.value === groupFilter.value)?.label,
)

onMounted(() => {
  void loadWorks({ reset: true })
})

watch([categoryFilter, groupFilter], () => {
  void loadWorks({ reset: true })
})

let searchTimer: number | undefined
watch(searchKeyword, () => {
  if (searchTimer !== undefined) {
    window.clearTimeout(searchTimer)
  }
  searchTimer = window.setTimeout(() => {
    void loadWorks({ reset: true })
  }, 300)
})

async function loadWorks(options: { reset?: boolean; append?: boolean } = {}) {
  if (options.append) {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) {
      return
    }
    isLoadingMore.value = true
    loadMoreError.value = ''
  } else {
    isLoading.value = true
    loadError.value = ''
    loadMoreError.value = ''
    page.value = 1
    hasMore.value = false
    total.value = 0
  }

  const nextPage = options.append ? page.value + 1 : 1

  try {
    const result = await activityStore.loadWorks({
      page: nextPage,
      pageSize,
      type: categoryFilter.value === 'all' ? undefined : categoryFilter.value,
      group: groupFilter.value === 'all' ? undefined : groupFilter.value,
      keyword: searchKeyword.value.trim() || undefined,
      append: options.append,
    })
    page.value = result.pagination.page
    hasMore.value = result.pagination.hasMore
    total.value = result.pagination.total
  } catch (error) {
    const message = getAppErrorMessage(error, '作品加载失败，请稍后重试')
    if (options.append) {
      loadMoreError.value = message
      showAppError(message)
    } else {
      loadError.value = message
      showAppError(loadError.value)
    }
  } finally {
    if (options.append) {
      isLoadingMore.value = false
    } else {
      isLoading.value = false
    }
  }
}

function handleListScroll(event: Event) {
  const target = event.currentTarget
  if (!(target instanceof HTMLElement)) {
    return
  }

  const distanceToBottom = target.scrollHeight - target.scrollTop - target.clientHeight
  if (distanceToBottom <= 80) {
    void loadWorks({ append: true })
  }
}

function retryLoadMore() {
  void loadWorks({ append: true })
}

function toWorkCard(work: WorkItem): WorkCard {
  return {
    id: work.id,
    type: work.type,
    group: work.group,
    title: work.title,
    description: work.description,
    employeeNo: work.employeeNo,
    authorName: work.authorName,
    voteCount: work.voteCount,
    coverUrl: work.coverUrl,
    contentUrl: work.contentUrl,
  }
}

function workImageSrc(work: WorkCard) {
  return work.coverUrl || work.contentUrl || ''
}

function openWork(work: WorkCard) {
  activityStore.selectWorkForDetail(work)
  void router.push(`/works/detail/${work.type}/${work.id}`)
}

function uploadWork() {
  void router.push('/works/submit/traditional')
}

function goHome() {
  void router.push('/home')
}

function goMyWorks() {
  void router.push('/works/mine')
}
</script>

<template>
  <main class="works-home-page" aria-label="才艺大赛首页">
    <section class="works-home-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="works-home-header">
        <img class="works-home-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="works-home-content" aria-label="作品列表筛选">
        <label class="works-home-search" :style="{ backgroundImage: `url(${searchBgUrl})` }">
          <span class="works-home-search__label">搜索作品</span>
          <input v-model="searchKeyword" class="works-home-search__input" placeholder="搜索作品标题或描述" />
          <img class="works-home-search__icon" :src="searchIconUrl" alt="" aria-hidden="true" />
        </label>

        <div class="works-home-filters" :style="{ backgroundImage: `url(${pullDownBgUrl})` }">
          <label class="works-home-filter works-home-filter--active">
            <span class="works-home-filter__label"></span>
          </label>

          <label class="works-home-filter">
            <span class="works-home-filter__label">{{ groupFilterLabel }}</span>
            <select v-model="groupFilter" class="works-home-filter__select" aria-label="作品分组">
              <option v-for="option in groupOptions" :key="option.value" :value="option.value">
                {{ option.label }}
              </option>
            </select>
            <img class="works-home-filter__arrow" :src="pullDownUrl" alt="" aria-hidden="true" />
          </label>

          <label class="works-home-filter">
            <span class="works-home-filter__label">{{ categoryFilterLabel }}</span>
            <select v-model="categoryFilter" class="works-home-filter__select" aria-label="作品类别名称">
              <option v-for="option in categoryOptions" :key="option.value" :value="option.value">
                {{ option.label }}
              </option>
            </select>
            <img class="works-home-filter__arrow" :src="pullDownUrl" alt="" aria-hidden="true" />
          </label>
        </div>

        <div class="works-home-list-panel" aria-live="polite" @scroll.passive="handleListScroll">
          <div class="works-home-list">
            <button
              v-for="work in works"
              :key="work.id"
              class="works-home-card"
              type="button"
              :style="{ backgroundImage: `url(${workBorderUrl})` }"
              :aria-label="`查看作品：${work.title}`"
              @click="openWork(work)"
            >
              <span class="works-home-card__art-viewport">
                <img
                  v-if="workImageSrc(work)"
                  class="works-home-card__art"
                  :src="workImageSrc(work)"
                  :alt="work.title"
                />
                <span v-else class="works-home-card__art-empty">暂无图片</span>
              </span>
              <div class="works-home-card__meta">
                <h2 class="works-home-card__title">{{ work.title }}</h2>
                <p class="works-home-card__description">{{ work.description }}</p>
                <p class="works-home-card__votes" :aria-label="`${work.voteCount}票`">
                  <span class="works-home-card__votes-count">{{ work.voteCount }}</span>
                  <span class="works-home-card__votes-unit">票</span>
                </p>
              </div>
            </button>

            <button
              v-if="loadMoreError"
              class="works-home-list-status works-home-list-status--button"
              type="button"
              @click="retryLoadMore"
            >
              加载失败，点击重试
            </button>
            <p v-else-if="isLoadingMore" class="works-home-list-status">更多作品加载中...</p>
            <p v-else-if="works.length > 0 && !hasMore" class="works-home-list-status">
              已展示全部 {{ total }} 个作品
            </p>
          </div>
        </div>

        <p v-if="isLoading" class="works-home-empty">作品加载中...</p>
        <p v-else-if="loadError" class="works-home-empty works-home-empty--error">{{ loadError }}</p>
        <p v-else-if="works.length === 0" class="works-home-empty">
          暂无已公开作品，刚提交的作品可在“我的作品”查看审核进度
        </p>
      </section>

      <footer class="works-home-footer" aria-label="才艺大赛操作">
        <button
          class="works-home-footer__button works-home-footer__button--home"
          type="button"
          aria-label="返回首页"
          @click="goHome"
        >
          <span class="works-home-footer__bg" :style="{ backgroundImage: `url(${buttonBlueBgUrl})` }" />
          <span class="works-home-footer__text">返回首页</span>
        </button>
        <button
          class="works-home-footer__button works-home-footer__button--upload"
          type="button"
          aria-label="上传作品"
          @click="uploadWork"
        >
          <span class="works-home-footer__bg" :style="{ backgroundImage: `url(${buttonCenterBgUrl})` }" />
          <span class="works-home-footer__text">上传作品</span>
        </button>
        <button
          class="works-home-footer__button works-home-footer__button--mine"
          type="button"
          aria-label="我的作品"
          @click="goMyWorks"
        >
          <span class="works-home-footer__bg" :style="{ backgroundImage: `url(${buttonPurpleBgUrl})` }" />
          <span class="works-home-footer__text">我的作品</span>
        </button>
      </footer>
    </section>
  </main>
</template>

<style scoped>
.works-home-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #1bb2ff 58%, #68dfff 100%);
}

.works-home-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr) auto;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.works-home-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(30px, 5.4vw, 51px) 0;
}

.works-home-header__logo {
  display: block;
  width: clamp(116px, 23.2vw, 218px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.works-home-content {
  position: relative;
  z-index: 2;
  display: grid;
  align-content: start;
  justify-items: center;
  gap: clamp(12px, 2.3vw, 22px);
  width: 100%;
  min-width: 0;
  box-sizing: border-box;
  padding: clamp(28px, 5.2vw, 50px) clamp(30px, 7.8vw, 74px) 0;
}

.works-home-search {
  position: relative;
  display: flex;
  align-items: center;
  width: 100%;
  aspect-ratio: 796 / 127;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.works-home-search__label {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

.works-home-search__input {
  width: 100%;
  height: 100%;
  padding: 0 16% 0 6%;
  color: #061763;
  font-size: clamp(20px, 3.8vw, 36px);
  font-weight: 900;
  background: transparent;
  border: 0;
  outline: 0;
}

.works-home-search__input::placeholder {
  color: rgba(6, 23, 99, 0.48);
  opacity: 1;
}

.works-home-search__icon {
  position: absolute;
  top: 50%;
  right: 6.5%;
  width: min(5.2%, 41px);
  transform: translateY(-50%);
}

.works-home-filters {
  display: grid;
  grid-template-columns: 34% 33% 33%;
  align-items: center;
  width: 100%;
  aspect-ratio: 796 / 127;
  padding: 0 4.5%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.works-home-filter {
  position: relative;
  display: grid;
  place-items: center;
  height: 70%;
  color: #071962;
  font-weight: 900;
}

.works-home-filter--active {
  color: #ffffff;
  text-shadow: 0 2px 0 #071962;
}

.works-home-filter__label {
  font-size: clamp(17px, 3vw, 30px);
  line-height: 1;
}

.works-home-filter__select {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  cursor: pointer;
  opacity: 0;
}

.works-home-filter__arrow {
  position: absolute;
  right: 12%;
  width: min(9%, 26px);
}

.works-home-list-panel {
  width: 100%;
  max-height: clamp(520px, 50dvh, 720px);
  min-width: 0;
  overflow-y: auto;
  overscroll-behavior: contain;
  padding-right: clamp(4px, 1vw, 10px);
  scrollbar-color: rgba(255, 255, 255, 0.78) rgba(7, 25, 98, 0.25);
  scrollbar-width: thin;
}

.works-home-list-panel::-webkit-scrollbar {
  width: clamp(4px, 0.9vw, 8px);
}

.works-home-list-panel::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.78);
  border-radius: 999px;
}

.works-home-list-panel::-webkit-scrollbar-track {
  background: rgba(7, 25, 98, 0.25);
  border-radius: 999px;
}

.works-home-list {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: start;
  gap: clamp(18px, 3.4vw, 32px) clamp(18px, 3.7vw, 36px);
  width: 100%;
  min-width: 0;
}

.works-home-card {
  position: relative;
  display: block;
  width: 100%;
  height: auto;
  aspect-ratio: 392 / 322;
  padding: 0;
  overflow: hidden;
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

.works-home-card:active {
  transform: translateY(2px) scale(0.99);
}

.works-home-card:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.18));
}

.works-home-card__art-viewport {
  position: absolute;
  top: 3.1%;
  left: 3.45%;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 93.1%;
  height: 61%;
  overflow: hidden;
  color: #1265ff;
  font-size: clamp(16px, 3.2vw, 30px);
  font-weight: 900;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.66), rgba(104, 223, 255, 0.2)),
    rgba(255, 255, 255, 0.38);
  border-radius: clamp(8px, 1.5vw, 14px);
  pointer-events: none;
}

.works-home-card__art {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.works-home-card__art-empty {
  text-shadow: 0 2px 0 rgba(255, 255, 255, 0.76);
}

.works-home-card__meta {
  position: absolute;
  top: 70%;
  right: 7.6%;
  bottom: 7%;
  left: 8.2%;
  z-index: 2;
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  grid-template-rows: auto auto;
  align-content: start;
  align-items: start;
  row-gap: 0.1em;
  text-align: left;
  pointer-events: none;
}

.works-home-card__title {
  grid-column: 1;
  margin: 0;
  overflow: hidden;
  color: #001b65;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(13px, 2.75vw, 26px);
  font-weight: 950;
  line-height: 1.02;
  letter-spacing: -0.05em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.works-home-card__description {
  grid-column: 1 / 3;
  margin: 0;
  overflow: hidden;
  color: #001b65;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(10px, 2.05vw, 19px);
  font-weight: 700;
  line-height: 1.18;
  letter-spacing: -0.04em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.works-home-card__votes {
  grid-column: 2;
  grid-row: 1;
  align-self: start;
  display: inline-flex;
  align-items: baseline;
  gap: 0.08em;
  margin: 0 0 0 0.5em;
  color: #001b65;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(9px, 1.55vw, 15px);
  font-weight: 900;
  line-height: 1;
  white-space: nowrap;
}

.works-home-card__votes-count {
  color: #ff8500;
  font-size: clamp(16px, 2.8vw, 27px);
  font-weight: 950;
  letter-spacing: -0.04em;
  margin-right: 5px;
}

.works-home-card__votes-unit {
  color: #001b65;
  font-size: clamp(12px, 1.45vw, 14px);
  font-weight: 900;
}

.works-home-empty {
  width: 100%;
  max-width: 100%;
  box-sizing: border-box;
  margin: clamp(28px, 5vw, 48px) 0 0;
  color: #ffffff;
  font-size: clamp(20px, 4vw, 38px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  overflow-wrap: anywhere;
  text-shadow: 0 3px 0 #071962;
}

.works-home-empty--error {
  color: #ffeb3b;
}

.works-home-list-status {
  grid-column: 1 / -1;
  width: 100%;
  margin: 0;
  padding: clamp(8px, 1.6vw, 15px);
  color: #ffffff;
  font-size: clamp(16px, 3vw, 28px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
  text-shadow: 0 3px 0 #071962;
}

.works-home-list-status--button {
  cursor: pointer;
  background: rgba(7, 25, 98, 0.35);
  border: 2px solid rgba(255, 255, 255, 0.78);
  border-radius: 999px;
}

.works-home-footer {
  position: relative;
  z-index: 3;
  display: grid;
  grid-template-columns: 1fr 1.42fr 1fr;
  align-items: end;
  gap: clamp(16px, 3vw, 28px);
  padding: 0 clamp(36px, 7.1vw, 67px) clamp(35px, 6vw, 58px);
}

.works-home-footer__button {
  position: relative;
  display: block;
  width: 100%;
  aspect-ratio: 254 / 104;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.works-home-footer__button--upload {
  aspect-ratio: 390 / 120;
  transform: translateY(2%);
}

.works-home-footer__button:active {
  transform: translateY(2px) scale(0.99);
}

.works-home-footer__button--upload:active {
  transform: translateY(4%) scale(0.99);
}

.works-home-footer__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.works-home-footer__bg {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.works-home-footer__text {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: #071962;
  font-size: clamp(18px, 3.8vw, 34px);
  font-weight: 900;
  text-shadow: 0 2px 0 rgba(255, 255, 255, 0.35);
}

.works-home-footer__button--upload .works-home-footer__text {
  color: #071962;
  text-shadow: 0 1px 0 rgba(255, 255, 255, 0.35);
}

@media (min-aspect-ratio: 3 / 4) {
  .works-home-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .works-home-content {
    gap: clamp(9px, 1.8vw, 16px);
    padding-top: clamp(18px, 3.8vw, 34px);
  }

  .works-home-list {
    gap: clamp(12px, 2.4vw, 22px);
  }

  .works-home-list-panel {
    max-height: 48dvh;
  }

  .works-home-footer {
    padding-bottom: clamp(22px, 4vw, 38px);
  }
}
</style>
