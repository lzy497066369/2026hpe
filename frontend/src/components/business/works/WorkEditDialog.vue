<script setup lang="ts">
import dialogUrl from '@/assets/image/edit-work/pop-up.png'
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
    <section class="work-edit-dialog__panel">
      <img class="work-edit-dialog__image" :src="dialogUrl" alt="作品信息只可修改作品标题、描述等，无法更改作品图片" />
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
  width: min(86vw, 644px);
}

.work-edit-dialog__image {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-edit-dialog__confirm {
  position: absolute;
  right: 30.7%;
  bottom: 8.7%;
  left: 30.7%;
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
</style>
