<script setup lang="ts">
import dialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import confirmButtonUrl from '@/assets/image/edit-work/pop-up-submit.png'

interface Props {
  open?: boolean
}

defineProps<Props>()

const emit = defineEmits<{
  confirm: []
}>()
</script>

<template>
  <div v-if="open" class="work-edit-dialog" role="dialog" aria-modal="true" aria-label="编辑作品提示">
    <section class="work-edit-dialog__panel" :style="{ backgroundImage: `url(${dialogBgUrl})` }">
      <div class="work-edit-dialog__content">
        <p class="work-edit-dialog__message">
          <span>作品信息只可对作品标题</span>
          <span>描述等进行修改</span>
          <span>无法更改作品图片</span>
        </p>
      </div>
      <button class="work-edit-dialog__confirm" type="button" aria-label="确定" @click="emit('confirm')">
        <img :src="confirmButtonUrl" alt="" aria-hidden="true" />
      </button>
    </section>
  </div>
</template>

<style scoped>
.work-edit-dialog {
  position: fixed;
  inset: 0;
  z-index: 30;
  display: grid;
  place-items: center;
  padding: clamp(22px, 7vw, 66px);
  background: rgba(0, 16, 55, 0.62);
}

.work-edit-dialog__panel {
  position: relative;
  width: 60vw;
  max-width: calc((58dvh - 24px) * 649 / 653);
  aspect-ratio: 649 / 653;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-edit-dialog__content {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  padding: 16% 13% 33%;
}

.work-edit-dialog__message {
  display: grid;
  gap: 0.2em;
  margin: 0;
  color: #102884;
  font-size: clamp(18px, 2.8vw, 34px);
  font-weight: 900;
  line-height: 1.4;
  text-align: center;
  text-wrap: balance;
}

.work-edit-dialog__message span {
  display: block;
}

.work-edit-dialog__confirm {
  position: absolute;
  right: 29.8%;
  bottom: 8.4%;
  left: 29.8%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.work-edit-dialog__confirm img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

@media (max-width: 640px) {
  .work-edit-dialog__panel {
    width: min(60vw, 440px);
  }

  .work-edit-dialog__content {
    padding: 17% 12% 34%;
  }

  .work-edit-dialog__message {
    font-size: clamp(16px, 4.1vw, 28px);
    line-height: 1.36;
  }
}
</style>
