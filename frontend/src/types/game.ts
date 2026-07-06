export interface GameRecordPayload {
  distance: number
  score: number
  duration: number
}

export interface GameRecord {
  id: string
  userId?: string
  nickname?: string
  employeeNo?: string
  distance: number
  score: number
  duration?: number
  rank: number
  playedAt?: string
}

export interface GameRankingItem {
  rank: number
  userId: string
  nickname?: string
  employeeNo?: string
  distance: number
  score: number
  duration?: number
}

export interface GameRankings {
  items: GameRankingItem[]
  mine?: GameRecord | null
}
