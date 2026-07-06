<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'

import beijingWangjingUrl from '@/assets/image/now-preview/beijingwangjing-soho.png'
import beijingYingkeUrl from '@/assets/image/now-preview/beijingwangjing.png'
import bgUrl from '@/assets/image/now-preview/bg.png'
import dalianUrl from '@/assets/image/now-preview/dalian.png'
import guangzhouUrl from '@/assets/image/now-preview/guangzhou.png'
import itemBgUrl from '@/assets/image/now-preview/item-bg.png'
import shanghaiUrl from '@/assets/image/now-preview/shanghai.png'
import titleUrl from '@/assets/image/now-preview/title.png'
import logoUrl from '@/assets/image/logo.png'

interface PreviewCity {
  name: string
  date:string
  className: string
  imageUrl?: string
  imageAlt?: string
}

const router = useRouter()

const cities = computed<PreviewCity[]>(() => [
  {
    name: '北京望京',
    date:'7月16日',
    className: 'offline-preview-card--wangjing',
    imageUrl: beijingWangjingUrl,
    imageAlt: '北京望京建筑',
  },
  {
    name: '广州',
    date:'7月16日',
    className: 'offline-preview-card--guangzhou',
    imageUrl: guangzhouUrl,
    imageAlt: '广州塔',
  },
  {
    name: '北京盈科',
    date:'7月24日',
    className: 'offline-preview-card--yingke',
    imageUrl: beijingYingkeUrl,
    imageAlt: '北京盈科建筑',
  },
  {
    name: '上海',
    date:'7月24日',
    className: 'offline-preview-card--shanghai',
    imageUrl: shanghaiUrl,
    imageAlt: '上海东方明珠',
  },
  {
    name: '大连',
    date:'7月24日',
    className: 'offline-preview-card--dalian',
    imageUrl: dalianUrl,
    imageAlt: '大连地标建筑',
  },
])


function handleBack() {
  router.back()
}
</script>

<template>
  <main class="offline-preview-page" aria-label="线下预告" :style="{ backgroundImage: `url(${bgUrl})` }">
    <section class="offline-preview-stage">
      <img class="offline-preview-logo" :src="logoUrl" alt="HPE" />
      <img class="offline-preview-title" :src="titleUrl" alt="线下预告" />

      <div class="offline-preview-grid" aria-label="线下活动城市">
        <article
          v-for="city in cities"
          :key="city.name"
          class="offline-preview-card"
          :class="city.className"
          :style="{ backgroundImage: `url(${itemBgUrl})` }"
        >
          <h2 class="offline-preview-card__title">
            <div>{{ city.name }}</div>
            <div>{{ city.date }}</div>
          </h2>
          <img
            v-if="city.imageUrl"
            class="offline-preview-card__image"
            :class="`${city.className}__image`"
            :src="city.imageUrl"
            :alt="city.imageAlt"
          />
        </article>
      </div>

      <p class="offline-preview-notice">报名方式请留意后续邮件通知，敬请期待！</p>

      <button class="offline-preview-back" type="button" aria-label="返回上一页" @click="handleBack">
        返回
      </button>
    </section>
  </main>
</template>

<style scoped>
.offline-preview-page {
  display: grid;
  min-height: 100dvh;
  overflow: hidden;
  background: #1777ff;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.offline-preview-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: calc(var(--stage-width) * 1672 / 941);
  min-height: 100dvh;
  max-height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
}

