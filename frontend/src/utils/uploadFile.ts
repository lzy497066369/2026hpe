export type UploadFileKind = 'image' | 'video' | 'audio' | 'pdf' | 'other'

const MIME_EXTENSION_FALLBACKS: Record<string, string[]> = {
  'image/': ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.heic', '.heif'],
  'video/': ['.mp4', '.mov', '.m4v'],
  'audio/': ['.mp3', '.m4a', '.aac', '.wav'],
}

function normalizedFileName(fileName = '') {
  return fileName.toLowerCase()
}

function matchesExtension(fileName: string, extensions: string[]) {
  return extensions.some((extension) => fileName.endsWith(extension))
}

export function acceptsUploadFile(file: Pick<File, 'name' | 'type'>, accept: string[]) {
  const fileName = normalizedFileName(file.name)

  return accept.some((item) => {
    const normalizedAccept = item.toLowerCase()

    if (normalizedAccept.startsWith('.')) {
      return fileName.endsWith(normalizedAccept)
    }

    if (normalizedAccept.endsWith('/*')) {
      const mimePrefix = normalizedAccept.slice(0, -1)
      const extensions = MIME_EXTENSION_FALLBACKS[mimePrefix] ?? []

      return file.type.toLowerCase().startsWith(mimePrefix) || matchesExtension(fileName, extensions)
    }

    return file.type.toLowerCase() === normalizedAccept
  })
}

export function getUploadFileKind(mimeType: string, fileName = ''): UploadFileKind {
  const normalizedMimeType = mimeType.toLowerCase()
  const normalizedName = normalizedFileName(fileName)

  if (normalizedMimeType.startsWith('image/') || matchesExtension(normalizedName, MIME_EXTENSION_FALLBACKS['image/'])) {
    return 'image'
  }

  if (normalizedMimeType.startsWith('video/') || matchesExtension(normalizedName, MIME_EXTENSION_FALLBACKS['video/'])) {
    return 'video'
  }

  if (normalizedMimeType.startsWith('audio/') || matchesExtension(normalizedName, MIME_EXTENSION_FALLBACKS['audio/'])) {
    return 'audio'
  }

  if (normalizedMimeType === 'application/pdf' || normalizedName.endsWith('.pdf')) {
    return 'pdf'
  }

  return 'other'
}
