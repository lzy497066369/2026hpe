import { showFailToast, showSuccessToast, showToast } from 'vant'

const DEFAULT_DURATION = 2200

export function showAppToast(message: string) {
  showToast({
    message,
    duration: DEFAULT_DURATION,
    wordBreak: 'break-word',
  })
}

export function showAppSuccess(message: string) {
  showSuccessToast({
    message,
    duration: DEFAULT_DURATION,
    wordBreak: 'break-word',
  })
}

export function showAppError(message: string) {
  showFailToast({
    message,
    duration: DEFAULT_DURATION,
    wordBreak: 'break-word',
  })
}

export function getAppErrorMessage(error: unknown, fallback: string) {
  return error instanceof Error ? error.message : fallback
}
