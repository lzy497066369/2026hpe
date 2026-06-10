<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { gameResultActions } from '@/constants/navigationFlow'
</script>

<template>
  <DesignScreenPage title="游戏结束" image="home.png" :actions="gameResultActions" />
</template>
