/// <reference types="vite/client" />
/// <reference types="three" />

import type { VNode } from 'vue'

declare global {
  namespace JSX {
    interface Element extends VNode {}
  }
}

export {}
