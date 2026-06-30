<script setup lang="ts">
import { shallowRef } from 'vue'

const isClearing = shallowRef(false)
const version = 'v1.1.2'

async function clearBrowserCacheAndReload() {
  if (isClearing.value) {
    return
  }

  isClearing.value = true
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
  <main class="clear-cache-page" aria-label="清理本地缓存">
    <section class="clear-cache-panel">
      <p class="clear-cache-version">{{ version }}</p>
      <button class="clear-cache-button" type="button" :disabled="isClearing" @click="clearBrowserCacheAndReload">
        {{ isClearing ? '正在清理...' : '清除缓存' }}
      </button>
    </section>
  </main>
</template>

<style scoped>
.clear-cache-page {
  display: grid;
  min-height: 100dvh;
  place-items: center;
  color: #ffffff;
  background: #0a2b7a;
}

.clear-cache-panel {
  display: grid;
  gap: 20px;
  justify-items: center;
}

.clear-cache-version {
  margin: 0;
  color: rgba(255, 255, 255, 0.86);
  font-size: 18px;
  font-weight: 800;
}

.clear-cache-button {
  min-width: 180px;
  min-height: 48px;
  padding: 0 24px;
  color: #0a2b7a;
  font-size: 18px;
  font-weight: 900;
  cursor: pointer;
  background: #ffffff;
  border: 0;
  border-radius: 8px;
}

.clear-cache-button:disabled {
  cursor: not-allowed;
  opacity: 0.72;
}
</style>
