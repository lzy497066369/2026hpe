<script setup lang="ts">
import { computed, shallowRef, useTemplateRef } from 'vue'
import { useRouter } from 'vue-router'

import { useLocalUpload } from '@/composables/useLocalUpload'
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { useActivityStore } from '@/stores/activity'
import { REGISTRATION_SUBMITTED_FLASH_KEY } from '@/types/registration'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'

const router = useRouter()
const activityStore = useActivityStore()
const materialOneInput = useTemplateRef<HTMLInputElement>('materialOneInput')
const materialTwoInput = useTemplateRef<HTMLInputElement>('materialTwoInput')
const isSubmitting = shallowRef(false)
const materialOneUpload = useLocalUpload({
  usageType: 'registration_material',
  accept: ['image/*'],
  formatErrorMessage: '材料仅支持图片文件。',
})
const materialTwoUpload = useLocalUpload({
  usageType: 'registration_material',
  accept: ['image/*'],
  formatErrorMessage: '材料仅支持图片文件。',
})
const materialStatusText = computed(() => {
  if (isSubmitting.value) {
    return '材料提交中，请稍候...'
  }

  const uploads = [materialOneUpload, materialTwoUpload]
  const uploading = uploads.find((item) => item.status.value === 'uploading')
  if (uploading) {
    return `上传中 ${uploading.progress.value}%`
  }

  const error = uploads.find((item) => item.status.value === 'error')
  if (error) {
    return error.errorMessage.value
  }

  if (uploads.some((item) => item.status.value === 'uploaded')) {
    return '材料已上传，点击提交后进入审核'
  }

  return ''
})
const canSubmitRegistration = computed(
  () =>
    !isSubmitting.value &&
    [materialOneUpload, materialTwoUpload].some((item) => item.canSubmit.value),
)
const visibleStatusText = computed(() => materialStatusText.value)

function openMaterialPicker(target: 'one' | 'two') {
  const input = target === 'one' ? materialOneInput.value : materialTwoInput.value
  input?.click()
}

function getUploadLabel(target: 'one' | 'two') {
  const upload = target === 'one' ? materialOneUpload : materialTwoUpload
  return upload.fileSummaryLabel.value
}

function getUploadPreviewUrl(target: 'one' | 'two') {
  const upload = target === 'one' ? materialOneUpload : materialTwoUpload
  return upload.previewUrl.value
}

async function submitRegistration() {
  if (!canSubmitRegistration.value) {
    return
  }

  isSubmitting.value = true

  const committedFiles = [materialOneUpload, materialTwoUpload]
    .filter((item) => item.canSubmit.value)
    .map((item) => item.markCommitted())
    .filter((item) => item !== null)

  try {
    await activityStore.submitRegistration({
      childrenCount: activityStore.registrationForm.childrenCount || '2',
      materialFileName: committedFiles.map((item) => item.name).join('、'),
      materialFile: committedFiles[0] ?? null,
      materialFiles: committedFiles,
    })
    if (typeof window !== 'undefined') {
      window.sessionStorage.setItem(REGISTRATION_SUBMITTED_FLASH_KEY, '1')
    }
    void router.push('/registration/status?status=submitted')
  } catch (error) {
    showAppError(getAppErrorMessage(error, '材料提交失败，请稍后重试'))
  } finally {
    isSubmitting.value = false
  }
}

function goStatus() {
  void router.push('/registration/status')
}

function goBack() {
  navigateBack(router)
}
</script>

