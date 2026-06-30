import type { RouteRecordRaw } from 'vue-router'

export const registrationRoutes: RouteRecordRaw[] = [
  {
    path: '/registration/upload',
    name: 'registration-upload',
    component: () => import('@/pages/registration/MaterialUploadPage.vue'),
    meta: { title: '资料上传页', requiresAuth: true },
  },
  {
    path: '/registration/status',
    name: 'registration-status',
    component: () => import('@/pages/registration/MaterialStatusPage.vue'),
    meta: { title: '资料审核状态', requiresAuth: true },
  },
  {
    path: '/registration/more-available',
    name: 'registration-more-available',
    component: () => import('@/pages/registration/MoreAvailablePage.vue'),
    meta: { title: '申请更多报名名额', requiresAuth: true },
  },
]
