import { computed, onBeforeUnmount, shallowRef, toValue } from 'vue'
import type { MaybeRefOrGetter } from 'vue'

import { uploadLocalFile } from '@/services/modules/uploads'
import type { UploadedFileRecord, UploadStatus, UploadUsageType } from '@/types/upload'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { acceptsUploadFile, getUploadFileKind, type UploadFileKind } from '@/utils/uploadFile'

const MAX_UPLOAD_SIZE = 20 * 1024 * 1024

interface UseLocalUploadOptions {
  usageType: UploadUsageType
  accept: MaybeRefOrGetter<string[]>
  formatErrorMessage?: string
}

function formatFileSize(size: number) {
  if (size < 1024 * 1024) {
    return `${(size / 1024).toFixed(1)}KB`
  }

  return `${(size / 1024 / 1024).toFixed(1)}MB`
}

export function useLocalUpload(options: UseLocalUploadOptions) {
  const selectedFile = shallowRef<File | null>(null)
  const uploadedFile = shallowRef<UploadedFileRecord | null>(null)
  const status = shallowRef<UploadStatus>('idle')
  const progress = shallowRef(0)
  const errorMessage = shallowRef('')
  const objectUrl = shallowRef('')
  let uploadToken = 0

  const selectedFileLabel = computed(() => {
    if (!selectedFile.value) {
      return ''
    }

    return `${selectedFile.value.name} (${formatFileSize(selectedFile.value.size)})`
  })

  const canSubmit = computed(() => status.value === 'uploaded' && uploadedFile.value !== null)
  const previewUrl = computed(() => uploadedFile.value?.url || objectUrl.value)
  const fileKind = computed<UploadFileKind>(() => {
    const file = uploadedFile.value
    if (file) {
      return getUploadFileKind(file.mimeType, file.name)
    }

    if (selectedFile.value) {
      return getUploadFileKind(selectedFile.value.type, selectedFile.value.name)
    }

    return 'other'
  })
  const fileSizeLabel = computed(() => {
    const size = uploadedFile.value?.size ?? selectedFile.value?.size
    return typeof size === 'number' ? formatFileSize(size) : ''
  })
  const fileSummaryLabel = computed(() => {
    const file = uploadedFile.value ?? selectedFile.value
    if (!file) {
      return ''
    }

    return `${file.name} · ${formatFileSize(file.size)}`
  })

  function resetObjectUrl() {
    if (objectUrl.value) {
      URL.revokeObjectURL(objectUrl.value)
      objectUrl.value = ''
    }
  }

  function validateFile(file: File) {
    if (!acceptsUploadFile(file, toValue(options.accept))) {
      return options.formatErrorMessage ?? '文件格式不符合要求，请重新选择。'
    }

    if (file.size > MAX_UPLOAD_SIZE) {
      return '文件大小不能超过 20M。'
    }

    return ''
  }

  async function uploadSelectedFile(currentToken: number) {
    if (!selectedFile.value) {
      return null
    }

    const file = selectedFile.value
    status.value = 'uploading'
    progress.value = 12
    await new Promise((resolve) => window.setTimeout(resolve, 120))
    if (currentToken !== uploadToken) {
      return null
    }

    progress.value = 58

    try {
      const response = await uploadLocalFile(options.usageType, file)
      if (currentToken !== uploadToken) {
        return null
      }

      progress.value = 100
      uploadedFile.value = response.data
      status.value = 'uploaded'
      return uploadedFile.value
    } catch (error) {
      if (currentToken !== uploadToken) {
        return null
      }

      status.value = 'error'
      errorMessage.value = getAppErrorMessage(error, '上传失败，请稍后重试。')
      showAppError(errorMessage.value)
      return null
    }
  }

  async function selectFile(event: Event) {
    const input = event.target as HTMLInputElement
    const file = input.files?.[0] ?? null
    const currentToken = uploadToken + 1
    uploadToken = currentToken
    errorMessage.value = ''
    uploadedFile.value = null
    progress.value = 0
    resetObjectUrl()

    if (!file) {
      selectedFile.value = null
      status.value = 'idle'
      return null
    }

    const validationError = validateFile(file)
    if (validationError) {
      selectedFile.value = null
      status.value = 'error'
      errorMessage.value = validationError
      showAppError(validationError)
      input.value = ''
      return null
    }

    selectedFile.value = file
    if (getUploadFileKind(file.type, file.name) !== 'other') {
      objectUrl.value = URL.createObjectURL(file)
    }
    status.value = 'selected'
    input.value = ''
    return uploadSelectedFile(currentToken)
  }

  function markCommitted() {
    if (uploadedFile.value) {
      uploadedFile.value = {
        ...uploadedFile.value,
        isCommitted: true,
      }
    }

    return uploadedFile.value
  }

  function clearFile() {
    uploadToken += 1
    selectedFile.value = null
    uploadedFile.value = null
    status.value = 'idle'
    progress.value = 0
    errorMessage.value = ''
    resetObjectUrl()
  }

  onBeforeUnmount(() => {
    uploadToken += 1
    resetObjectUrl()
  })

  return {
    selectedFile,
    uploadedFile,
    status,
    progress,
    errorMessage,
    previewUrl,
    fileKind,
    fileSizeLabel,
    fileSummaryLabel,
    selectedFileLabel,
    canSubmit,
    selectFile,
    markCommitted,
    clearFile,
  }
}
