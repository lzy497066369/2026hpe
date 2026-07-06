import { strict as assert } from 'node:assert'
import test from 'node:test'

import { inferWorkMediaKind, resolveWorkMedia } from './workMedia.ts'

test('inferWorkMediaKind recognizes video urls', () => {
  assert.equal(inferWorkMediaKind('https://example.com/storage/work.mp4'), 'video')
})

test('inferWorkMediaKind recognizes audio urls', () => {
  assert.equal(inferWorkMediaKind('https://example.com/storage/work.mp3'), 'audio')
})

test('inferWorkMediaKind prefers explicit mime type when url has no extension', () => {
  assert.equal(inferWorkMediaKind('https://example.com/storage/work-content/uuid', 'audio/mpeg'), 'audio')
})

test('resolveWorkMedia prefers original video content over image cover', () => {
  assert.deepEqual(
    resolveWorkMedia({
      coverUrl: 'https://example.com/storage/work-cover.jpg',
      contentUrl: 'https://example.com/storage/work.mp4',
      contentMimeType: 'video/mp4',
    }),
    {
      kind: 'video',
      displayUrl: 'https://example.com/storage/work.mp4',
      posterUrl: 'https://example.com/storage/work-cover.jpg',
    },
  )
})

test('resolveWorkMedia returns audio content for playback', () => {
  assert.deepEqual(
    resolveWorkMedia({
      contentUrl: 'https://example.com/storage/work.mp3',
      contentMimeType: 'audio/mpeg',
    }),
    {
      kind: 'audio',
      displayUrl: 'https://example.com/storage/work.mp3',
    },
  )
})

test('resolveWorkMedia keeps image content for full display', () => {
  assert.deepEqual(
    resolveWorkMedia({
      coverUrl: 'https://example.com/storage/work-cover.jpg',
      contentUrl: 'https://example.com/storage/work.png',
      contentMimeType: 'image/png',
    }),
    {
      kind: 'image',
      displayUrl: 'https://example.com/storage/work.png',
    },
  )
})
