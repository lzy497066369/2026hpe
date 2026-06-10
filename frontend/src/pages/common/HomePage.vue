<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import bannerUrl from '@/assets/image/index/banner.png'
import bgUrl from '@/assets/image/index/bg.png'
import gameUrl from '@/assets/image/index/game.png'
import individualUrl from '@/assets/image/index/individual.png'
import ruleUrl from '@/assets/image/index/rule.png'
import trailerUrl from '@/assets/image/index/trailer.png'
import workUrl from '@/assets/image/index/work.png'
</script>

<template>
  <main class="home-page" aria-label="线上首页">
    <section class="home-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="home-header">
        <img class="home-header__logo" :src="logoUrl" alt="HPE" />

        <RouterLink class="home-header__rule" to="/rules" aria-label="查看活动规则">
          <img :src="ruleUrl" alt="" aria-hidden="true" />
        </RouterLink>
      </header>

      <div class="home-content">
        <RouterLink class="home-banner" to="/registration/upload" aria-label="进入欢乐研学之旅">
          <img :src="bannerUrl" alt="" aria-hidden="true" />
        </RouterLink>

        <nav class="home-menu" aria-label="首页功能入口">
          <RouterLink class="home-menu__item" to="/works/home" aria-label="进入才艺大赛">
            <img :src="workUrl" alt="" aria-hidden="true" />
          </RouterLink>

          <RouterLink class="home-menu__item" to="/game" aria-label="进入游戏挑战">
            <img :src="gameUrl" alt="" aria-hidden="true" />
          </RouterLink>

          <button class="home-menu__item home-menu__item--disabled" type="button" aria-label="线下预告">
            <img :src="trailerUrl" alt="" aria-hidden="true" />
          </button>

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
  padding: clamp(24px, 4.8vw, 45px) clamp(30px, 5.4vw, 51px) 0;
}

.home-header__logo {
  display: block;
  width: clamp(116px, 23.2vw, 218px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.home-header__rule {
  display: block;
  width: min(calc(var(--stage-width) * 0.178), 167px);
  margin-top: min(0.6dvh, 10px);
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
  top: 31.6%;
  right: 5.4%;
  left: 5.4%;
  z-index: 1;
  display: grid;
  gap: clamp(24px, 4.6vw, 43px);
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
  gap: clamp(24px, 4vw, 38px) clamp(28px, 5.9vw, 55px);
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

.home-header__rule:active,
.home-banner:active,
.home-menu__item:active {
  transform: translateY(2px) scale(0.99);
}

.home-header__rule:hover,
.home-banner:hover,
.home-menu__item:hover {
  filter: brightness(1.04) drop-shadow(0 10px 16px rgba(0, 68, 255, 0.18));
}

.home-menu__item--disabled {
  cursor: default;
}

.home-menu__item--disabled:active {
  transform: none;
}

@media (min-aspect-ratio: 3 / 4) {
  .home-stage {
    --stage-width: min(calc(100dvh * 941 / 1670), 941px);
  }
}

@media (max-height: 720px) {
  .home-content {
    top: 31%;
    gap: clamp(18px, 3.5vw, 30px);
  }

  .home-menu {
    gap: clamp(18px, 3.2vw, 30px) clamp(24px, 4.8vw, 45px);
  }
}
</style>
