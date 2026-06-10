import { shallowRef } from 'vue'

import type { LotteryRecord } from '@/types/lottery'

export function useLotteryFlow() {
  const latestRecord = shallowRef<LotteryRecord | null>(null)
  const isDrawing = shallowRef(false)

  async function draw() {
    isDrawing.value = true
    try {
      // The backend is the only source of truth for qualification and result.
    } finally {
      isDrawing.value = false
    }
  }

  return {
    latestRecord,
    isDrawing,
    draw,
  }
}
