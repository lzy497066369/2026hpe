export interface DesignPageManifestItem {
  sequence: string
  designName: string
  routeName?: string
  componentName: string
  filePath: string
  businessDomain: 'auth' | 'registration' | 'works' | 'voting' | 'lottery' | 'profile' | 'common' | 'game'
  kind: 'page' | 'dialog' | 'state' | 'out-of-scope'
  host?: string
}

export const designPageManifest: DesignPageManifestItem[] = [
  { sequence: 'P1-1', designName: '规则（加载完弹出）', componentName: 'EntryRulesDialog', filePath: 'src/components/business/registration/EntryRulesDialog.vue', businessDomain: 'registration', kind: 'dialog', host: 'LoadingPage' },
  { sequence: 'P1-2', designName: '加载页', routeName: 'loading', componentName: 'LoadingPage', filePath: 'src/pages/auth/LoadingPage.vue', businessDomain: 'auth', kind: 'page' },
  { sequence: 'P1-3', designName: '登录页', routeName: 'login', componentName: 'LoginPage', filePath: 'src/pages/auth/LoginPage.vue', businessDomain: 'auth', kind: 'page' },
  { sequence: 'P1-3A', designName: '线上首页', routeName: 'home', componentName: 'HomePage', filePath: 'src/pages/common/HomePage.vue', businessDomain: 'common', kind: 'page' },
  { sequence: 'P1-4', designName: '联系组委会弹窗', componentName: 'ContactOrganizerDialog', filePath: 'src/components/business/registration/ContactOrganizerDialog.vue', businessDomain: 'registration', kind: 'dialog', host: 'EntryRulesDialog' },
  { sequence: 'P2-1', designName: '材料审核通过弹窗', componentName: 'RegistrationResultDialog', filePath: 'src/components/business/registration/RegistrationResultDialog.vue', businessDomain: 'registration', kind: 'state', host: 'MaterialStatusPage' },
  { sequence: 'P2-2', designName: '材料审核中弹窗', componentName: 'RegistrationResultDialog', filePath: 'src/components/business/registration/RegistrationResultDialog.vue', businessDomain: 'registration', kind: 'state', host: 'MaterialStatusPage' },
  { sequence: 'P2-3', designName: '材料提交成功弹窗', componentName: 'RegistrationResultDialog', filePath: 'src/components/business/registration/RegistrationResultDialog.vue', businessDomain: 'registration', kind: 'state', host: 'MaterialUploadPage' },
  { sequence: 'P2-4', designName: '资料上传页', routeName: 'registration-upload', componentName: 'MaterialUploadPage', filePath: 'src/pages/registration/MaterialUploadPage.vue', businessDomain: 'registration', kind: 'page' },
  { sequence: 'P3-1', designName: '才艺大赛首页', routeName: 'works-home', componentName: 'WorksHomePage', filePath: 'src/pages/works/WorksHomePage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P3-2', designName: '作品列表页', routeName: 'works-list', componentName: 'WorksListPage', filePath: 'src/pages/works/WorksListPage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P3-3', designName: '上传作品（传统）', routeName: 'work-submit-traditional', componentName: 'WorkSubmitTraditionalPage', filePath: 'src/pages/works/WorkSubmitTraditionalPage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P3-4', designName: '上传作品（智能创作）', routeName: 'work-submit-ai', componentName: 'WorkSubmitAiPage', filePath: 'src/pages/works/WorkSubmitAiPage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P4-1', designName: '确认投票弹窗', componentName: 'VoteConfirmDialog', filePath: 'src/components/business/voting/VoteConfirmDialog.vue', businessDomain: 'voting', kind: 'dialog', host: 'WorkDetailPage' },
  { sequence: 'P4-2', designName: '作品详情', routeName: 'work-detail', componentName: 'WorkDetailPage', filePath: 'src/pages/works/WorkDetailPage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P4-4', designName: '提交作品成功', componentName: 'DesignScreenPage', filePath: 'src/pages/works/WorkSubmitTraditionalPage.vue / src/pages/works/WorkSubmitAiPage.vue', businessDomain: 'works', kind: 'state', host: 'WorkSubmitTraditionalPage / WorkSubmitAiPage' },
  { sequence: 'P5-1', designName: '我的作品（多作品）', routeName: 'my-works', componentName: 'MyWorksPage', filePath: 'src/pages/works/MyWorksPage.vue', businessDomain: 'works', kind: 'state' },
  { sequence: 'P5-2', designName: '奖品领取方式（邮寄）', routeName: 'prize-claim-shipping', componentName: 'PrizeClaimShippingPage', filePath: 'src/pages/lottery/PrizeClaimShippingPage.vue', businessDomain: 'lottery', kind: 'page' },
  { sequence: 'P5-3', designName: '奖品领取方式（现场领取）', routeName: 'prize-claim-pickup', componentName: 'PrizeClaimPickupPage', filePath: 'src/pages/lottery/PrizeClaimPickupPage.vue', businessDomain: 'lottery', kind: 'page' },
  { sequence: 'P5-4', designName: '我的作品页', routeName: 'my-works', componentName: 'MyWorksPage', filePath: 'src/pages/works/MyWorksPage.vue', businessDomain: 'works', kind: 'page' },
  { sequence: 'P6-1', designName: '抽奖中心', routeName: 'lottery-home', componentName: 'LotteryHomePage', filePath: 'src/pages/lottery/LotteryHomePage.vue', businessDomain: 'lottery', kind: 'page' },
  { sequence: 'P6-2', designName: '我的奖品（展示已获得的奖）', routeName: 'my-prizes', componentName: 'MyPrizePage', filePath: 'src/pages/lottery/MyPrizePage.vue', businessDomain: 'lottery', kind: 'page' },
  { sequence: 'P6-3', designName: '编辑作品信息弹窗', componentName: 'WorkEditDialog', filePath: 'src/components/business/works/WorkEditDialog.vue', businessDomain: 'works', kind: 'dialog', host: 'MyWorksPage' },
  { sequence: 'P6-4', designName: '不可抽奖弹窗', componentName: 'LotteryQualificationDialog', filePath: 'src/components/business/lottery/LotteryQualificationDialog.vue', businessDomain: 'lottery', kind: 'state', host: 'LotteryHomePage' },
  { sequence: 'P7-1', designName: '可抽奖弹窗', componentName: 'LotteryQualificationDialog', filePath: 'src/components/business/lottery/LotteryQualificationDialog.vue', businessDomain: 'lottery', kind: 'state', host: 'LotteryHomePage' },
  { sequence: 'P7-2', designName: '未中奖弹窗', componentName: 'LotteryResultDialog', filePath: 'src/components/business/lottery/LotteryResultDialog.vue', businessDomain: 'lottery', kind: 'state', host: 'LotteryHomePage' },
  { sequence: 'P7-3', designName: '中奖弹窗', componentName: 'LotteryResultDialog', filePath: 'src/components/business/lottery/LotteryResultDialog.vue', businessDomain: 'lottery', kind: 'state', host: 'LotteryHomePage' },
  { sequence: 'P7-4', designName: '规则', routeName: 'rules', componentName: 'RulesPage', filePath: 'src/pages/common/RulesPage.vue', businessDomain: 'common', kind: 'page' },
  { sequence: 'P8-1', designName: '游戏首页', routeName: 'game-home', componentName: 'GameHomePage', filePath: 'src/pages/game/GameHomePage.vue', businessDomain: 'game', kind: 'page' },
  { sequence: 'P8-2', designName: '游戏中', routeName: 'game-play', componentName: 'GamePlayPage', filePath: 'src/pages/game/GamePlayPage.vue', businessDomain: 'game', kind: 'page' },
  { sequence: 'P8-3', designName: '游戏结束', routeName: 'game-result', componentName: 'GameResultPage', filePath: 'src/pages/game/GameResultPage.vue', businessDomain: 'game', kind: 'page' },
  { sequence: 'P8-4', designName: '排行榜', routeName: 'game-rank', componentName: 'GameRankPage', filePath: 'src/pages/game/GameRankPage.vue', businessDomain: 'game', kind: 'page' },
  { sequence: 'P8-5', designName: '游戏规则', componentName: 'GameHomePage', filePath: 'src/pages/game/GameHomePage.vue', businessDomain: 'game', kind: 'state', host: 'GameHomePage' },
  { sequence: 'DOC-1', designName: '个人中心页', routeName: 'profile', componentName: 'ProfilePage', filePath: 'src/pages/profile/ProfilePage.vue', businessDomain: 'profile', kind: 'page' },
]
