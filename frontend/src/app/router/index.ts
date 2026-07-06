import { createRouter, createWebHashHistory } from 'vue-router'

import { authRoutes } from './modules/auth'
import { commonRoutes } from './modules/common'
import { lotteryRoutes } from './modules/lottery'
import { previewRoutes } from './modules/preview'
import { profileRoutes } from './modules/profile'
import { registrationRoutes } from './modules/registration'
import { worksRoutes } from './modules/works'
import { setupAuthGuard } from '../guards/authGuard'

export const router = createRouter({
  history: createWebHashHistory(),
  routes: [
    { path: '/', redirect: '/loading' },
    ...authRoutes,
    ...commonRoutes,
    ...registrationRoutes,
    ...worksRoutes,
    ...lotteryRoutes,
    ...profileRoutes,
    ...previewRoutes,
    {
      path: '/:pathMatch(.*)+',
      name: 'not-found-catch',
      component: () => import('@/pages/common/NotFoundPage.vue'),
      meta: { title: '页面不存在' },
    },
  ],
  scrollBehavior() {
    return { top: 0 }
  },
})

setupAuthGuard(router)
