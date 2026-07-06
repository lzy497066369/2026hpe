const preloadedUrls = new Set<string>()
const loadingUrls = new Map<string, Promise<void>>()

export function wait(ms: number) {
  return new Promise<void>((resolve) => {
    window.setTimeout(resolve, ms)
  })
}

export async function preloadImages(urls: readonly string[]) {
  await Promise.allSettled(urls.map((url) => preloadImage(url)))
}

export async function preloadAssets(urls: readonly string[]) {
  await Promise.allSettled(urls.map((url) => preloadAsset(url)))
}

export async function withTimeout(task: Promise<unknown>, timeoutMs: number) {
  await Promise.race([task, wait(timeoutMs)])
}

export function scheduleIdlePreload(urls: readonly string[], delayMs = 1000) {
  if (typeof window === 'undefined') {
    return () => undefined
  }

  let idleId: number | undefined
  const timeoutId = window.setTimeout(() => {
    const idleWindow = window as Window & {
      requestIdleCallback?: (callback: () => void, options?: { timeout?: number }) => number
      cancelIdleCallback?: (handle: number) => void
    }

    if (idleWindow.requestIdleCallback) {
      idleId = idleWindow.requestIdleCallback(() => {
        void preloadAssets(urls)
      }, { timeout: 3000 })
      return
    }

    void preloadAssets(urls)
  }, delayMs)

  return () => {
    window.clearTimeout(timeoutId)
    if (idleId !== undefined) {
      const idleWindow = window as Window & { cancelIdleCallback?: (handle: number) => void }
      idleWindow.cancelIdleCallback?.(idleId)
    }
  }
}

function preloadImage(url: string) {
  if (preloadedUrls.has(url)) {
    return Promise.resolve()
  }

  const loading = loadingUrls.get(url)
  if (loading) {
    return loading
  }

  const task = new Promise<void>((resolve, reject) => {
    const image = new Image()

    image.onload = () => {
      preloadedUrls.add(url)
      resolve()
    }
    image.onerror = () => {
      reject(new Error(`Failed to preload image: ${url}`))
    }
    image.decoding = 'async'
    image.src = url

    if (image.complete) {
      preloadedUrls.add(url)
      resolve()
    }
  }).finally(() => {
    loadingUrls.delete(url)
  })

  loadingUrls.set(url, task)
  return task
}

async function preloadAsset(url: string) {
  if (preloadedUrls.has(url)) {
    return
  }

  const loading = loadingUrls.get(url)
  if (loading) {
    await loading
    return
  }

  const task = fetch(url, { cache: 'force-cache' })
    .then((response) => {
      if (!response.ok) {
        throw new Error(`Failed to preload asset: ${url}`)
      }
      preloadedUrls.add(url)
    })
    .finally(() => {
      loadingUrls.delete(url)
    })

  loadingUrls.set(url, task)
  await task
}
