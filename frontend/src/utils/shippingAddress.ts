export interface ParsedShippingAddress {
  region: string[]
  detail: string
}

export function buildShippingAddress(region: string[], detail: string) {
  return [...region, detail]
    .map((item) => item.trim())
    .filter(Boolean)
    .join(' ')
}

export function parseShippingAddress(address?: string): ParsedShippingAddress {
  const parts = (address ?? '').trim().split(/\s+/).filter(Boolean)

  if (parts.length < 4) {
    return {
      region: [],
      detail: parts.join(' '),
    }
  }

  return {
    region: parts.slice(0, 3),
    detail: parts.slice(3).join(' '),
  }
}
