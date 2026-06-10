import type { RouteRecordRaw } from 'vue-router'

export const authRoutes: RouteRecordRaw[] = [
  {
    path: '/loading',
    name: 'loading',
    component: () => import('@/pages/auth/LoadingPage.vue'),
    meta: { title: '加载页' },
  },
  {
    path: '/login',
    name: 'login',
    component: () => import('@/pages/auth/LoginPage.vue'),
    meta: { title: '登录页' },
  },
]
