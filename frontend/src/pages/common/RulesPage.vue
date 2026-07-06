<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

import EntryRulesScene from '@/components/business/registration/EntryRulesScene.vue'

const route = useRoute()
const confirmTo = computed(() => {
  const redirect = Array.isArray(route.query.redirect) ? route.query.redirect[0] : route.query.redirect
  if (isSafeRedirectPath(redirect)) {
    return redirect
  }

  return '/home'
})
const contentMode = computed(() => {
  const source = Array.isArray(route.query.source) ? route.query.source[0] : route.query.source
  return source === 'lottery' ? 'lottery' : 'full'
})

function isSafeRedirectPath(path: unknown): path is string {
  return typeof path === 'string' && path.startsWith('/') && !path.startsWith('//') && path !== '/login' && path !== '/rules'
}
</script>

<template>
  <EntryRulesScene :confirm-to="confirmTo" confirm-mode="smart-back" :content-mode="contentMode" />
</template>
