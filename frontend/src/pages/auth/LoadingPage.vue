<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import buttonBgUrl from '@/assets/image/common/buttom-bg.png'
import fieldBgUrl from '@/assets/image/common/info-item-bg.png'
import loginBgUrl from '@/assets/image/common/login_bg.png'
import emailIconUrl from '@/assets/image/icon/email.png'
import employeeIconUrl from '@/assets/image/icon/id.png'
import nicknameIconUrl from '@/assets/image/icon/nickname.png'
import ruleIconUrl from '@/assets/image/icon/rule.png'
import progressFillUrl from '@/assets/image/loading/parogress.png'
import progressFrameUrl from '@/assets/image/loading/progress-bar.png'
import { loadingActions } from '@/constants/navigationFlow'
import { preloadImages, wait, withTimeout } from '@/utils/assetPreload'
import { onBeforeUnmount, onMounted } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const loadingTarget = loadingActions[0]?.to ?? '/login'
const minLoadingMs = 900
const maxPreloadMs = 3500
let isLeaving = false

const loginCriticalImages = [
  logoUrl,
  loginBgUrl,
  buttonBgUrl,
  fieldBgUrl,
  emailIconUrl,
  employeeIconUrl,
  nicknameIconUrl,
  ruleIconUrl,
]

function go(to?: string) {
  if (!to || isLeaving) {
    return
  }

  isLeaving = true
  void router.push(to)
}

onMounted(() => {
  void finishLoading()
})

onBeforeUnmount(() => {
  isLeaving = true
})

async function finishLoading() {
  await Promise.all([
    wait(minLoadingMs),
    withTimeout(preloadImages(loginCriticalImages), maxPreloadMs),
  ])

  go(loadingTarget)
}
</script>

<template>
  <main class="loading-page" aria-label="加载页">
    <section class="loading-stage">
      <header class="loading-stage__header">
        <img class="loading-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <div class="loading-stage__content">
        <div class="loading-stage__group">
          <div class="loading-stage__progress" aria-label="加载中">
            <span class="loading-stage__progress-mask" aria-hidden="true">
              <img class="loading-stage__progress-fill" :src="progressFillUrl" alt="" />
            </span>
            <img
              class="loading-stage__progress-frame"
              :src="progressFrameUrl"
              alt=""
              aria-hidden="true"
            />
          </div>

          <p class="loading-stage__text">加载中...</p>
        </div>
      </div>

      <button
        v-for="action in loadingActions"
        :key="action.label"
        class="loading-stage__hotspot"
        type="button"
        :aria-label="action.label"
        @click="go(action.to)"
      />
    </section>
  </main>
</template>

<style scoped>
.loading-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #128df8 56%, #76c8ff 100%);
}

.loading-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background: url('@/assets/image/loading/bg.png') center center / cover no-repeat;
}

.loading-stage__header {
  display: flex;
  align-items: flex-start;
  padding: clamp(26px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px);
}

.loading-stage__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.loading-stage__content {
  position: relative;
  z-index: 2;
  display: grid;
  align-items: center;
  grid-template-rows: minmax(0, 3.2fr) auto minmax(0, 2.15fr);
  padding: 0 clamp(28px, 8vw, 92px);
}

.loading-stage__group {
  display: flex;
  flex-direction: column;
  align-items: center;
  grid-row: 2;
  width: 100%;
}

.loading-stage__progress {
  position: relative;
  z-index: 3;
  width: min(100%, 68vw, 595px);
  min-width: min(78vw, 280px);
  aspect-ratio: 595 / 100;
}

.loading-stage__progress-fill,
.loading-stage__progress-mask,
.loading-stage__progress-frame {
  position: absolute;
  display: block;
  user-select: none;
  -webkit-user-drag: none;
}

.loading-stage__progress-mask {
  top: 13%;
  left: 1.5%;
  width: 96.5%;
  height: 73%;
  overflow: hidden;
}

.loading-stage__progress-fill {
  inset: 0 auto 0 0;
  width: 100%;
  height: 100%;
  transform: translateX(-100%);
  animation: loading-progress-fill 1600ms ease-out forwards;
}

.loading-stage__progress-frame {
  inset: 0;
  width: 100%;
  height: 100%;
}

.loading-stage__text {
  margin: clamp(22px, 3.2vw, 30px) 0 0;
  color: #ffffff;
  font-family: var(--font-display);
  font-size: clamp(28px, calc(var(--stage-width) * 0.052), 49px);
  font-weight: 800;
  line-height: 1;
  text-align: center;
  letter-spacing: 0;
}

.loading-stage__hotspot {
  position: absolute;
  inset: 0;
  z-index: 5;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

@media (min-aspect-ratio: 3 / 4) {
  .loading-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .loading-stage__content {
    grid-template-rows: minmax(0, 2.75fr) auto minmax(0, 1.7fr);
  }
}

@keyframes loading-progress-fill {
  to {
    transform: translateX(0);
    transform: scaleX(1.2);
  }
}
</style>
