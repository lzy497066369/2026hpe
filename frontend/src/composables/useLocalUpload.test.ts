import { strict as assert } from 'node:assert'
import test from 'node:test'

import { acceptsUploadFile, getUploadFileKind } from '../utils/uploadFile.ts'

function file(name: string, type: string): File {
  return { name, type } as File
}

test('acceptsUploadFile accepts mp4 by extension when iOS omits mime type', () => {
  assert.equal(acceptsUploadFile(file('demo.MP4', ''), ['video/*', '.mp4']), true)
})

test('acceptsUploadFile accepts mp4 by extension when iOS reports non-standard mime type', () => {
  assert.equal(acceptsUploadFile(file('demo.mp4', 'application/octet-stream'), ['video/*', '.mp4']), true)
})

test('getUploadFileKind infers video from mp4 extension when mime type is missing', () => {
  assert.equal(getUploadFileKind('', 'demo.mp4'), 'video')
})
