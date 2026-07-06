import type { RouteRecordRaw } from 'vue-router'

export const profileRoutes: RouteRecordRaw[] = [
  {
    path: '/profile',
    name: 'profile',
    component: () => import('@/pages/profile/ProfilePage.vue'),
    meta: { title: '个人中心页', requiresAuth: true },
  },
  {
    path: '/profile/gift-receive',
    name: 'profile-gift-receive',
    component: () => import('@/pages/profile/GiftReceivePage.vue'),
    meta: { title: '礼品接收方式', requiresAuth: true },
  },
]
