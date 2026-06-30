<template>
  <section class="interactive-overlay">
    <slot />
  </section>
</template>

<style scoped>
.interactive-overlay {
  position: fixed;
  display: none;
  right: 12px;
  bottom: calc(70px + env(safe-area-inset-bottom));
  left: 12px;
  z-index: 20;
  width: min(calc(100vw - 24px), 620px);
  max-height: 44vh;
  margin: 0 auto;
  padding: 12px;
  overflow: auto;
  color: #10213f;
  background: rgba(255, 247, 217, 0.94);
  border: 2px solid #10213f;
  border-radius: 10px;
  box-shadow: 0 8px 0 #10213f, 0 18px 28px rgba(0, 35, 96, 0.28);
}

:deep(.overlay-title) {
  margin: 0 0 8px;
  font-size: 16px;
  line-height: 1.3;
}

:deep(.overlay-grid) {
  display: grid;
  gap: 8px;
}

:deep(.overlay-input),
:deep(.overlay-select),
:deep(.overlay-textarea) {
  width: 100%;
  min-height: 40px;
  padding: 8px 10px;
  color: #10213f;
  background: #ffffff;
  border: 2px solid #10213f;
  border-radius: 8px;
}

:deep(.overlay-textarea) {
  min-height: 72px;
  resize: vertical;
}

:deep(.overlay-button) {
  min-height: 40px;
  padding: 0 12px;
  color: #10213f;
  font-weight: 800;
  background: #ffd94a;
  border: 2px solid #10213f;
  border-radius: 8px;
}

:deep(.overlay-button:disabled) {
  cursor: not-allowed;
  filter: grayscale(0.75);
  opacity: 0.58;
}

:deep(.overlay-note) {
  margin: 6px 0 0;
  font-size: 12px;
  line-height: 1.5;
}
</style>
