import { onBeforeUnmount, onMounted, type Ref } from 'vue'

const TEXT_INPUT_TYPES = new Set([
  '',
  'date',
  'datetime-local',
  'email',
  'month',
  'number',
  'password',
  'search',
  'tel',
  'text',
  'time',
  'url',
  'week',
])

export function useStableInputFocus(rootRef: Readonly<Ref<HTMLElement | null>>) {
  onMounted(() => {
    const root = rootRef.value
    if (!root) {
      return
    }

    root.addEventListener('touchstart', handlePointerStart, { capture: true, passive: false })
    root.addEventListener('mousedown', handlePointerStart, { capture: true })
    root.addEventListener('focusout', handleFocusOut, { capture: true })
  })

  onBeforeUnmount(() => {
    const root = rootRef.value
    if (!root) {
      return
    }

    root.removeEventListener('touchstart', handlePointerStart, { capture: true })
    root.removeEventListener('mousedown', handlePointerStart, { capture: true })
    root.removeEventListener('focusout', handleFocusOut, { capture: true })
  })

  return {
    resetInputZoom,
  }
}

function handlePointerStart(event: TouchEvent | MouseEvent) {
  if (event.defaultPrevented) {
    return
  }

  const control = getTextControl(event.target)

  if (!control || document.activeElement === control) {
    return
  }

  event.preventDefault()
  control.focus({ preventScroll: true })
}

function handleFocusOut(event: FocusEvent) {
  if (!getTextControl(event.target)) {
    return
  }

  window.requestAnimationFrame(() => {
    if (getTextControl(document.activeElement)) {
      return
    }

    restoreViewportZoom()
  })
}

export function resetInputZoom() {
  const activeElement = document.activeElement
  if (activeElement instanceof HTMLElement) {
    activeElement.blur()
  }

  window.requestAnimationFrame(() => {
    window.scrollTo(0, 0)
    restoreViewportZoom()
  })
}

function restoreViewportZoom() {
  window.scrollTo(0, 0)

  const viewport = document.querySelector<HTMLMetaElement>('meta[name="viewport"]')
  if (!viewport) {
    return
  }

  const content = viewport.content
  viewport.content = `${content}, maximum-scale=1`
  window.requestAnimationFrame(() => {
    viewport.content = content
  })
}

function getTextControl(target: EventTarget | null) {
  if (!(target instanceof Element)) {
    return null
  }

  const control = target.closest('input, textarea')

  if (control instanceof HTMLTextAreaElement) {
    return control.disabled || control.readOnly ? null : control
  }

  if (!(control instanceof HTMLInputElement)) {
    return null
  }

  if (control.disabled || control.readOnly || !TEXT_INPUT_TYPES.has(control.type)) {
    return null
  }

  return control
}
