<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, shallowRef, useTemplateRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/talent-competition/bg.png'
import buttonBlueBgUrl from '@/assets/image/common/buttom-bg-5.png'
import buttonCenterBgUrl from '@/assets/image/common/buttom-bg.png'
import buttonPurpleBgUrl from '@/assets/image/common/buttom-bg-6.png'
import pullDownBgUrl from '@/assets/image/talent-competition/pull-down-bg.png'
import pullDownUrl from '@/assets/image/talent-competition/pull-down.png'
import searchBgUrl from '@/assets/image/talent-competition/search-bg.png'
import workBorderUrl from '@/assets/image/talent-competition/work-border-buttom.png'
import WorkAudioListCover from '@/components/business/works/WorkAudioListCover.vue'
import WorkVideoPreview from '@/components/business/works/WorkVideoPreview.vue'
import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useStableViewport } from '@/composables/useStableViewport'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { resolveWorkMedia } from '@/utils/workMedia'
import { getAppErrorMessage, showAppError } from '@/utils/message'

type CategoryFilter = 'all' | WorkType
type GroupFilter = 'all' | WorkGroup

interface WorkCardWithSerial extends WorkCard {
  serial: number
  serialLabel: string
}

interface WorkCard {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  employeeNo?: string
  authorName?: string
  voteCount: number
  serial?: number
  coverUrl?: string
  coverMimeType?: string
  contentUrl?: string
  contentMimeType?: string
}

const categoryOptions: Array<{ label: string; value: CategoryFilter }> = [
  { label: '全部', value: 'all' },
  { label: 'AI 创作', value: 'ai' },
  { label: '传统创作', value: 'traditional' },
]

const groupOptions: Array<{ label: string; value: GroupFilter }> = [
  { label: '全部', value: 'all' },
  { label: '儿童组', value: 'children' },
  { label: '员工组', value: 'employee' },
]

const router = useRouter()
const activityStore = useActivityStore()
const pageRef = useTemplateRef<HTMLElement>('page')
const searchKeyword = shallowRef('')
const categoryFilter = shallowRef<CategoryFilter>('all')
const groupFilter = shallowRef<GroupFilter>('all')
const isLoading = shallowRef(false)
const isLoadingMore = shallowRef(false)
const loadError = shallowRef('')
const isResettingFilters = shallowRef(false)
const page = shallowRef(1)
const pageSize = 10
const hasMore = shallowRef(false)
const total = shallowRef(0)
const loadMoreError = shallowRef('')
const displayTitleMap = shallowRef<Record<string, string>>({})
const { isCompactHeight, viewportStyle } = useStableViewport()

useStableInputFocus(pageRef)

const works = computed<WorkCard[]>(() => activityStore.works.map(toWorkCard))
const visibleWorks = computed<WorkCardWithSerial[]>(() => works.value.map(toWorkCardWithSerial))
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
const titleByWorkId = computed(() =>
  visibleWorks.value.reduce<Record<string, string>>((result, work) => {
    result[work.id] = work.title
    return result
  }, {}),
)

const titleElements = new Map<string, HTMLElement>()
let titleResizeObserver: ResizeObserver | undefined
let titleMeasureCanvas: HTMLCanvasElement | undefined
let titleMeasureFrame = 0

onMounted(() => {
  if (typeof ResizeObserver !== 'undefined') {
    titleResizeObserver = new ResizeObserver(scheduleTitleMeasure)
  }

  void loadWorks({ reset: true })
})

onBeforeUnmount(() => {
  if (titleMeasureFrame) {
    window.cancelAnimationFrame(titleMeasureFrame)
  }

  titleResizeObserver?.disconnect()
})

watch(
  visibleWorks,
  () => {
    void nextTick(() => {
      syncTitleObservers()
      updateDisplayTitles()
    })
  },
  { flush: 'post' },
)

watch([categoryFilter, groupFilter], () => {
  if (isResettingFilters.value) {
    return
  }

  void loadWorks({ reset: true })
})

