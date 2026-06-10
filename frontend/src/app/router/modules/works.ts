import type { RouteRecordRaw } from 'vue-router'

export const worksRoutes: RouteRecordRaw[] = [
  {
    path: '/works/home',
    name: 'works-home',
    component: () => import('@/pages/works/WorksHomePage.vue'),
    meta: { title: '才艺大赛首页' },
  },
  {
    path: '/works/list',
    name: 'works-list',
    component: () => import('@/pages/works/WorksListPage.vue'),
    meta: { title: '作品列表页' },
  },
  {
    path: '/works/submit/traditional',
    name: 'work-submit-traditional',
    component: () => import('@/pages/works/WorkSubmitTraditionalPage.vue'),
    meta: { title: '上传作品（传统）', requiresAuth: true },
  },
  {
    path: '/works/submit/ai',
    name: 'work-submit-ai',
    component: () => import('@/pages/works/WorkSubmitAiPage.vue'),
    meta: { title: '上传作品（AI）', requiresAuth: true },
  },
  {
    path: '/works/detail',
    name: 'work-detail',
    component: () => import('@/pages/works/WorkDetailPage.vue'),
    meta: { title: '作品详情' },
  },
  {
    path: '/works/detail/:workType/:workId',
    redirect: '/works/detail',
  },
  {
    path: '/works/mine',
    name: 'my-works',
    component: () => import('@/pages/works/MyWorksPage.vue'),
    meta: { title: '我的作品页', requiresAuth: true },
  },
]
