import type { RouteRecordRaw } from 'vue-router'

export const lotteryRoutes: RouteRecordRaw[] = [
  {
    path: '/lottery',
    name: 'lottery-home',
    component: () => import('@/pages/lottery/LotteryHomePage.vue'),
    meta: { title: '抽奖中心', requiresAuth: true },
  },
  {
    path: '/lottery/prizes',
    name: 'my-prizes',
    component: () => import('@/pages/lottery/MyPrizePage.vue'),
    meta: { title: '我的奖品', requiresAuth: true },
  },
  {
    path: '/lottery/announcement',
    name: 'lottery-announcement',
    component: () => import('@/pages/lottery/LotteryAnnouncementPage.vue'),
    meta: { title: '获奖公示', requiresAuth: true },
  },
]
