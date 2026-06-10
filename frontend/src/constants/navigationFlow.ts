import type { DesignAction } from '@/components/layout/DesignScreenPage.vue'

export const loadingActions: DesignAction[] = [
  { label: '进入登录页', to: '/login', top: 1280, left: 182, width: 576, height: 116 },
]

export const loginActions: DesignAction[] = [
  { label: '登录并进入线上首页', to: '/home', top: 1238, left: 180, width: 580, height: 118 },
  { label: '查看规则', to: '/login?dialog=rules', variant: 'secondary' },
]

export const loginRulesActions: DesignAction[] = [
  { label: '已阅读，返回登录', to: '/login', top: 1278, left: 183, width: 574, height: 120 },
  { label: '联系项目组', to: '/login?dialog=contact', variant: 'secondary' },
]

export const contactOrganizerActions: DesignAction[] = [
  { label: '返回规则', to: '/login?dialog=rules' },
  { label: '返回登录', to: '/login', variant: 'secondary' },
]

export const homeActions: DesignAction[] = [
  { label: '去上传材料', to: '/registration/upload' },
  { label: '才艺大赛', to: '/works/home' },
  { label: '游戏', to: '/game' },
  { label: '我的作品', to: '/works/mine' },
  { label: '抽奖中心', to: '/lottery' },
  { label: '个人中心', to: '/profile' },
]

export const gameActions: DesignAction[] = [
  { label: '开始游戏', to: '/game/play' },
  { label: '查看排行榜', to: '/game/rank' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const gamePlayActions: DesignAction[] = [
  { label: '结束游戏', to: '/game/result' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const gameResultActions: DesignAction[] = [
  { label: '查看排行榜', to: '/game/rank' },
  { label: '再玩一次', to: '/game/play' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const registrationUploadActions: DesignAction[] = [
  { label: '提交材料', to: '/registration/status?status=submitted', top: 1268, left: 181, width: 580, height: 116 },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const registrationStatusActions: DesignAction[] = [
  { label: '上传传统作品', to: '/works/submit/traditional' },
  { label: '上传 AI 作品', to: '/works/submit/ai' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const worksHomeActions: DesignAction[] = [
  { label: '传统创作上传', to: '/works/submit/traditional' },
  { label: 'AI 创作上传', to: '/works/submit/ai' },
  { label: '作品详情', to: '/works/detail' },
  { label: '我的作品', to: '/works/mine' },
]

export const traditionalWorkSubmitActions: DesignAction[] = [
  { label: '提交作品成功', to: '/works/submit/traditional?result=success', top: 1410, left: 180, width: 580, height: 116 },
  { label: '返回才艺首页', to: '/works/home', variant: 'secondary' },
]

export const aiWorkSubmitActions: DesignAction[] = [
  { label: '提交作品成功', to: '/works/submit/ai?result=success', top: 1410, left: 180, width: 580, height: 116 },
  { label: '返回才艺首页', to: '/works/home', variant: 'secondary' },
]

export const workSubmitSuccessActions: DesignAction[] = [
  { label: '查看我的作品', to: '/works/mine?state=multiple' },
  { label: '返回才艺首页', to: '/works/home', variant: 'secondary' },
]

export const workDetailActions: DesignAction[] = [
  { label: '确认投票', to: '/works/detail?vote=confirm' },
  { label: '返回才艺首页', to: '/works/home', variant: 'secondary' },
]

export const voteConfirmActions: DesignAction[] = [
  { label: '确认投票', to: '/works/detail' },
  { label: '取消', to: '/works/detail', variant: 'secondary' },
]

export const myWorksActions: DesignAction[] = [
  { label: '编辑作品信息', to: '/works/mine?dialog=edit' },
  { label: '上传传统作品', to: '/works/submit/traditional' },
  { label: '上传 AI 作品', to: '/works/submit/ai' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const workEditActions: DesignAction[] = [
  { label: '保存修改', to: '/works/mine?state=multiple' },
  { label: '取消', to: '/works/mine?state=multiple', variant: 'secondary' },
]

export const lotteryActions: DesignAction[] = [
  { label: '可抽奖弹窗', to: '/lottery?dialog=eligible' },
  { label: '中奖弹窗', to: '/lottery?dialog=win' },
  { label: '未中奖弹窗', to: '/lottery?dialog=lose' },
  { label: '我的奖品', to: '/lottery/prizes' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]

export const lotteryDialogActions: DesignAction[] = [
  { label: '我的奖品', to: '/lottery/prizes' },
  { label: '返回抽奖中心', to: '/lottery', variant: 'secondary' },
]

export const prizeActions: DesignAction[] = [
  { label: '填写邮寄信息', to: '/profile?claim=shipping' },
  { label: '现场领取信息', to: '/profile?claim=pickup' },
  { label: '返回抽奖中心', to: '/lottery', variant: 'secondary' },
]

export const profileActions: DesignAction[] = [
  { label: '我的奖品', to: '/lottery/prizes' },
  { label: '我的作品', to: '/works/mine' },
  { label: '返回首页', to: '/home', variant: 'secondary' },
]
