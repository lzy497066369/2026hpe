import { computed, onBeforeUnmount, onMounted, shallowRef, type CSSProperties } from 'vue'

interface StableViewportSize {
  width: number
  height: number
}

const KEYBOARD_RESIZE_RATIO = 0.78
const BLUR_RESTORE_DELAY_MS = 150
const SCROLL_RESTORE_DELAY_MS = 80
const COMPACT_HEIGHT_THRESHOLD = 760
const WIDE_ASPECT_RATIO = 3 / 4
const STABLE_VIEWPORT_WIDTH_VAR = '--stable-viewport-width'
const STABLE_VIEWPORT_HEIGHT_VAR = '--stable-viewport-height'

export function useStableViewport() {
  const viewportSize = shallowRef<StableViewportSize>({
    width: 0,
    height: 0,
  })

  let isInputFocused = false
  let resizeTimer = 0
  let scrollTimer = 0
  let restoreDocumentElementStyle: Partial<CSSStyleDeclaration> | null = null
  let restoreBodyStyle: Partial<CSSStyleDeclaration> | null = null
  let restoreRootViewportVars: Record<string, string> | null = null

  const viewportStyle = computed<CSSProperties>(() => ({
    [STABLE_VIEWPORT_WIDTH_VAR]: `${viewportSize.value.width || window.innerWidth}px`,
    [STABLE_VIEWPORT_HEIGHT_VAR]: `${viewportSize.value.height || window.innerHeight}px`,
  }))
  const isCompactHeight = computed(() => {
    const height = viewportSize.value.height || window.innerHeight

    return height <= COMPACT_HEIGHT_THRESHOLD
  })
  const isWideAspect = computed(() => {
    const width = viewportSize.value.width || window.innerWidth
    const height = viewportSize.value.height || window.innerHeight

    return width / height >= WIDE_ASPECT_RATIO
  })

  onMounted(() => {
    updateViewportSize(true)
    syncRootViewportVars()
    lockDocumentHeight()
    window.addEventListener('resize', handleResize)
    window.addEventListener('orientationchange', handleOrientationChange)
    window.addEventListener('focusin', handleFocusIn)
    window.addEventListener('focusout', handleFocusOut)
    window.visualViewport?.addEventListener('resize', handleResize)
  })

  onBeforeUnmount(() => {
    window.clearTimeout(resizeTimer)
    window.clearTimeout(scrollTimer)
    unlockDocumentHeight()
    restoreRootViewportVariables()
    window.removeEventListener('resize', handleResize)
    window.removeEventListener('orientationchange', handleOrientationChange)
    window.removeEventListener('focusin', handleFocusIn)
    window.removeEventListener('focusout', handleFocusOut)
    window.visualViewport?.removeEventListener('resize', handleResize)
  })

  function handleResize() {
    if (isKeyboardResize() || isInputFocused) {
      lockDocumentHeight()
      restoreScrollPosition()
      return
    }

    updateViewportSize(false)
    lockDocumentHeight()
  }

  function handleOrientationChange() {
    window.clearTimeout(resizeTimer)
    resizeTimer = window.setTimeout(() => {
      updateViewportSize(true)
      lockDocumentHeight()
    }, 360)
  }

  function handleFocusIn(event: FocusEvent) {
    if (!isEditableTarget(event.target)) {
      return
    }

    isInputFocused = true
    lockDocumentHeight()
    restoreScrollPosition()
  }

  function handleFocusOut(event: FocusEvent) {
    if (!isEditableTarget(event.target)) {
      return
    }

    isInputFocused = false
    window.clearTimeout(resizeTimer)
    resizeTimer = window.setTimeout(() => {
      lockDocumentHeight()
      restoreScrollPosition()
    }, BLUR_RESTORE_DELAY_MS)
  }

  function updateViewportSize(force: boolean) {
    const nextSize = readLayoutViewportSize()
    const currentSize = viewportSize.value

    if (!force && currentSize.width === nextSize.width && currentSize.height === nextSize.height) {
      return
    }

    viewportSize.value = nextSize
    syncRootViewportVars()
  }

  function readLayoutViewportSize(): StableViewportSize {
    const layoutWidth = document.documentElement.clientWidth || window.innerWidth || 1
    const layoutHeight = Math.max(document.documentElement.clientHeight, window.innerHeight, 1)

    return {
      width: layoutWidth,
      height: layoutHeight,
    }
  }

  function isKeyboardResize() {
    const currentSize = readLayoutViewportSize()
    const stableSize = viewportSize.value

    if (!stableSize.height || !stableSize.width) {
      return false
    }

    const sameWidth = Math.abs(currentSize.width - stableSize.width) < 2
    const heightShrunk = currentSize.height < stableSize.height * KEYBOARD_RESIZE_RATIO
    const visualViewport = window.visualViewport
    const visualViewportShrunk =
      visualViewport !== undefined && visualViewport !== null && visualViewport.height < stableSize.height * KEYBOARD_RESIZE_RATIO

    return sameWidth && (heightShrunk || visualViewportShrunk)
  }

  function lockDocumentHeight() {
    const stableHeight = viewportSize.value.height || readLayoutViewportSize().height
    const lockedHeight = `${stableHeight}px`

    if (!restoreDocumentElementStyle) {
      restoreDocumentElementStyle = {
        height: document.documentElement.style.height,
        minHeight: document.documentElement.style.minHeight,
        maxHeight: document.documentElement.style.maxHeight,
        overflow: document.documentElement.style.overflow,
        overscrollBehavior: document.documentElement.style.overscrollBehavior,
        width: document.documentElement.style.width,
      }
    }

    if (!restoreBodyStyle) {
      restoreBodyStyle = {
        height: document.body.style.height,
        minHeight: document.body.style.minHeight,
        maxHeight: document.body.style.maxHeight,
        overflow: document.body.style.overflow,
        overscrollBehavior: document.body.style.overscrollBehavior,
        position: document.body.style.position,
        top: document.body.style.top,
        right: document.body.style.right,
        bottom: document.body.style.bottom,
        left: document.body.style.left,
        width: document.body.style.width,
      }
    }

    document.documentElement.style.height = lockedHeight
    document.documentElement.style.minHeight = lockedHeight
    document.documentElement.style.maxHeight = lockedHeight
    document.documentElement.style.overflow = 'hidden'
    document.documentElement.style.overscrollBehavior = 'none'
    document.documentElement.style.width = '100%'
    document.body.style.height = lockedHeight
    document.body.style.minHeight = lockedHeight
    document.body.style.maxHeight = lockedHeight
    document.body.style.overflow = 'hidden'
    document.body.style.overscrollBehavior = 'none'
    document.body.style.position = 'fixed'
    document.body.style.top = '0'
    document.body.style.right = '0'
    document.body.style.bottom = '0'
    document.body.style.left = '0'
    document.body.style.width = '100%'
  }

  function unlockDocumentHeight() {
    if (restoreDocumentElementStyle) {
      document.documentElement.style.height = restoreDocumentElementStyle.height ?? ''
      document.documentElement.style.minHeight = restoreDocumentElementStyle.minHeight ?? ''
      document.documentElement.style.maxHeight = restoreDocumentElementStyle.maxHeight ?? ''
      document.documentElement.style.overflow = restoreDocumentElementStyle.overflow ?? ''
      document.documentElement.style.overscrollBehavior = restoreDocumentElementStyle.overscrollBehavior ?? ''
      document.documentElement.style.width = restoreDocumentElementStyle.width ?? ''
      restoreDocumentElementStyle = null
    }

    if (restoreBodyStyle) {
      document.body.style.height = restoreBodyStyle.height ?? ''
      document.body.style.minHeight = restoreBodyStyle.minHeight ?? ''
      document.body.style.maxHeight = restoreBodyStyle.maxHeight ?? ''
      document.body.style.overflow = restoreBodyStyle.overflow ?? ''
      document.body.style.overscrollBehavior = restoreBodyStyle.overscrollBehavior ?? ''
      document.body.style.position = restoreBodyStyle.position ?? ''
      document.body.style.top = restoreBodyStyle.top ?? ''
      document.body.style.right = restoreBodyStyle.right ?? ''
      document.body.style.bottom = restoreBodyStyle.bottom ?? ''
      document.body.style.left = restoreBodyStyle.left ?? ''
      document.body.style.width = restoreBodyStyle.width ?? ''
      restoreBodyStyle = null
    }
  }

  function restoreScrollPosition() {
    window.clearTimeout(scrollTimer)
    window.scrollTo(0, 0)
    scrollTimer = window.setTimeout(() => {
      window.scrollTo(0, 0)
    }, SCROLL_RESTORE_DELAY_MS)
  }

  function syncRootViewportVars() {
    const rootStyle = document.documentElement.style
    const width = viewportSize.value.width || window.innerWidth
    const height = viewportSize.value.height || window.innerHeight

    if (!restoreRootViewportVars) {
      restoreRootViewportVars = {
        [STABLE_VIEWPORT_WIDTH_VAR]: rootStyle.getPropertyValue(STABLE_VIEWPORT_WIDTH_VAR),
        [STABLE_VIEWPORT_HEIGHT_VAR]: rootStyle.getPropertyValue(STABLE_VIEWPORT_HEIGHT_VAR),
      }
    }

    rootStyle.setProperty(STABLE_VIEWPORT_WIDTH_VAR, `${width}px`)
    rootStyle.setProperty(STABLE_VIEWPORT_HEIGHT_VAR, `${height}px`)
  }

  function restoreRootViewportVariables() {
    if (!restoreRootViewportVars) {
      return
    }

    const rootStyle = document.documentElement.style
    const width = restoreRootViewportVars[STABLE_VIEWPORT_WIDTH_VAR]
    const height = restoreRootViewportVars[STABLE_VIEWPORT_HEIGHT_VAR]

    if (width) {
      rootStyle.setProperty(STABLE_VIEWPORT_WIDTH_VAR, width)
    } else {
      rootStyle.removeProperty(STABLE_VIEWPORT_WIDTH_VAR)
    }

    if (height) {
      rootStyle.setProperty(STABLE_VIEWPORT_HEIGHT_VAR, height)
    } else {
      rootStyle.removeProperty(STABLE_VIEWPORT_HEIGHT_VAR)
    }

    restoreRootViewportVars = null
  }

  function isEditableTarget(target: EventTarget | null) {
    if (!(target instanceof HTMLElement)) {
      return false
    }

    return target.matches('input, textarea, select, [contenteditable="true"]')
  }

  return {
    isCompactHeight,
    isWideAspect,
    viewportStyle,
  }
}
