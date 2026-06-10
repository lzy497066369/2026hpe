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
