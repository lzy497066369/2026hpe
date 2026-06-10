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
    path: '/lottery/claim/shipping/:recordId',
    name: 'prize-claim-shipping',
    component: () => import('@/pages/lottery/PrizeClaimShippingPage.vue'),
    meta: { title: '奖品领取方式（邮寄）', requiresAuth: true },
  },
  {
    path: '/lottery/claim/pickup/:recordId',
    name: 'prize-claim-pickup',
    component: () => import('@/pages/lottery/PrizeClaimPickupPage.vue'),
    meta: { title: '奖品领取方式（现场领取）', requiresAuth: true },
  },
]
