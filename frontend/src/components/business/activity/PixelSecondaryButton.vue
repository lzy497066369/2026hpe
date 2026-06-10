<template>
  <button class="pixel-secondary-button" type="button">
    <slot />
  </button>
</template>

<style scoped>
.pixel-secondary-button {
  width: 100%;
  min-height: 44px;
  color: var(--activity-white);
  font-weight: 700;
  background: var(--activity-blue-700);
  border: 3px solid var(--activity-ink);
  border-radius: var(--radius-md);
}
</style>
