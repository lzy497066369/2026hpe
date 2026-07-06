export const RouteName = {
  Loading: 'loading',
  Login: 'login',
  Home: 'home',
  Rules: 'rules',
  RegistrationMoreAvailable: 'registration-more-available',
  RegistrationUpload: 'registration-upload',
  RegistrationStatus: 'registration-status',
  WorksHome: 'works-home',
  WorksList: 'works-list',
  WorkSubmitTraditional: 'work-submit-traditional',
  WorkSubmitAi: 'work-submit-ai',
  WorkDetail: 'work-detail',
  MyWorks: 'my-works',
  LotteryHome: 'lottery-home',
  MyPrizes: 'my-prizes',
  Profile: 'profile',
  GameHome: 'game-home',
  GamePlay: 'game-play',
  GameResult: 'game-result',
  GameRank: 'game-rank',
} as const

export type RouteNameValue = (typeof RouteName)[keyof typeof RouteName]
