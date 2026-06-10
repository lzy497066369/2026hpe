import type { RouteRecordRaw } from 'vue-router'

export const previewRoutes: RouteRecordRaw[] = [
  {
    path: '/preview/dialogs/entry-rules',
    name: 'preview-entry-rules',
    component: () => import('@/pages/preview/dialogs/EntryRulesPreviewPage.vue'),
    meta: { title: '规则弹窗预览' },
  },
  {
    path: '/preview/dialogs/registration',
    name: 'preview-registration-dialogs',
    component: () => import('@/pages/preview/dialogs/RegistrationDialogsPreviewPage.vue'),
    meta: { title: '报名弹窗预览' },
  },
  {
    path: '/preview/dialogs/voting',
    name: 'preview-voting-dialogs',
    component: () => import('@/pages/preview/dialogs/VotingDialogsPreviewPage.vue'),
    meta: { title: '投票弹窗预览' },
  },
  {
    path: '/preview/dialogs/lottery',
    name: 'preview-lottery-dialogs',
    component: () => import('@/pages/preview/dialogs/LotteryDialogsPreviewPage.vue'),
    meta: { title: '抽奖弹窗预览' },
  },
]
