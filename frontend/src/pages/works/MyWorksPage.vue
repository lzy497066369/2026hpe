<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { myWorksActions, workEditActions } from '@/constants/navigationFlow'

const route = useRoute()

const image = computed(() => {
  if (route.query.dialog === 'edit') {
    return 'work-edit.png'
  }

  if (route.query.state === 'single-ai') {
    return 'my-works-single-ai.png'
  }

  if (route.query.state === 'single-traditional') {
    return 'my-works-single-traditional.png'
  }

  return 'my-works-multiple.png'
})

const actions = computed(() => (route.query.dialog === 'edit' ? workEditActions : myWorksActions))
</script>

<template>
  <DesignScreenPage title="我的作品页" :image="image" :actions="actions" />
</template>
