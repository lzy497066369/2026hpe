export type WorkMediaKind = 'image' | 'video' | 'audio' | 'unknown'

interface WorkMediaSource {
  coverUrl?: string
  coverMimeType?: string
  contentUrl?: string
  contentMimeType?: string
}

interface ResolvedWorkMedia {
  kind: WorkMediaKind
  displayUrl: string
  posterUrl?: string
}

const IMAGE_EXTENSION_PATTERN = /\.(avif|bmp|gif|jpe?g|png|svg|webp)$/i
const VIDEO_EXTENSION_PATTERN = /\.(m3u8|mov|mp4|m4v|webm|ogv)$/i
const AUDIO_EXTENSION_PATTERN = /\.(aac|flac|m4a|mp3|oga|ogg|opus|wav|weba)$/i

function normalizePath(url: string) {
  try {
    return new URL(url, 'https://placeholder.local').pathname
  } catch {
    return url.split('?')[0]?.split('#')[0] ?? ''
  }
}

function inferMimeMediaKind(mimeType?: string | null): WorkMediaKind {
  if (!mimeType) {
    return 'unknown'
  }

  if (mimeType.startsWith('image/')) {
    return 'image'
  }

  if (mimeType.startsWith('video/')) {
    return 'video'
  }

  if (mimeType.startsWith('audio/')) {
    return 'audio'
  }

  return 'unknown'
}

export function inferWorkMediaKind(url?: string | null, mimeType?: string | null): WorkMediaKind {
  const mimeKind = inferMimeMediaKind(mimeType)
  if (mimeKind !== 'unknown') {
    return mimeKind
  }

  if (!url) {
    return 'unknown'
  }

  const path = normalizePath(url)

  if (VIDEO_EXTENSION_PATTERN.test(path)) {
    return 'video'
  }

  if (AUDIO_EXTENSION_PATTERN.test(path)) {
    return 'audio'
  }

  if (IMAGE_EXTENSION_PATTERN.test(path)) {
    return 'image'
  }

  return 'unknown'
}

export function resolveWorkMedia(source: WorkMediaSource): ResolvedWorkMedia | null {
  const contentKind = inferWorkMediaKind(source.contentUrl, source.contentMimeType)
  const coverKind = inferWorkMediaKind(source.coverUrl, source.coverMimeType)

  if (contentKind === 'video' && source.contentUrl) {
    return {
      kind: 'video',
      displayUrl: source.contentUrl,
      posterUrl: coverKind === 'image' ? source.coverUrl : undefined,
    }
  }

  if (contentKind === 'audio' && source.contentUrl) {
    return {
      kind: 'audio',
      displayUrl: source.contentUrl,
    }
  }

  if (contentKind === 'image' && source.contentUrl) {
    return {
      kind: 'image',
      displayUrl: source.contentUrl,
    }
  }

  if (coverKind === 'image' && source.coverUrl) {
    return {
      kind: 'image',
      displayUrl: source.coverUrl,
    }
  }

  if (source.contentUrl) {
    return {
      kind: 'unknown',
      displayUrl: source.contentUrl,
    }
  }

  if (source.coverUrl) {
    return {
      kind: 'unknown',
      displayUrl: source.coverUrl,
    }
  }

  return null
}