let searchTimer: number | undefined
watch(searchKeyword, () => {
  if (isResettingFilters.value) {
    return
  }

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
    const keyword = searchKeyword.value.trim()
    const result = await activityStore.loadWorks({
      page: nextPage,
      pageSize,
      type: categoryFilter.value === 'all' ? undefined : categoryFilter.value,
      group: groupFilter.value === 'all' ? undefined : groupFilter.value,
      keyword: keyword || undefined,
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

async function resetWorksFilters() {
  isResettingFilters.value = true

  if (searchTimer !== undefined) {
    window.clearTimeout(searchTimer)
    searchTimer = undefined
  }

  searchKeyword.value = ''
  categoryFilter.value = 'all'
  groupFilter.value = 'all'

  try {
    await loadWorks({ reset: true })
  } finally {
    isResettingFilters.value = false
  }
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
    serial: work.serial,
    coverUrl: work.coverUrl,
    coverMimeType: work.coverMimeType,
    contentUrl: work.contentUrl,
    contentMimeType: work.contentMimeType,
  }
}

function toWorkCardWithSerial(work: WorkCard, index: number): WorkCardWithSerial {
  const idSerial = Number(work.id) || index + 1
  const serial = work.serial ?? idSerial

  return {
    ...work,
    serial,
    serialLabel: serial.toString().padStart(3, '0'),
  }
}

function workMedia(work: WorkCardWithSerial) {
  return resolveWorkMedia(work)
}

function isVideoWork(work: WorkCardWithSerial) {
  return workMedia(work)?.kind === 'video'
}

function isAudioWork(work: WorkCardWithSerial) {
  return workMedia(work)?.kind === 'audio'
}

function setTitleElement(workId: string, element: unknown) {
  if (element instanceof HTMLElement) {
    titleElements.set(workId, element)
  } else {
    titleElements.delete(workId)
  }

  scheduleTitleMeasure()
}

function displayWorkTitle(work: WorkCardWithSerial) {
  return displayTitleMap.value[work.id] ?? work.title
}

function scheduleTitleMeasure() {
  if (titleMeasureFrame) {
    return
  }

  titleMeasureFrame = window.requestAnimationFrame(() => {
    titleMeasureFrame = 0
    syncTitleObservers()
    updateDisplayTitles()
  })
}

function syncTitleObservers() {
  titleResizeObserver?.disconnect()
  titleElements.forEach((element) => titleResizeObserver?.observe(element))
}

function updateDisplayTitles() {
  const nextTitles: Record<string, string> = {}
  const titles = titleByWorkId.value

  titleElements.forEach((element, workId) => {
    const title = titles[workId]
    if (!title) {
      return
    }

    nextTitles[workId] = fitTitleToElement(title, element)
  })

  displayTitleMap.value = nextTitles
}

function fitTitleToElement(title: string, element: HTMLElement) {
  const maxWidth = element.clientWidth - 2
  if (maxWidth <= 0) {
    return title
  }

  const context = getTitleMeasureContext()
  if (!context) {
    return title
  }

  context.font = getComputedStyle(element).font
  if (context.measureText(title).width <= maxWidth) {
    return title
  }

  const chars = Array.from(title)
  let result = ''
  for (const char of chars) {
    const nextText = result + char
    if (context.measureText(nextText).width > maxWidth) {
      break
    }
    result = nextText
  }

  return result
}

function getTitleMeasureContext() {
  titleMeasureCanvas ??= document.createElement('canvas')
  return titleMeasureCanvas.getContext('2d')
}

function openWork(work: WorkCardWithSerial) {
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
  <main
    ref="page"
    class="works-home-page"
    :class="{ 'works-home-page--compact': isCompactHeight }"
    aria-label="才艺大赛首页"
    :style="{ ...viewportStyle, backgroundImage: `url(${bgUrl})` }"
  >
    <section class="works-home-stage">
      <header class="works-home-header">
        <img class="works-home-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="works-home-content" aria-label="作品列表筛选">
        <label class="works-home-search" :style="{ backgroundImage: `url(${searchBgUrl})` }">
          <span class="works-home-search__label">搜索作品</span>
          <input
            v-model="searchKeyword"
            class="works-home-search__input"
            inputmode="numeric"
            placeholder="搜索作品序号"
          />
        </label>

        <div class="works-home-filters" :style="{ backgroundImage: `url(${pullDownBgUrl})` }">
          <button
            class="works-home-filter works-home-filter--active"
            type="button"
            aria-label="重置筛选项"
            @click="resetWorksFilters"
          >
            <span class="works-home-filter__label"></span>
          </button>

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
            <article
              v-for="work in visibleWorks"
              :key="work.id"
              class="works-home-card"
              role="button"
              tabindex="0"
              :style="{ backgroundImage: `url(${workBorderUrl})` }"
              :aria-label="`查看作品：${work.title}`"
              @click="openWork(work)"
              @keydown.enter.prevent="openWork(work)"
              @keydown.space.prevent="openWork(work)"
            >
              <div class="works-home-card__art-viewport">
                <img
                  v-if="workMedia(work) && !isVideoWork(work) && !isAudioWork(work)"
                  class="works-home-card__art"
                  :src="workMedia(work)?.displayUrl"
                  :alt="work.title"
                />
                <WorkVideoPreview
                  v-else-if="workMedia(work) && isVideoWork(work)"
                  class="works-home-card__art"
                  :src="workMedia(work)?.displayUrl ?? ''"
                  :poster="workMedia(work)?.posterUrl"
                  :label="work.title"
                  :interactive="false"
                />
                <WorkAudioListCover
                  v-else-if="workMedia(work) && isAudioWork(work)"
                  class="works-home-card__audio"
                  :label="work.title"
                />
                <span v-else class="works-home-card__art-empty">暂无图片</span>
                <span class="works-home-card__serial" aria-hidden="true">{{ work.serialLabel }}</span>
              </div>
              <div class="works-home-card__meta">
                <h2
                  :ref="(element) => setTitleElement(work.id, element)"
                  class="works-home-card__title"
                  :title="work.title"
                >
                  {{ displayWorkTitle(work) }}
                </h2>
                <p class="works-home-card__votes" :aria-label="`${work.voteCount}票`">
                  <span class="works-home-card__votes-count">{{ work.voteCount }}</span>
                  <span class="works-home-card__votes-unit">票</span>
                </p>
              </div>
            </article>

            <button
              v-if="loadMoreError"
              class="works-home-list-status works-home-list-status--button"
              type="button"
              @click="retryLoadMore"
            >
              加载失败，点击重试
            </button>
            <p v-else-if="isLoadingMore" class="works-home-list-status">更多作品加载中...</p>
            <p v-else-if="visibleWorks.length > 0 && !hasMore" class="works-home-list-status">
              已展示全部 {{ visibleWorks.length }} 个作品
            </p>
          </div>
        </div>

        <p v-if="isLoading" class="works-home-empty">作品加载中...</p>
        <p v-else-if="loadError" class="works-home-empty works-home-empty--error">{{ loadError }}</p>
        <p v-else-if="visibleWorks.length === 0" class="works-home-empty">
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
  --works-home-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--works-home-height);
  overflow: hidden;
  overscroll-behavior: none;
  background:
    linear-gradient(180deg, #006bff 0%, #1bb2ff 58%, #68dfff 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.works-home-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);
  --content-width: min(calc(var(--stage-width) * 0.9), 800px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr) auto;
  width: var(--stage-width);
  height: var(--works-home-height);
  margin: 0 auto;
  overflow: hidden;
}

.works-home-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.works-home-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.works-home-content {
  position: relative;
  z-index: 2;
  display: grid;
  grid-template-rows: auto auto minmax(0, 1fr);
  justify-self: center;
  align-content: stretch;
  justify-items: center;
  gap: 0;
  width: var(--content-width);
  height: 100%;
  min-width: 0;
  min-height: 0;
  box-sizing: border-box;
  padding: clamp(28px, 5.2vw, 50px) 0 0;
  overflow: hidden;
}

.works-home-search {
  position: relative;
  display: flex;
  align-items: center;
  width: 100%;
  aspect-ratio: 796 / 100;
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
  font-size: clamp(18px, calc(var(--content-width) * 0.034), 36px);
  font-weight: 900;
  background: transparent;
  border: 0;
  outline: 0;
}

.works-home-card:focus-visible,
.works-home-filter--active:focus-visible,
.works-home-list-status--button:focus-visible,
.works-home-footer__button:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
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
  margin-top: 1vw;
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
  padding: 0;
  background: transparent;
  border: 0;
}

.works-home-filter--active {
  cursor: pointer;
  color: #ffffff;
}

.works-home-filter__label {
  font-size: clamp(15px, calc(var(--content-width) * 0.035), 30px);
  margin-right: 5px;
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
  position: relative;
  width: 100%;
  height: 100%;
  max-height: none;
  min-width: 0;
  min-height: 0;
  margin-top: 1vw;
  overflow-y: auto;
  overscroll-behavior: contain;
  padding: clamp(10px, 1.7vw, 16px) clamp(3px, .5vw, 14px) clamp(62px, 8.8vw, 86px);
  background:
    linear-gradient(180deg, rgba(6, 114, 255, 0.2), rgba(0, 101, 255, 0.08) 42%, rgba(0, 85, 220, 0.18)),
    rgba(0, 74, 212, 0.12);
  border-radius: clamp(12px, 2.2vw, 20px);
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.2),
    inset 0 -18px 32px rgba(0, 45, 180, 0.16),
    0 0 26px rgba(28, 180, 255, 0.16);
  scrollbar-width: none;
  -webkit-mask-image: linear-gradient(180deg, transparent 0, #000 22px, #000 calc(100% - 72px), transparent 100%);
  mask-image: linear-gradient(180deg, transparent 0, #000 22px, #000 calc(100% - 72px), transparent 100%);
}
.works-home-list-panel::-webkit-scrollbar {
  display: none;
  width: 0;
  height: 0;
}

.works-home-list {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: start;
  gap: clamp(10px, 1vw, 32px) clamp(10px,1vw, 36px);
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
  height: 75%;
  box-sizing: border-box;
  overflow: hidden;
  color: #1265ff;
  font-size: clamp(16px, calc(var(--content-width) * 0.046), 30px);
  font-weight: 900;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.66), rgba(104, 223, 255, 0.2)),
    rgba(255, 255, 255, 0.38);
  border-radius: clamp(8px, 1.5vw, 14px);
  pointer-events: auto;
}

.works-home-card__art {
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

.works-home-card__audio {
  width: 100%;
  height: 100%;
  min-width: 0;
  min-height: 0;
}

.works-home-card__serial {
  position: absolute;
  right: clamp(5px, 1vw, 10px);
  bottom: clamp(5px, 1vw, 10px);
  z-index: 2;
  display: grid;
  place-items: center;
  min-width: clamp(25px, calc(var(--content-width) * 0.044), 36px);
  height: clamp(21px, calc(var(--content-width) * 0.034), 28px);
  padding: 0 0.45em;
  color: #ffffff;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(12px, calc(var(--content-width) * 0.026), 18px);
  font-weight: 950;
  line-height: 1;
  background: rgba(7, 25, 98, 0.78);
  border: 2px solid rgba(255, 255, 255, 0.82);
  border-radius: 999px;
  box-shadow: 0 2px 0 rgba(0, 0, 0, 0.22);
}

.works-home-card__meta {
  position: absolute;
  top: 82.5%;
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
  font-size: clamp(13px, calc(var(--content-width) * 0.032), 25px);
  font-weight: 950;
  line-height: 1.05;
  letter-spacing: 0;
  white-space: nowrap;
}

.works-home-card__votes {
  grid-column: 2;
  grid-row: 1;
  display: inline-flex;
  align-items: baseline;
  gap: 0.08em;
  margin: 0 0 0 0;
  color: #001b65;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  font-size: clamp(9px, calc(var(--content-width) * 0.022), 14px);
  font-weight: 900;
  white-space: nowrap;
}

.works-home-card__votes-count {
  color: #ff8500;
  font-size: clamp(16px, calc(var(--content-width) * 0.036), 26px);
  font-weight: 950;
  letter-spacing: 0;
  margin-right: 1px;
  margin-top: -3px;
}

.works-home-card__votes-unit {
  color: #001b65;
  font-size: clamp(12px, calc(var(--content-width) * 0.021), 14px);
  font-weight: 900;
}

.works-home-empty {
  width: 100%;
  max-width: 100%;
  box-sizing: border-box;
  margin: clamp(28px, 5vw, 48px) 0 0;
  color: #ffffff;
  font-size: clamp(20px, calc(var(--content-width) * 0.057), 37px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  overflow-wrap: anywhere;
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
  font-size: clamp(16px, calc(var(--content-width) * 0.043), 28px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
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
  gap: clamp(10px, 2vw, 18px);
  padding: 1vw clamp(36px, 7.1vw, 67px) clamp(10px, 1vw, 58px);
}

.works-home-footer::before {
  position: absolute;
  right: 0;
  bottom: 100%;
  left: 0;
  z-index: -1;
  height: clamp(42px, 7.2vw, 68px);
  pointer-events: none;
  content: "";
  background: linear-gradient(180deg, rgba(0, 112, 255, 0), rgba(0, 95, 232, 0.72) 72%, rgba(0, 91, 230, 0.92));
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
.works-home-footer__button span:nth-child(2) {
  transform: translateY(-3px);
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
  color: #fff;
  font-size: clamp(18px, calc(var(--content-width) * 0.054), 34px);
  font-weight: 900;
}

.works-home-footer__button--upload .works-home-footer__text {
  color: #fff;
}

.works-home-page--compact .works-home-content {
  gap: clamp(9px, 1.8vw, 16px);
  padding-top: clamp(18px, 3.8vw, 34px);
}

.works-home-page--compact .works-home-list {
  gap: clamp(12px, 2.4vw, 22px);
}

.works-home-page--compact .works-home-list-panel {
  max-height: none;
}

.works-home-page--compact .works-home-footer {
  padding-bottom: clamp(22px, 4vw, 38px);
}
</style>
