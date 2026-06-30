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
    path: '/clear-cache',
    name: 'clear-cache',
    component: () => import('@/pages/common/ClearCachePage.vue'),
    meta: { title: '清理缓存' },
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
    path: '/game/three-play',
    name: 'game-three-play',
    component: () => import('@/pages/game/GameThreePlayPage.vue'),
    meta: { title: '3D 跑酷试玩', requiresAuth: true },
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
