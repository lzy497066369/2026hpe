<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'

import WorkSubmitScene from '@/components/business/works/WorkSubmitScene.vue'
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { workSubmitSuccessActions } from '@/constants/navigationFlow'

const route = useRoute()
const isSuccess = computed(() => route.query.result === 'success')
</script>

<template>
  <DesignScreenPage
    v-if="isSuccess"
    title="提交作品成功"
    image="work-submit-success.png"
    :actions="workSubmitSuccessActions"
  />
  <WorkSubmitScene v-else type="ai" success-to="/works/submit/ai?result=success" />
</template>
