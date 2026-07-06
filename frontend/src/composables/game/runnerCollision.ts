export interface CollisionRect {
  left: number
  top: number
  right: number
  bottom: number
}

export function insetRect(rect: CollisionRect, insetXRatio: number, insetYRatio: number) {
  const width = rect.right - rect.left
  const height = rect.bottom - rect.top
  const insetX = width * insetXRatio
  const insetY = height * insetYRatio

  return {
    left: rect.left + insetX,
    top: rect.top + insetY,
    right: rect.right - insetX,
    bottom: rect.bottom - insetY,
  }
}

export function getPixelRunnerHitbox(rect: CollisionRect) {
  return insetRect(rect, 0.28, 0.18)
}

export function getPixelEntityHitbox(rect: CollisionRect) {
  return insetRect(rect, 0.18, 0.14)
}

export function intersects(a: CollisionRect, b: CollisionRect) {
  return a.left < b.right && a.right > b.left && a.top < b.bottom && a.bottom > b.top
}
