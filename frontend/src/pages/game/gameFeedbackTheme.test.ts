import { strict as assert } from 'node:assert'
import test from 'node:test'

import { getCollectibleFeedbackTheme } from './gameFeedbackTheme.ts'

test('collectible feedback themes align each collectible to the requested tone', () => {
  assert.equal(getCollectibleFeedbackTheme('starlight').tone, 'yellow')
  assert.equal(getCollectibleFeedbackTheme('speedShoes').tone, 'green')
  assert.equal(getCollectibleFeedbackTheme('neonShield').tone, 'blue')
  assert.equal(getCollectibleFeedbackTheme('magnetBracelet').tone, 'red')
})

test('collectible feedback themes keep the expected toast copy', () => {
  assert.equal(getCollectibleFeedbackTheme('starlight').toastText, '星光碎片收集')
  assert.equal(getCollectibleFeedbackTheme('speedShoes').toastText, '冲刺激活')
  assert.equal(getCollectibleFeedbackTheme('neonShield').toastText, '护盾激活')
  assert.equal(getCollectibleFeedbackTheme('magnetBracelet').toastText, '磁力启动')
  assert.equal(getCollectibleFeedbackTheme('reviveBadge').toastText, '续命次数 +1')
})
