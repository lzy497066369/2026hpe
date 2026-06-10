<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { profileActions } from '@/constants/navigationFlow'
</script>

<template>
  <DesignScreenPage title="奖品领取方式（邮寄）" image="profile-shipping.png" :actions="profileActions" />
</template>