<template>
  <DesignScreenPage title="资料上传页" image="registration-upload.png" />
  <form class="material-upload-layer" aria-label="资料上传表单" @submit.prevent="submitRegistration">
    <button class="material-upload-file material-upload-file--one" type="button" aria-label="上传材料1" @click="openMaterialPicker('one')">
      <input
        ref="materialOneInput"
        class="material-upload-file__native"
        type="file"
        accept="image/*"
        @change="materialOneUpload.selectFile"
      />
      <img
        v-if="getUploadPreviewUrl('one')"
        class="material-upload-file__preview"
        :src="getUploadPreviewUrl('one')"
        alt=""
        aria-hidden="true"
      />
      <span v-if="getUploadLabel('one')" class="material-upload-file__label">{{ getUploadLabel('one') }}</span>
    </button>

    <button class="material-upload-file material-upload-file--two" type="button" aria-label="上传材料2" @click="openMaterialPicker('two')">
      <input
        ref="materialTwoInput"
        class="material-upload-file__native"
        type="file"
        accept="image/*"
        @change="materialTwoUpload.selectFile"
      />
      <img
        v-if="getUploadPreviewUrl('two')"
        class="material-upload-file__preview"
        :src="getUploadPreviewUrl('two')"
        alt=""
        aria-hidden="true"
      />
      <span v-if="getUploadLabel('two')" class="material-upload-file__label">{{ getUploadLabel('two') }}</span>
    </button>

    <div class="material-upload-input material-upload-input--employee">{{ activityStore.loginForm.employeeNo }}</div>
    <div class="material-upload-input material-upload-input--email">{{ activityStore.loginForm.email }}</div>
    <p
      v-if="visibleStatusText"
      class="material-upload-status"
      aria-live="polite"
    >
      {{ visibleStatusText }}
    </p>
    <button class="material-upload-action material-upload-action--submit" type="submit" :disabled="!canSubmitRegistration || isSubmitting" aria-label="提交材料" />
    <button class="material-upload-action material-upload-action--status" type="button" aria-label="查询审核状态" @click="goStatus" />
    <button class="material-upload-action material-upload-action--return" type="button" aria-label="返回" @click="goBack" />
  </form>
</template>

<style scoped>
.material-upload-layer {
  --stage-width: min(100vw, 941px);

  position: fixed;
  inset: 0;
  z-index: 8;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  pointer-events: none;
}

.material-upload-file,
.material-upload-input,
.material-upload-action,
.material-upload-status {
  position: absolute;
  box-sizing: border-box;
  pointer-events: auto;
  transform: translateZ(0);
}

.material-upload-file,
.material-upload-action {
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.material-upload-file {
  top: 25.9%;
  display: grid;
  place-items: end center;
  width: 27%;
  height: 14.4%;
  padding: 0 6% 5%;
  overflow: hidden;
  border-radius: clamp(10px, calc(var(--stage-width) * 0.024), 22px);
}

.material-upload-file--one {
  left: 21.8%;
}

.material-upload-file--two {
  left: 51.1%;
}

.material-upload-file__native {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  opacity: 0;
  pointer-events: none;
}

.material-upload-file__preview {
  position: absolute;
  inset: 10%;
  z-index: 0;
  width: 80%;
  height: 70%;
  object-fit: contain;
  object-position: center;
  background: rgba(255, 255, 255, 0.46);
  border-radius: 10px;
}

.material-upload-file__label {
  position: relative;
  z-index: 1;
  width: 100%;
  min-width: 0;
  overflow: hidden;
  color: #071962;
  font-size: clamp(11px, calc(var(--stage-width) * 0.024), 22px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.material-upload-input {
  left: 28.5%;
  width: 47%;
  height: 4.7%;
  padding: 0;
  color: #071962;
  font-size: clamp(18px, calc(var(--stage-width) * 0.041), 38px);
  font-weight: 900;
  line-height: 1;
  background: transparent;
  border: 0;
  outline: 0;
}

.material-upload-file:focus-visible,
.material-upload-action:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.material-upload-input--employee {
  top: 60.4%;
}

.material-upload-input--email {
  top: 67.2%;
}

.material-upload-status {
  top: 72.6%;
  right: 21%;
  left: 21%;
  margin: 0;
  color: #071962;
  font-size: clamp(11px, calc(var(--stage-width) * 0.025), 23px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
}

.material-upload-action {
  left: 20.4%;
  width: 59.8%;
  height: 5.8%;
}

.material-upload-action--submit {
  top: 74.7%;
}

.material-upload-action--status {
  top: 82.3%;
}

.material-upload-action--return {
  top: 89.1%;
}

.material-upload-action:disabled {
  cursor: not-allowed;
  background: rgba(7, 25, 98, 0.16);
  border-radius: 12px;
  box-shadow: inset 0 0 0 3px rgba(7, 25, 98, 0.2);
}

.material-upload-file:hover,
.material-upload-action:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.material-upload-file:active,
.material-upload-action:active {
  transform: translateY(2px) scale(0.99);
}

@media (min-aspect-ratio: 3 / 4) {
  .material-upload-layer {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
