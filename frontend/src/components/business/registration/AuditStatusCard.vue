<script setup lang="ts">
import { computed } from 'vue'

import { registrationAuditStatusText } from '@/constants/statusMap'
import type { RegistrationAuditStatus } from '@/types/registration'

interface Props {
  status: RegistrationAuditStatus
}

const props = defineProps<Props>()

const statusLabel = computed(() => registrationAuditStatusText[props.status])
</script>

<template>
  <article class="audit-status-card">
    <p class="audit-status-card__label">资料状态</p>
    <h2 class="audit-status-card__value">{{ statusLabel }}</h2>
  </article>
</template>

<style scoped>
.audit-status-card {
  width: 100%;
}

.audit-status-card__label {
  margin: 0 0 var(--space-2);
  font-size: 13px;
}

.audit-status-card__value {
  margin: 0;
  font-size: 24px;
}
</style>
