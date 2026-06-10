<script setup lang="ts">
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { worksHomeActions } from '@/constants/navigationFlow'
</script>

<template>
  <DesignScreenPage title="作品列表页" image="works-home.png" :actions="worksHomeActions" />
</template>
