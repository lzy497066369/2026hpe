import { strict as assert } from 'node:assert'
import test from 'node:test'

import {
  getPixelEntityHitbox,
  getPixelRunnerHitbox,
  intersects,
} from './runnerCollision.ts'

test('pixel runner hitboxes ignore transparent sprite edges between adjacent lanes', () => {
  const playerRect = {
    left: 158,
    top: 480,
    right: 216,
    bottom: 564,
  }
  const entityRect = {
    left: 212,
    top: 500,
    right: 284,
    bottom: 572,
  }

  assert.equal(intersects(playerRect, entityRect), true)
  assert.equal(intersects(getPixelRunnerHitbox(playerRect), getPixelEntityHitbox(entityRect)), false)
})

test('pixel runner hitboxes still collide on the same lane', () => {
  const playerRect = {
    left: 158,
    top: 480,
    right: 216,
    bottom: 564,
  }
  const entityRect = {
    left: 151,
    top: 500,
    right: 223,
    bottom: 572,
  }

  assert.equal(intersects(getPixelRunnerHitbox(playerRect), getPixelEntityHitbox(entityRect)), true)
})
