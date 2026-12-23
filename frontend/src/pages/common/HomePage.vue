<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import gameBgUrl from '@/assets/image/game/bg.png'
import gameOkBgUrl from '@/assets/image/game/game-ok-bg.png'
import personPaoUrl from '@/assets/image/game/runner-green.gif'
import bikeUrl from '@/assets/image/game/prop/单车.png'
import oilBarrelUrl from '@/assets/image/game/prop/油桶.png'
import starFragmentUrl from '@/assets/image/game/prop/星光碎片.png'
import magnetBraceletUrl from '@/assets/image/game/prop/磁力手环.png'
import neonShieldUrl from '@/assets/image/game/prop/霓虹护盾.png'
import speedShoesUrl from '@/assets/image/game/prop/疾风跑鞋.png'
import reviveBadgeUrl from '@/assets/image/game/prop/续命徽章.png'
import metalBoxUrl from '@/assets/image/game/prop/铁皮箱.png'
import bollardUrl from '@/assets/image/game/prop/路障墩.png'
import crashSoundUrl from '@/assets/image/game/sound/sfx-collision.mp3'
import eatSoundUrl from '@/assets/image/game/sound/sfx-collect-item.mp3'
import finishSoundUrl from '@/assets/image/game/sound/sfx-game-over.mp3'
import scoreSoundUrl from '@/assets/image/game/sound/sfx-score.mp3'
import bgmDynamicUrl from '@/assets/image/game/sound/bgm-game-dynamic.mp3'
import bgmHappyUrl from '@/assets/image/game/sound/bgm-game-happy.mp3'
import bannerUrl from '@/assets/image/index/banner.png'
import bgUrl from '@/assets/image/index/bg.png'
import gameUrl from '@/assets/image/index/game.png'
import individualUrl from '@/assets/image/index/individual.png'
import ruleUrl from '@/assets/image/index/rule.png'
import trailerUrl from '@/assets/image/index/trailer.png'
import workUrl from '@/assets/image/index/work.png'
import { onBeforeUnmount, onMounted } from 'vue'

import { scheduleIdlePreload } from '@/utils/assetPreload'

const version = '4.0.0'
const gamePreloadAssets = [
  gameOkBgUrl,
  gameBgUrl,
  personPaoUrl,
  starFragmentUrl,
  neonShieldUrl,
  speedShoesUrl,
  reviveBadgeUrl,
  magnetBraceletUrl,
  oilBarrelUrl,
  bikeUrl,
  bollardUrl,
  metalBoxUrl,
  crashSoundUrl,
  eatSoundUrl,
  finishSoundUrl,
  scoreSoundUrl,
  bgmDynamicUrl,
  bgmHappyUrl,
]

let cancelGamePreload: (() => void) | undefined

onMounted(() => {
  cancelGamePreload = scheduleIdlePreload(gamePreloadAssets, 1200)
})

onBeforeUnmount(() => {
  cancelGamePreload?.()
})
</script>

<template>
  <main class="home-page" aria-label="线上首页">
    <section class="home-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <p class="home-version" aria-label="当前版本�?">v{{ version }}</p>

      <header class="home-header">
        <img class="home-header__logo" :src="logoUrl" alt="HPE" />

        <RouterLink class="home-header__rule" to="/rules" aria-label="查看活动规则">
          <img :src="ruleUrl" alt="" aria-hidden="true" />
        </RouterLink>
      </header>

      <div class="home-content">
        <RouterLink class="home-banner" to="" aria-label="进入欢乐研学之旅">
          <img :src="bannerUrl" alt="" aria-hidden="true" />
        </RouterLink>

        <nav class="home-menu" aria-label="首页功能入口">
          <RouterLink class="home-menu__item" to="/works/home" aria-label="进入才艺大赛">
            <img :src="workUrl" alt="" aria-hidden="true" />
          </RouterLink>

          <RouterLink class="home-menu__item" to="/game" aria-label="进入游戏挑战">
            <img :src="gameUrl" alt="" aria-hidden="true" />
          </RouterLink>

          <RouterLink class="home-menu__item" to="/offline-preview" aria-label="线下预告">
            <img :src="trailerUrl" alt="" aria-hidden="true" />
          </RouterLink>

          <RouterLink class="home-menu__item" to="/profile" aria-label="进入个人中心">
            <img :src="individualUrl" alt="" aria-hidden="true" />
          </RouterLink>
        </nav>
      </div>
    </section>
  </main>
</template>

<style scoped>
.home-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #29b7ff 56%, #bdfcff 100%);
}

.home-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.home-header {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.home-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.home-header__rule {
  display: block;
  width: min(calc(var(--stage-width) * 0.075), 167px);
  transform: translateX(-35px)  translateY(-12px);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.home-header__rule img,
.home-banner img,
.home-menu__item img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.home-content {
  position: absolute;
  top: 30.5%;
  right: 5.4%;
  left: 5.4%;
  z-index: 1;
  display: grid;
  gap: 6px;
}

.home-banner {
  display: block;
  width: 100%;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.home-menu {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 6px 6px;
}

.home-menu__item {
  display: block;
  width: 100%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.home-banner:active,
.home-menu__item:active {
  transform: translateY(2px) scale(0.99);
}


.home-header__rule:hover,
.home-banner:hover,
.home-menu__item:hover {
  filter: brightness(1.04) drop-shadow(0 10px 16px rgba(0, 68, 255, 0.18));
}

.home-version {
  position: absolute;
  top: clamp(72px, 8.2vw, 118px);
  right: clamp(18px, 3.8vw, 36px);
  z-index: 4;
  margin: 0;
  padding: 0.22em 0.7em;
  color: rgba(255, 255, 255, 0.92);
  font-size: clamp(12px, calc(var(--stage-width) * 0.024), 20px);
  font-weight: 900;
  line-height: 1;
  letter-spacing: 0.04em;
  pointer-events: none;
  background: rgba(7, 25, 98, 0.28);
  border: 1px solid rgba(255, 255, 255, 0.42);
  border-radius: 999px;
  box-shadow: 0 4px 10px rgba(0, 55, 160, 0.16);
  transform: rotate(5deg);
}

@media (min-aspect-ratio: 3 / 4) {
  .home-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .home-content {
    top: 31%;
    gap: 6px;
  }

  .home-menu {
    gap: clamp(18px, 3.2vw, 30px) clamp(24px, 4.8vw, 45px);
  }
}
</style>