.offline-preview-logo {
  position: absolute;
  top: calc(var(--stage-width) * 0.057);
  left: calc(var(--stage-width) * 0.052);
  z-index: 2;
  display: block;
  width: calc(var(--stage-width) * 0.183);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.offline-preview-title {
  position: absolute;
  top: calc(var(--stage-width) * 0.166);
  left: 50%;
  z-index: 2;
  display: block;
  width: calc(var(--stage-width) * 0.532);
  height: auto;
  user-select: none;
  transform: translateX(-50%);
  -webkit-user-drag: none;
}

.offline-preview-grid {
  position: absolute;
  inset: 0;
  z-index: 1;
}

.offline-preview-card {
  position: absolute;
  width: calc(var(--stage-width) * 0.408);
  height: calc(var(--stage-width) * 0.332);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.offline-preview-card__title {
  position: absolute;
  top: calc(var(--stage-width) * 0.037);
  right: 0;
  left: 0;
  z-index: 2;
  margin: 0;
  color: #04055c;
  font-size: calc(var(--stage-width) * 0.042);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  letter-spacing: -0.04em;
}

.offline-preview-card__title div:nth-child(2){
  transform: scale(0.7);
  margin-top: 3px;
}
.offline-preview-card__image {
  position: absolute;
  z-index: 1;
  display: block;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.offline-preview-card--wangjing {
  top: calc(var(--stage-width) * 0.394);
  left: calc(var(--stage-width) * 0.058);
}

.offline-preview-card--yingke {
  top: calc(var(--stage-width) * 0.765);
  left: calc(var(--stage-width) * 0.058);
}

.offline-preview-card--shanghai {
  top: calc(var(--stage-width) * 0.765);
  right: calc(var(--stage-width) * 0.052);
}

.offline-preview-card--guangzhou {
  top: calc(var(--stage-width) * 0.394);
  right: calc(var(--stage-width) * 0.052);
}

.offline-preview-card--dalian {
  top: calc(var(--stage-width) * 1.13);
  left: 50%;
  transform: translateX(-50%);
}

.offline-preview-card--wangjing__image {
  right: calc(var(--stage-width) * 0.1);
  bottom: calc(var(--stage-width) * 0.01);
  width: calc(var(--stage-width) * 0.2);
}

.offline-preview-card--yingke__image {
  right: calc(var(--stage-width) * 0.08);
  bottom: calc(var(--stage-width) * 0.01);
  width: calc(var(--stage-width) * 0.244);
}

.offline-preview-card--shanghai__image {
  bottom: calc(var(--stage-width) * 0.013);
  left: 50%;
  width: calc(var(--stage-width) * 0.04);
  transform: translateX(-50%);
}

.offline-preview-card--guangzhou__image {
  bottom: calc(var(--stage-width) * 0.013);
  left: 50%;
  width: calc(var(--stage-width) * 0.025);
  transform: translateX(-50%);
}

.offline-preview-card--dalian__image {
  bottom: calc(var(--stage-width) * 0.013);
  left: 50%;
  width: calc(var(--stage-width) * 0.16);
  transform: translateX(-50%);
}

.offline-preview-notice {
  position: absolute;
  right: calc(var(--stage-width) * 0.076);
  bottom: calc(var(--stage-width) * 0.205);
  left: calc(var(--stage-width) * 0.076);
  z-index: 3;
  padding: calc(var(--stage-width) * 0.018) calc(var(--stage-width) * 0.024);
  margin: 0;
  color: #ffffff;
  font-size: calc(var(--stage-width) * 0.031);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  letter-spacing: -0.02em;
  background: rgba(12, 86, 212, 0.72);
  border: calc(var(--stage-width) * 0.004) solid rgba(255, 255, 255, 0.76);
  border-radius: calc(var(--stage-width) * 0.022);
  box-shadow:
    0 calc(var(--stage-width) * 0.008) 0 rgba(7, 23, 71, 0.68),
    0 calc(var(--stage-width) * 0.016) calc(var(--stage-width) * 0.026) rgba(6, 22, 91, 0.2),
    inset 0 calc(var(--stage-width) * 0.004) 0 rgba(255, 255, 255, 0.2);
}

.offline-preview-back {
  position: absolute;
  bottom: calc(var(--stage-width) * 0.089);
  left: 50%;
  z-index: 3;
  width: calc(var(--stage-width) * 0.521);
  min-height: calc(var(--stage-width) * 0.089);
  padding: 0 0 calc(var(--stage-width) * 0.006);
  color: #ffffff;
  font-size: calc(var(--stage-width) * 0.038);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background: #1191f2;
  border: calc(var(--stage-width) * 0.007) solid #071747;
  border-radius: calc(var(--stage-width) * 0.018);
  box-shadow:
    0 calc(var(--stage-width) * 0.009) 0 #071747,
    inset 0 calc(var(--stage-width) * 0.004) 0 rgba(255, 255, 255, 0.18);
  transform: translateX(-50%);
  transition:
    filter 160ms ease,
    transform 160ms ease;
}

.offline-preview-back:active {
  box-shadow:
    0 calc(var(--stage-width) * 0.004) 0 #071747,
    inset 0 calc(var(--stage-width) * 0.004) 0 rgba(255, 255, 255, 0.18);
  transform: translate(-50%, calc(var(--stage-width) * 0.005));
}

.offline-preview-back:hover {
  filter: brightness(1.04);
}

@media (min-aspect-ratio: 941 / 1672) {
  .offline-preview-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
