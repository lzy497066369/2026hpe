export interface ApiResponse<T> {
  code: number
  message: string
  data: T
  request_id: string
}

export async function request<T>(_url: string, _init?: RequestInit): Promise<ApiResponse<T>> {
  throw new Error('HTTP client is not wired yet. Implement request interceptors before API integration.')
}
