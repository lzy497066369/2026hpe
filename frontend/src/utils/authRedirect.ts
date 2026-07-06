const UNSAFE_AUTH_REDIRECT_PATHS = new Set(['/login', '/rules', '/game/play'])

export function resolveAuthRedirect(path: unknown, fallback = '/home') {
  if (!isSafeRedirectPath(path)) {
    return fallback
  }

  return path
}

export function getLoginRedirectPath(path: string) {
  const [pathname] = path.split(/[?#]/)
  if (pathname === '/game/play') {
    return '/game'
  }

  return path
}

function isSafeRedirectPath(path: unknown): path is string {
  if (typeof path !== 'string' || !path.startsWith('/') || path.startsWith('//')) {
    return false
  }

  const [pathname] = path.split(/[?#]/)
  return !UNSAFE_AUTH_REDIRECT_PATHS.has(pathname)
}
