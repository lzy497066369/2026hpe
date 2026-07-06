export const WORK_FIELD_LIMITS = {
  title: 8,
  description: 200,
  toolName: 8,
  promptText: 200,
} as const

export function limitWorkText(value: string, maxLength: number) {
  return Array.from(value).slice(0, maxLength).join('')
}

export function limitOptionalWorkText(value: string | undefined, maxLength: number) {
  return value === undefined ? undefined : limitWorkText(value, maxLength)
}
