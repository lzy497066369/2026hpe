import type { GameRecord, GameRecordPayload, GameRankings } from '@/types/game'

import { request } from '../http/client'

export function submitGameRecord(payload: GameRecordPayload) {
  return request<GameRecord>('/api/v1/game/records', {
    method: 'POST',
    body: JSON.stringify(payload),
  })
}

export function getGameRankings(limit = 30) {
  return request<GameRankings>(`/api/v1/game/rankings?limit=${limit}`)
}
