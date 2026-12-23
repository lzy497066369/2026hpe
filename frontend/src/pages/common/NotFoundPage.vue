<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import { shallowRef } from 'vue'

const isRefreshing = shallowRef(false)
const version = '4.0.0'

async function refreshProgram() {
  if (isRefreshing.value) {
    return
  }

  isRefreshing.value = true
  window.localStorage.clear()
  window.sessionStorage.clear()

  if ('caches' in window) {
    const cacheNames = await window.caches.keys()
    await Promise.all(cacheNames.map((cacheName) => window.caches.delete(cacheName)))
  }

  window.location.replace(`${window.location.origin}${window.location.pathname}#/login`)
}
</script>

<template>
  <main class="not-found-page" aria-label="页面不存在">
    <section class="not-found-panel">
      <img class="not-found-logo" :src="logoUrl" alt="HPE" />
      <p class="not-found-version">{{ version }}</p>
      <p class="not-found-code">404</p>
      <h1 class="not-found-title">页面走丢了</h1>
      <p class="not-found-description">当前访问的页面不存在，请清除本地登录信息后重新返回。</p>
      <button class="not-found-button" type="button" :disabled="isRefreshing" @click="refreshProgram">
        {{ isRefreshing ? '正在清理...' : '刷新程序' }}
      </button>
    </section>
  </main>
</template>

<style scoped>
.not-found-page {
  display: grid;
  min-height: 100dvh;
  place-items: center;
  padding: 24px;
  color: #ffffff;
  background:
    radial-gradient(circle at top, rgba(84, 193, 255, 0.35), transparent 42%),
    linear-gradient(180deg, #0054f0 0%, #0c2f86 100%);
}

.not-found-panel {
  display: grid;
  width: min(100%, 420px);
  gap: 14px;
  justify-items: center;
  padding: 40px 28px;
  text-align: center;
}

.not-found-logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.not-found-code {
  margin: 0;
  color: #9de6ff;
  font-size: 56px;
  font-weight: 900;
  line-height: 1;
}

.not-found-version {
  margin: 0;
  color: rgba(255, 255, 255, 0.78);
  font-size: 16px;
  font-weight: 800;
  line-height: 1;
}

.not-found-title {
  margin: 0;
  font-size: 28px;
  font-weight: 900;
  line-height: 1.2;
}

.not-found-description {
  margin: 0;
  color: rgba(255, 255, 255, 0.84);
  font-size: 15px;
  line-height: 1.6;
}

.not-found-button {
  min-width: 168px;
  min-height: 48px;
  margin-top: 6px;
  padding: 0 24px;
  color: #ffffff;
  font-size: 16px;
  font-weight: 900;
  cursor: pointer;
  background: linear-gradient(180deg, #ffffff 0%, #c8f2ff 100%);
  border: 0;
  border-radius: 999px;
  box-shadow: 0 10px 24px rgba(0, 0, 0, 0.2);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.not-found-button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.not-found-button:active {
  transform: translateY(2px) scale(0.99);
}

.not-found-button:disabled {
  cursor: progress;
  opacity: 0.72;
}
</style>
