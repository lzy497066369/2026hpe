<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/game/bg.png'
import panelUrl from '@/assets/image/game/end-puop.png'
import returnButtonUrl from '@/assets/image/game/return-bg.png'
import replayButtonUrl from '@/assets/image/game/zailaiyiju.png'
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()

const record = computed(() => activityStore.latestGameRecord)
const score = computed(() => record.value?.score ?? 0)
const hasRecord = computed(() => record.value !== null)
const shouldShowRetrySync = computed(
  () =>
    activityStore.pendingGamePayload !== null &&
    (activityStore.gameSubmitStatus === 'failed' || activityStore.gameSubmitStatus === 'submitting'),
)
const submitLabel = computed(() => {
  if (activityStore.gameSubmitStatus === 'submitting') {
    return '成绩同步中，请稍候'
  }

  if (activityStore.gameSubmitStatus === 'success') {
    return '成绩已同步排行榜'
  }

  if (activityStore.gameSubmitStatus === 'failed') {
    return '网络异常，已保存本机成绩'
  }

  return '本次挑战已记录'
})

function go(path: string) {
  void router.push(path)
}

async function retrySyncRecord() {
  const payload = activityStore.pendingGamePayload
  if (!payload) {
    showAppError('暂无可同步的本机成绩，请重新开始挑战')
    return
  }

  try {
    await activityStore.syncGameRecord(payload)
    showAppSuccess('成绩已同步排行榜')
  } catch (error) {
    showAppError(getAppErrorMessage(error, '成绩同步失败，请稍后重试'))
  }
}
</script>

<template>
  <main class="game-result-page" aria-label="游戏结束">
    <section class="game-result-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <section class="game-result-panel" :style="{ backgroundImage: `url(${panelUrl})` }" aria-live="polite">
        <p class="game-result-title game-result-sr-only">游戏结束</p>
        <p class="game-result-caption game-result-sr-only">{{ hasRecord ? '您的得分是' : '暂无本次得分' }}</p>
        <strong class="game-result-score">{{ score }}</strong>
        <p class="game-result-unit">分数</p>
        <p class="game-result-status">{{ submitLabel }}</p>
        <button
          v-if="shouldShowRetrySync"
          class="game-result-retry"
          type="button"
          :disabled="activityStore.gameSubmitStatus === 'submitting'"
          @click="retrySyncRecord"
        >
          {{ activityStore.gameSubmitStatus === 'submitting' ? '同步中' : '重新同步成绩' }}
        </button>
      </section>

      <footer class="game-result-actions" aria-label="游戏结束操作">
        <button
          class="game-result-action game-result-action--image"
          :style="{ backgroundImage: `url(${replayButtonUrl})` }"
          type="button"
          aria-label="再来一局"
          @click="go('/game/play')"
        />
        <button class="game-result-action game-result-action--rank" type="button" @click="go('/game/rank')">
          查看排行
        </button>
        <button
          class="game-result-action game-result-action--image"
          :style="{ backgroundImage: `url(${returnButtonUrl})` }"
          type="button"
          aria-label="返回首页"
          @click="go('/home')"
        />
      </footer>
    </section>
  </main>
</template>

<style scoped>
.game-result-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: #12327b;
}

.game-result-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: 1fr auto;
  justify-items: center;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  isolation: isolate;
}

.game-result-stage::before {
  position: absolute;
  inset: 0;
  z-index: -1;
  content: "";
  background:
    radial-gradient(circle at 50% 35%, rgba(44, 94, 197, 0.16), transparent 26%),
    linear-gradient(180deg, rgba(2, 10, 44, 0.26), rgba(1, 7, 32, 0.62));
}

.game-result-panel {
  position: relative;
  align-self: end;
  display: block;
  width: min(68.2%, 641px);
  aspect-ratio: 641 / 538;
  padding: 0;
  margin-bottom: clamp(22px, 2.9dvh, 49px);
  color: #ffffff;
  text-align: center;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  filter: drop-shadow(0 clamp(14px, 2.4vw, 23px) clamp(13px, 2.7vw, 25px) rgba(8, 6, 56, 0.36));
  animation: result-panel-in 420ms steps(5, end) both;
}

.game-result-title,
.game-result-caption,
.game-result-unit,
.game-result-status {
  margin: 0;
}

.game-result-sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  white-space: nowrap;
  border: 0;
  clip: rect(0, 0, 0, 0);
}

.game-result-title {
  color: #fff6b7;
  font-size: clamp(32px, 6.6vw, 62px);
  font-weight: 950;
  line-height: 1;
  text-shadow:
    0 4px 0 #153e9b,
    0 7px 0 rgba(7, 16, 77, 0.46);
}

