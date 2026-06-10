<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { gameActions } from '@/constants/navigationFlow'
</script>

<template>
  <DesignScreenPage title="排行榜" image="home.png" :actions="gameActions" />
</template>
