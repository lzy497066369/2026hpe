import type { RouteRecordRaw } from 'vue-router'

export const commonRoutes: RouteRecordRaw[] = [
  {
    path: '/home',
    name: 'home',
    component: () => import('@/pages/common/HomePage.vue'),
    meta: { title: '线上首页', requiresAuth: true },
  },
  {
    path: '/rules',
    name: 'rules',
    component: () => import('@/pages/common/RulesPage.vue'),
    meta: { title: '活动规则' },
  },
  {
    path: '/offline-preview',
    name: 'offline-preview',
    component: () => import('@/pages/common/OfflinePreviewPage.vue'),
    meta: { title: '线下预告', requiresAuth: true },
  },
  {
    path: '/clear-cache',
    name: 'clear-cache',
    component: () => import('@/pages/common/NotFoundPage.vue'),
    meta: { title: '清理缓存' },
  },
  {
    path: '/404',
    name: 'not-found',
    component: () => import('@/pages/common/NotFoundPage.vue'),
    meta: { title: '页面不存在' },
  },
  {
    path: '/game',
    name: 'game-home',
    component: () => import('@/pages/game/GameHomePage.vue'),
    meta: { title: '游戏首页', requiresAuth: true },
  },
  {
    path: '/game/play',
    name: 'game-play',
    component: () => import('@/pages/game/GamePlayPage.vue'),
    meta: { title: '游戏中', requiresAuth: true },
  },
  {
    path: '/game/result',
    name: 'game-result',
    component: () => import('@/pages/game/GameResultPage.vue'),
    meta: { title: '游戏结束', requiresAuth: true },
  },
  {
    path: '/game/rank',
    name: 'game-rank',
    component: () => import('@/pages/game/GameRankPage.vue'),
    meta: { title: '排行榜', requiresAuth: true },
  },
]