.game-result-caption {
  margin-top: clamp(28px, 4.4dvh, 74px);
  color: #e9f7ff;
  font-size: clamp(25px, 5.3vw, 50px);
  font-weight: 950;
  line-height: 1;
  text-shadow: 0 3px 0 #0c2f8a;
}

.game-result-score {
  position: absolute;
  top: 58%;
  left: 50%;
  display: block;
  max-width: 76%;
  overflow: hidden;
  color: #ffdc4b;
  font-size: clamp(54px, 13.2vw, 124px);
  font-weight: 950;
  line-height: 0.82;
  text-overflow: ellipsis;
  text-shadow:
    0 5px 0 #bc511c,
    0 9px 0 rgba(40, 14, 72, 0.42);
  transform: translate(-50%, -50%);
  white-space: nowrap;
}

.game-result-unit {
  position: absolute;
  top: 72%;
  left: 50%;
  margin-top: 0;
  color: #fff8cb;
  font-size: clamp(18px, 3.8vw, 36px);
  font-weight: 950;
  line-height: 1;
  text-shadow: 0 3px 0 #1741a4;
  transform: translateX(-50%);
}

.game-result-status {
  position: absolute;
  top: 82%;
  left: 50%;
  width: 76%;
  margin-top: 0;
  color: rgba(255, 255, 255, 0.86);
  font-size: clamp(12px, 2.5vw, 23px);
  font-weight: 900;
  line-height: 1.25;
  text-shadow: 0 2px 0 #18317d;
  transform: translateX(-50%);
}

.game-result-retry {
  position: absolute;
  top: 88%;
  left: 50%;
  min-height: clamp(36px, 6.4vw, 60px);
  padding: 0 clamp(18px, 3.8vw, 36px);
  margin-top: 0;
  color: #ffeb65;
  font-size: clamp(16px, 3vw, 28px);
  font-weight: 950;
  cursor: pointer;
  background: rgba(15, 34, 122, 0.82);
  border: clamp(2px, 0.45vw, 4px) solid #d9f7ff;
  box-shadow:
    0 clamp(4px, 0.8vw, 7px) 0 #07135d,
    inset 0 0 0 clamp(1px, 0.32vw, 3px) #285fe0;
  transform: translateX(-50%);
}

.game-result-actions {
  display: grid;
  justify-items: center;
  gap: clamp(16px, 2.3dvh, 39px);
  width: min(51%, 479px);
  padding-bottom: clamp(46px, 7.1dvh, 119px);
}

.game-result-action {
  display: grid;
  place-items: center;
  width: 100%;
  min-height: calc(min(var(--stage-width) * 0.51, 479px) * 153 / 479);
  padding: 0 clamp(20px, 4vw, 38px);
  color: #ffffff;
  font-size: clamp(30px, 6.1vw, 57px);
  font-weight: 950;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 4px 0 #1640a1,
    0 7px 0 rgba(7, 16, 77, 0.44);
  transition:
    filter 150ms ease,
    transform 150ms ease;
}

.game-result-action--rank {
  color: #ffffff;
  background:
    linear-gradient(180deg, #ff9d3d 0%, #f35f23 54%, #be2f13 100%);
  border: clamp(4px, 0.82vw, 8px) solid #fff8bd;
  border-radius: clamp(18px, 3.3vw, 31px);
  box-shadow:
    0 clamp(8px, 1.2vw, 12px) 0 #6f1b4f,
    inset 0 clamp(5px, 0.9vw, 8px) 0 rgba(255, 255, 255, 0.36),
    inset 0 clamp(-8px, -0.9vw, -5px) 0 rgba(75, 18, 86, 0.32);
}

.game-result-action:hover,
.game-result-retry:hover {
  filter: brightness(1.06) drop-shadow(0 8px 0 rgba(32, 14, 106, 0.26));
}

.game-result-action:active {
  transform: translateY(5px) scale(0.99);
}

.game-result-retry:active {
  transform: translateX(-50%) translateY(5px) scale(0.99);
}

.game-result-retry:disabled {
  cursor: not-allowed;
  filter: grayscale(0.28) opacity(0.72);
}

.game-result-retry:disabled:active {
  transform: translateX(-50%);
}

@keyframes result-panel-in {
  from {
    opacity: 0;
    transform: translateY(18px) scale(0.96);
  }

  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

@media (min-aspect-ratio: 3 / 4) {
  .game-result-stage {
    --stage-width: min(calc(100dvh * 941 / 1671), 941px);
  }
}

@media (max-height: 720px) {
  .game-result-panel {
    width: min(58%, 545px);
    margin-bottom: clamp(10px, 1.7dvh, 22px);
  }

  .game-result-score {
    font-size: clamp(62px, 13.4vw, 126px);
  }

  .game-result-actions {
    gap: clamp(9px, 1.5dvh, 16px);
    width: min(42%, 395px);
    padding-bottom: clamp(24px, 4.2dvh, 42px);
  }
}
</style>
