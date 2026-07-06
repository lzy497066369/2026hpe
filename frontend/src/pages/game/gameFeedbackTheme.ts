import type { PixelRunnerCollectibleKind } from '@/composables/game/usePixelRunnerGame'

export type GameFeedbackTone = 'yellow' | 'green' | 'blue' | 'red' | 'pink'

interface CollectibleFeedbackTheme {
  tone: GameFeedbackTone
  toastText: string
}

const collectibleFeedbackThemeMap: Record<PixelRunnerCollectibleKind, CollectibleFeedbackTheme> = {
  starlight: {
    tone: 'yellow',
    toastText: '星光碎片收集',
  },
  neonShield: {
    tone: 'blue',
    toastText: '护盾激活',
  },
  speedShoes: {
    tone: 'green',
    toastText: '冲刺激活',
  },
  reviveBadge: {
    tone: 'pink',
    toastText: '续命次数 +1',
  },
  magnetBracelet: {
    tone: 'red',
    toastText: '磁力启动',
  },
}

export function getCollectibleFeedbackTheme(kind: PixelRunnerCollectibleKind) {
  return collectibleFeedbackThemeMap[kind]
}
