import { strict as assert } from 'node:assert'
import test from 'node:test'

import { getLoginRedirectPath, resolveAuthRedirect } from './authRedirect.ts'

test('resolveAuthRedirect rejects transient game play pages', () => {
  assert.equal(resolveAuthRedirect('/game/play', '/home'), '/home')
})

test('resolveAuthRedirect keeps stable app pages', () => {
  assert.equal(resolveAuthRedirect('/game/rank', '/home'), '/game/rank')
  assert.equal(resolveAuthRedirect('/works/mine?page=1', '/home'), '/works/mine?page=1')
})

test('resolveAuthRedirect rejects login, rules, and protocol-relative paths', () => {
  assert.equal(resolveAuthRedirect('/login', '/home'), '/home')
  assert.equal(resolveAuthRedirect('/rules', '/home'), '/home')
  assert.equal(resolveAuthRedirect('//example.com', '/home'), '/home')
})

test('getLoginRedirectPath sends interrupted game rounds to game home', () => {
  assert.equal(getLoginRedirectPath('/game/play'), '/game')
})
