<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { profileActions } from '@/constants/navigationFlow'
</script>

<template>
  <DesignScreenPage title="奖品领取方式（现场领取）" image="profile-pickup.png" :actions="profileActions" />
</template>
