<script setup lang="ts">
import { shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import rankingButtonUrl from '@/assets/image/game/ranking-list-bottom.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import confirmRuleUrl from '@/assets/image/game/rule/queren.png'
import ruleInfoUrl from '@/assets/image/game/rule/rule-info.png'
import ruleButtonUrl from '@/assets/image/game/rule-buttom.png'
import startButtonUrl from '@/assets/image/game/start-bottom.png'
import titleUrl from '@/assets/image/game/title.png'
import bgUrl from '@/assets/image/game/bg.png'
import { ACTIVITY_ENDED_MESSAGE, isActivityEnded } from '@/utils/activityDeadline'
import { showAppError } from '@/utils/message'

const router = useRouter()
const showRules = shallowRef(false)

function go(path: string) {
  void router.push(path)
}

function startGame() {
  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    return
  }

  go('/game/play')
}

function openRules() {
  showRules.value = true
}

function closeRules() {
  showRules.value = false
}
</script>

<template>
  <main class="game-home-page" aria-label="像素奇旅 E影随行游戏首页">
    <section class="game-home-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <h1 class="game-home-title">
        <img :src="titleUrl" alt="像素奇旅 E影随行" />
      </h1>

      <nav class="game-home-actions" aria-label="游戏操作">
        <button class="game-home-action game-home-action--start" type="button" @click="startGame">
          <img :src="startButtonUrl" alt="开始游戏" />
        </button>
        <button class="game-home-action game-home-action--rank" type="button" @click="go('/game/rank')">
          <img :src="rankingButtonUrl" alt="排行榜" />
        </button>
        <button class="game-home-action game-home-action--rule" type="button" @click="openRules">
          <img :src="ruleButtonUrl" alt="规则" />
        </button>
        <button
          class="game-home-action game-home-action--back game-home-back"
          type="button"
          aria-label="返回首页"
          :style="{ backgroundImage: `url(${returnButtonUrl})` }"
          @click="go('/home')"
        >
          返回首页
        </button>
      </nav>

      <div v-if="showRules" class="game-home-dialog" role="dialog" aria-modal="true" aria-label="游戏规则">
        <section class="game-home-dialog__panel" aria-label="规则说明">
          <img class="game-home-dialog__rules" :src="ruleInfoUrl" alt="游戏规则说明" />
          <button class="game-home-dialog__button" type="button" aria-label="确认规则" @click="closeRules">
            <img :src="confirmRuleUrl" alt="确认" />
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.game-home-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #1689ff 0%, #43d4ff 100%);
}

.game-home-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: minmax(0, 1fr);
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  isolation: isolate;
}

.game-home-title {
  position: absolute;
  top: clamp(156px, 23.8dvh, 225px);
  left: 50%;
  z-index: 1;
  width: min(72.5%, 682px);
  margin: 0;
  transform: translateX(-50%);
  animation: game-title-enter 520ms steps(5, end) both;
}

.game-home-title img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.game-home-actions {
  position: absolute;
  top: clamp(474px, 42.9dvh, 716px);
  left: 50%;
  z-index: 2;
  display: grid;
  justify-items: center;
  gap: clamp(21px, 2.4dvh, 40px);
  width: min(42.6%, 400px);
  transform: translateX(-50%);
}

.game-home-action {
  display: block;
  width: 100%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 160ms ease,
    transform 160ms ease;
  animation: game-button-enter 420ms steps(4, end) both;
}

.game-home-action--rank {
  animation-delay: 90ms;
}

.game-home-action--rule {
  animation-delay: 180ms;
}

.game-home-action--back {
  display: grid;
  place-items: center;
  aspect-ratio: 518 / 130;
  color: #ffffff;
  font-size: clamp(18px, calc(var(--stage-width) * 0.043), 40px);
  font-weight: 950;
  line-height: 1;
  background-color: transparent;
  background-repeat: no-repeat;
  background-position: center;
  background-size: 100% 100%;
  animation-delay: 270ms;
}

.game-home-action img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.game-home-action:active {
  transform: translateY(5px) scale(0.985);
}

.game-home-action:hover {
  filter: brightness(1.06) drop-shadow(0 10px 0 rgba(39, 21, 116, 0.32));
}

.game-home-dialog {
  position: absolute;
  inset: 0;
  z-index: 5;
  display: grid;
  place-items: start center;
  padding: clamp(100px, 10dvh, 221px) 0 clamp(32px, 4dvh, 56px);
  background: rgba(6, 13, 70, 0.2);
}

.game-home-dialog__panel {
  display: grid;
  justify-items: center;
  width: min(calc(var(--stage-width) * 0.65), 659px);
  filter: drop-shadow(0 clamp(8px, 1.7vw, 16px) clamp(12px, 2.8vw, 26px) rgba(16, 8, 70, 0.38));
}

.game-home-dialog__rules {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
  aspect-ratio:100/180;
}

.game-home-dialog__button {
  display: block;
  width: min(82.4%, 551px);
  padding: 0;
  margin-top: clamp(22px, 2.8dvh, 47px);
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 160ms ease,
    transform 160ms ease;
}

.game-home-dialog__button img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.game-home-dialog__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 0 rgba(39, 21, 116, 0.28));
}

.game-home-dialog__button:active {
  transform: translateY(4px) scale(0.99);
}

.game-home-back:focus-visible,
.game-home-action:focus-visible,
.game-home-dialog__button:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

@keyframes game-title-enter {
  from {
    opacity: 0;
    transform: translate(-50%, -12px) scale(0.94);
  }

  to {
    opacity: 1;
    transform: translate(-50%, 0) scale(1);
  }
}

@keyframes game-button-enter {
  from {
    opacity: 0;
    transform: translateY(16px);
  }

  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@media (min-aspect-ratio: 3 / 4) {
  .game-home-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .game-home-title {
    top: clamp(112px, 20dvh, 168px);
    width: min(68%, 640px);
  }

  .game-home-actions {
    top: clamp(356px, 40dvh, 500px);
    gap: clamp(13px, 1.9dvh, 24px);
    width: min(40%, 380px);
  }

  .game-home-dialog {
    padding-top: clamp(88px, 12dvh, 132px);
  }

  .game-home-dialog__panel {
    width: min(calc(var(--stage-width) * 0.65), 659px);
  }

  .game-home-dialog__button {
    margin-top: clamp(12px, 2dvh, 24px);
  }
}
</style>
