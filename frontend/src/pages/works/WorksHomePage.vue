<script setup lang="ts">
import { computed, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/talent-competition/bg.png'
import myWorkButtonUrl from '@/assets/image/talent-competition/my-work-buttom.png'
import pullDownBgUrl from '@/assets/image/talent-competition/pull-down-bg.png'
import pullDownUrl from '@/assets/image/talent-competition/pull-down.png'
import returnButtonUrl from '@/assets/image/talent-competition/return-buttom.png'
import searchBgUrl from '@/assets/image/talent-competition/search-bg.png'
import searchIconUrl from '@/assets/image/talent-competition/search-icon.png'
import uploadButtonUrl from '@/assets/image/talent-competition/upload-buttom.png'
import workBorderUrl from '@/assets/image/talent-competition/work-border-buttom.png'
import workCoverUrl from '@/assets/image/talent-competition/work-lishi.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'

type CategoryFilter = 'all' | WorkType
type GroupFilter = 'all' | WorkGroup

interface DemoWork {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  voteCount: number
}

const categoryOptions: Array<{ label: string; value: CategoryFilter }> = [
  { label: '全部', value: 'all' },
  { label: 'AI创作', value: 'ai' },
  { label: '传统创作', value: 'traditional' },
]

const groupOptions: Array<{ label: string; value: GroupFilter }> = [
  { label: '全部', value: 'all' },
  { label: '儿童组', value: 'children' },
  { label: '员工组', value: 'employee' },
]

const demoWorks: DemoWork[] = [
  { id: 'demo-1', type: 'traditional', group: 'children', title: '像素音乐家', description: '这是一个关于音乐梦想的作品', voteCount: 9999 },
  { id: 'demo-2', type: 'ai', group: 'employee', title: 'AI 未来实验室', description: '用 AI 画出心中的未来课堂', voteCount: 8888 },
  { id: 'demo-3', type: 'traditional', group: 'employee', title: '欢乐研学之旅', description: '记录一次充满灵感的探索', voteCount: 7777 },
  { id: 'demo-4', type: 'ai', group: 'children', title: '方块小画家', description: '孩子眼中的像素世界', voteCount: 6666 },
  { id: 'demo-5', type: 'traditional', group: 'children', title: '科学小乐队', description: '在舞台上发光的小小创意', voteCount: 5555 },
  { id: 'demo-6', type: 'ai', group: 'employee', title: '梦境生成器', description: '把想象变成彩色作品', voteCount: 4444 },
]

const router = useRouter()
const activityStore = useActivityStore()
const searchKeyword = shallowRef('')
const categoryFilter = shallowRef<CategoryFilter>('all')
const groupFilter = shallowRef<GroupFilter>('all')

const works = computed<DemoWork[]>(() => {
  if (activityStore.works.length === 0) {
    return demoWorks
  }

  return activityStore.works.map(toWorkCard)
})

const filteredWorks = computed(() => {
  const keyword = searchKeyword.value.trim().toLowerCase()

  return works.value.filter((work) => {
    const matchesKeyword =
      !keyword ||
      work.title.toLowerCase().includes(keyword) ||
      work.description.toLowerCase().includes(keyword)
    const matchesCategory = categoryFilter.value === 'all' || work.type === categoryFilter.value
    const matchesGroup = groupFilter.value === 'all' || work.group === groupFilter.value

    return matchesKeyword && matchesCategory && matchesGroup
  })
})

const visibleWorks = computed(() => filteredWorks.value.slice(0, 6))

function toWorkCard(work: WorkItem): DemoWork {
  return {
    id: work.id,
    type: work.type,
    group: work.group,
    title: work.title,
    description: work.description,
    voteCount: work.voteCount,
  }
}

function openWork(work: DemoWork) {
  activityStore.selectWorkForDetail(work)
  void router.push('/works/detail')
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
          </label>

          <label class="works-home-filter">
            <span class="works-home-filter__label">
              {{ categoryOptions.find((item) => item.value === categoryFilter)?.label }}
            </span>
            <select v-model="categoryFilter" class="works-home-filter__select" aria-label="作品分类">
              <option v-for="option in categoryOptions" :key="option.value" :value="option.value">
                {{ option.label }}
              </option>
            </select>
            <img class="works-home-filter__arrow" :src="pullDownUrl" alt="" aria-hidden="true" />
          </label>

          <label class="works-home-filter">
            <span class="works-home-filter__label">
              {{ groupOptions.find((item) => item.value === groupFilter)?.label }}
            </span>
            <select v-model="groupFilter" class="works-home-filter__select" aria-label="作品分组">
              <option v-for="option in groupOptions" :key="option.value" :value="option.value">
                {{ option.label }}
              </option>
            </select>
            <img class="works-home-filter__arrow" :src="pullDownUrl" alt="" aria-hidden="true" />
          </label>
        </div>

        <div class="works-home-list" aria-live="polite">
          <button
            v-for="work in visibleWorks"
            :key="work.id"
            class="works-home-card"
            type="button"
            :style="{ backgroundImage: `url(${workBorderUrl})` }"
            :aria-label="`查看作品：${work.title}`"
            @click="openWork(work)"
          >
            <img class="works-home-card__art" :src="workCoverUrl" alt="" aria-hidden="true" />
            <div class="works-home-card__meta">
              <h2 class="works-home-card__title">{{ work.title }}</h2>
              <p class="works-home-card__description">{{ work.description }}</p>
              <p class="works-home-card__votes">
                <span>{{ work.voteCount }}</span>
                票
              </p>
            </div>
          </button>
        </div>

        <p v-if="visibleWorks.length === 0" class="works-home-empty">暂无匹配作品</p>
      </section>

      <footer class="works-home-footer" aria-label="才艺大赛操作">
        <button class="works-home-footer__button" type="button" aria-label="返回首页" @click="goHome">
          <img :src="returnButtonUrl" alt="" aria-hidden="true" />
        </button>
        <button class="works-home-footer__upload" type="button" aria-label="上传作品" @click="uploadWork">
          <img :src="uploadButtonUrl" alt="" aria-hidden="true" />
        </button>
        <button class="works-home-footer__button" type="button" aria-label="我的作品" @click="goMyWorks">
          <img :src="myWorkButtonUrl" alt="" aria-hidden="true" />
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
  font-size: clamp(19px, 3.5vw, 34px);
  font-weight: 900;
}

.works-home-filter--active {
  color: #ffffff;
  text-shadow: 0 2px 0 #071962;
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

.works-home-list {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(18px, 3.4vw, 32px) clamp(18px, 3.7vw, 36px);
  width: 100%;
}

.works-home-card {
  position: relative;
  display: block;
  width: 100%;
  aspect-ratio: 392 / 322;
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

.works-home-card__art {
  position: absolute;
  top: 3.1%;
  left: 3.45%;
  z-index: 1;
  display: block;
  width: 93.1%;
  height: auto;
  object-fit: contain;
  object-position: center;
  pointer-events: none;
  user-select: none;
  -webkit-user-drag: none;
}

.works-home-card__meta {
  position: absolute;
  top: 65%;
  right: 7.6%;
  bottom: 7%;
  left: 8.2%;
  z-index: 2;
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  grid-template-rows: auto auto;
  align-content: start;
  align-items: start;
  row-gap: 0.18em;
  text-align: left;
  pointer-events: none;
}

.works-home-card__title {
  grid-column: 1;
  margin: 0;
  overflow: hidden;
  color: #071962;
  font-size: clamp(12px, 2.55vw, 24px);
  font-weight: 900;
  line-height: 1.08;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.works-home-card__description {
  grid-column: 1 / 3;
  margin: 0;
  overflow: hidden;
  color: #071962;
  font-size: clamp(9px, 1.85vw, 17px);
  font-weight: 700;
  line-height: 1.22;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.works-home-card__votes {
  grid-column: 2;
  grid-row: 1;
  align-self: start;
  margin: 0 0 0 0.5em;
  color: #071962;
  font-size: clamp(9px, 1.65vw, 16px);
  font-weight: 900;
  line-height: 1;
  white-space: nowrap;
}

.works-home-card__votes span {
  color: #f28c00;
  font-size: clamp(13px, 2.55vw, 24px);
}

.works-home-empty {
  margin: clamp(28px, 5vw, 48px) 0 0;
  color: #ffffff;
  font-size: clamp(20px, 4vw, 38px);
  font-weight: 900;
  text-shadow: 0 3px 0 #071962;
}

.works-home-footer {
  position: relative;
  z-index: 3;
  display: grid;
  grid-template-columns: 1fr 1.28fr 1fr;
  align-items: end;
  gap: clamp(18px, 3.2vw, 30px);
  padding: 0 clamp(36px, 7.1vw, 67px) clamp(35px, 6vw, 58px);
}

.works-home-footer__button,
.works-home-footer__upload {
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.works-home-footer__button:active,
.works-home-footer__upload:active {
  transform: translateY(2px) scale(0.99);
}

.works-home-footer__button:hover,
.works-home-footer__upload:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.works-home-footer__button img,
.works-home-footer__upload img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

@media (min-aspect-ratio: 3 / 4) {
  .works-home-stage {
    --stage-width: min(calc(100dvh * 941 / 1670), 941px);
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

  .works-home-footer {
    padding-bottom: clamp(22px, 4vw, 38px);
  }
}
</style>
