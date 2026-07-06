<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import ruleBgUrl from '@/assets/image/common/login_bg.png'
import approvedIconUrl from '@/assets/image/more-available/through-ok.png'
import checkStatusButtonUrl from '@/assets/image/common/buttom-bg-6.png'
import submitButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import dialogConfirmButtonUrl from '@/assets/image/common/buttom-bg.png'
import materialDividerUrl from '@/assets/image/common/br.png'
import emailIconUrl from '@/assets/image/icon/email.png'
import idIconUrl from '@/assets/image/icon/id.png'
import emailInputBgUrl from '@/assets/image/common/info-item-bg.png'
import employeeInputBgUrl from '@/assets/image/common/info-item-bg.png'
import materialButtonBgUrl from '@/assets/image/more-available/upload-bg.png'
import materialOneUrl from '@/assets/image/more-available/upload-but-1.png'
import materialTwoUrl from '@/assets/image/more-available/upload-but-2.png'
import materialTitleUrl from '@/assets/image/more-available/titile.png'
import uploadMaterialsBgUrl from '@/assets/image/common/more-avabils.png'
import popUpBgUrl from '@/assets/image/common/pop-up-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-5.png'
import submitSuccessIconUrl from '@/assets/image/more-available/submit-ok.png'
import underReviewIconUrl from '@/assets/image/more-available/Under-ok.png'
import { computed, onMounted, shallowRef, useTemplateRef } from 'vue'
import { useRouter } from 'vue-router'

import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useLocalUpload } from '@/composables/useLocalUpload'
import { useStableViewport } from '@/composables/useStableViewport'
import { useActivityStore } from '@/stores/activity'
import { useAuthStore } from '@/stores/auth'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'

type DialogType = 'submit-success' | 'under-review' | 'approved'
type MaterialSlot = 'one' | 'two'

const router = useRouter()
const activityStore = useActivityStore()
const authStore = useAuthStore()
const pageRef = useTemplateRef<HTMLElement>('page')
const activeDialog = shallowRef<DialogType | null>(null)
const formError = shallowRef('')
const isSubmitting = shallowRef(false)
const isCheckingStatus = shallowRef(false)
const materialOneInput = useTemplateRef<HTMLInputElement>('materialOneInput')
const materialTwoInput = useTemplateRef<HTMLInputElement>('materialTwoInput')
const { isCompactHeight, viewportStyle } = useStableViewport()

useStableInputFocus(pageRef)

const materialOneUpload = useLocalUpload({
  usageType: 'registration_material',
  accept: ['image/*'],
  formatErrorMessage: '材料仅支持图片文件',
})
const materialTwoUpload = useLocalUpload({
  usageType: 'registration_material',
  accept: ['image/*'],
  formatErrorMessage: '材料仅支持图片文件',
})

onMounted(async () => {
  await authStore.restoreSession()
  await activityStore.loadRegistrationProfile()
  activityStore.loginForm.employeeNo = activityStore.loginForm.employeeNo || authStore.user?.employeeNo || ''
  activityStore.loginForm.email = activityStore.loginForm.email || authStore.user?.email || ''
})

const materialOneFileName = computed(() => materialOneUpload.fileSummaryLabel.value)
const materialTwoFileName = computed(() => materialTwoUpload.fileSummaryLabel.value)
const materialOnePreviewUrl = computed(() => materialOneUpload.previewUrl.value)
const materialTwoPreviewUrl = computed(() => materialTwoUpload.previewUrl.value)
const materialFileName = computed(() =>
  [materialOneFileName.value, materialTwoFileName.value].filter(Boolean).join('、'),
)
const materialUploads = computed(() => [materialOneUpload, materialTwoUpload])
const hasSubmittableMaterial = computed(() => materialUploads.value.some((item) => item.canSubmit.value))
const uploadError = computed(
  () =>
    formError.value ||
    materialOneUpload.errorMessage.value ||
    materialTwoUpload.errorMessage.value,
)
const materialUploadStatus = computed(() => {
  if (materialOneUpload.status.value === 'uploading' || materialTwoUpload.status.value === 'uploading') {
    return '材料上传中，请稍候'
  }

  if (hasSubmittableMaterial.value) {
    return '材料已上传，点击提交后进入审核'
  }

  return ''
})

const dialogImage = computed(() => {
  if (activeDialog.value === 'submit-success') {
    return submitSuccessIconUrl
  }

  if (activeDialog.value === 'approved') {
    return approvedIconUrl
  }

  return underReviewIconUrl
})

const dialogLabel = computed(() => {
  if (activeDialog.value === 'submit-success') {
    return '提交成功'
  }

  if (activeDialog.value === 'approved') {
    return '审核通过'
  }

  return '审核中'
})

const dialogIconClass = computed(() => ({
  'more-available-dialog__icon--submit-success': activeDialog.value === 'submit-success',
  'more-available-dialog__icon--under-review': activeDialog.value === 'under-review',
  'more-available-dialog__icon--approved': activeDialog.value === 'approved',
}))

async function submitMaterials() {
  if (isSubmitting.value) {
    return
  }

  if (!hasSubmittableMaterial.value) {
    formError.value = '请至少上传一份材料'
    showAppError(formError.value)
    return
  }

  const materialRecords = materialUploads.value
    .filter((item) => item.canSubmit.value)
    .map((item) => item.markCommitted())
    .filter((item) => item !== null)

  if (materialRecords.length === 0) {
    formError.value = '请至少上传一份材料'
    showAppError(formError.value)
    return
  }

  isSubmitting.value = true
  formError.value = ''

  try {
    await activityStore.submitRegistration({
      applicationType: 'extra_quota',
      employeeNo: activityStore.loginForm.employeeNo,
      email: activityStore.loginForm.email,
      childrenCount: activityStore.registrationForm.childrenCount,
      materialFileName: materialFileName.value,
      materialFile: materialRecords[0] ?? null,
      materialFiles: materialRecords,
    })
    activeDialog.value = 'submit-success'
  } catch (error) {
    formError.value = getAppErrorMessage(error, '提交材料失败，请稍后重试')
    showAppError(formError.value)
  } finally {
    isSubmitting.value = false
  }
}

async function checkStatus() {
  if (isCheckingStatus.value) {
    return
  }

  isCheckingStatus.value = true
  formError.value = ''

  try {
    const status = await activityStore.loadRegistrationStatus({ applicationType: 'extra_quota' })
    activeDialog.value = status.auditStatus === 'approved' ? 'approved' : 'under-review'
  } catch (error) {
    formError.value = getAppErrorMessage(error, '查询审核状态失败，请稍后重试')
    showAppError(formError.value)
  } finally {
    isCheckingStatus.value = false
  }
}

function goBack() {
  navigateBack(router)
}

function closeDialog() {
  activeDialog.value = null
}

function openMaterialPicker(slot: MaterialSlot) {
  const input = slot === 'one' ? materialOneInput.value : materialTwoInput.value
  if (!input) {
    return
  }

  input.value = ''
  input.click()
}

function handleMaterialChange(slot: MaterialSlot, event: Event) {
  formError.value = ''
  const uploader = slot === 'one' ? materialOneUpload : materialTwoUpload
  void uploader.selectFile(event)
}

</script>

<template>
  <main
    ref="page"
    class="more-available-page"
    :class="{ 'more-available-page--compact': isCompactHeight }"
    aria-label="申请更多报名名额"
    :style="{ ...viewportStyle, backgroundImage: `url(${ruleBgUrl})` }"
  >
    <section class="more-available-stage">
      <header class="more-available-stage__header">
        <img class="more-available-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="more-available-form" @submit.prevent="submitMaterials">
        <section
          class="more-available-form__panel"
          aria-label="上传材料"
          :style="{ backgroundImage: `url(${uploadMaterialsBgUrl})` }"
        >
          <img class="more-available-form__title-image" :src="materialTitleUrl" alt="" aria-hidden="true" />

          <div class="more-available-form__materials">
            <button
              class="more-available-form__material"
              :class="{ 'more-available-form__material--filled': materialOneFileName }"
              type="button"
              :aria-label="materialOneFileName ? '重新选择材料1' : '上传材料1'"
              :style="{ backgroundImage: `url(${materialButtonBgUrl})` }"
              @click="openMaterialPicker('one')"
            >
              <img
                v-if="!materialOnePreviewUrl"
                class="more-available-form__material-button"
                :src="materialOneUrl"
                alt=""
                aria-hidden="true"
              />
              <img
                v-if="materialOnePreviewUrl"
                class="more-available-form__material-preview"
                :src="materialOnePreviewUrl"
                alt=""
                aria-hidden="true"
              />
              <span v-if="materialOneFileName" class="more-available-form__material-file">
                {{ materialOneFileName }}
              </span>
              <span v-if="materialOneUpload.status.value === 'uploading'" class="more-available-form__material-status">
                {{ materialOneUpload.progress.value }}%
              </span>
            </button>

            <button
              class="more-available-form__material"
              :class="{ 'more-available-form__material--filled': materialTwoFileName }"
              type="button"
              :aria-label="materialTwoFileName ? '重新选择材料2' : '上传材料2'"
              :style="{ backgroundImage: `url(${materialButtonBgUrl})` }"
              @click="openMaterialPicker('two')"
            >
              <img
                v-if="!materialTwoPreviewUrl"
                class="more-available-form__material-button"
                :src="materialTwoUrl"
                alt=""
                aria-hidden="true"
              />
              <img
                v-if="materialTwoPreviewUrl"
                class="more-available-form__material-preview"
                :src="materialTwoPreviewUrl"
                alt=""
                aria-hidden="true"
              />
              <span v-if="materialTwoFileName" class="more-available-form__material-file">
                {{ materialTwoFileName }}
              </span>
              <span v-if="materialTwoUpload.status.value === 'uploading'" class="more-available-form__material-status">
                {{ materialTwoUpload.progress.value }}%
              </span>
            </button>
          </div>

          <input
            ref="materialOneInput"
            class="more-available-form__file-input"
            type="file"
            accept="image/*"
            @change="handleMaterialChange('one', $event)"
          />
          <input
            ref="materialTwoInput"
            class="more-available-form__file-input"
            type="file"
            accept="image/*"
            @change="handleMaterialChange('two', $event)"
          />
          <p v-if="uploadError" class="more-available-form__upload-error" role="alert">
            {{ uploadError }}
          </p>
          <p v-else-if="materialUploadStatus" class="more-available-form__upload-status">
            {{ materialUploadStatus }}
          </p>
          <img class="more-available-form__divider" :src="materialDividerUrl" alt="" aria-hidden="true" />
          <div class="more-available-form__notes" aria-label="材料说明">
            <p>*如您需要申请更多报名名额，请上传子女出生医学证明照片，父母至少一方需为HPE员工。</p>
            <p>*证明材料仅用于申请更多报名名额，所有信息将严格保密。</p>
            <p>*多子女申请名额，才艺大赛仅支持选择儿童组。</p>
          </div>
        </section>

        <label class="more-available-form__field" :style="{ backgroundImage: `url(${employeeInputBgUrl})` }">
          <span class="more-available-form__label">员工号</span>
          <img class="more-available-form__input-icon" :src="idIconUrl" alt="" aria-hidden="true" />
          <input
            v-model="activityStore.loginForm.employeeNo"
            class="more-available-form__input"
            autocomplete="username"
            placeholder="请输入员工工号"
            disabled
            inputmode="numeric"
          />
        </label>

        <label class="more-available-form__field" :style="{ backgroundImage: `url(${emailInputBgUrl})` }">
          <span class="more-available-form__label">邮箱</span>
          <img class="more-available-form__input-icon" :src="emailIconUrl" alt="" aria-hidden="true" />
          <input
            v-model="activityStore.loginForm.email"
            class="more-available-form__input"
            disabled
            autocomplete="email"
            placeholder="请输入邮箱"
            inputmode="email"
          />
        </label>

        <button
          class="more-available-form__plain-button more-available-form__submit"
          type="submit"
          :style="{ backgroundImage: `url(${submitButtonUrl})` }"
          aria-label="提交材料"
          :disabled="isSubmitting"
        >
          {{ isSubmitting ? '提交中' : '提交材料' }}
        </button>

        <div class="more-available-form__secondary-actions">
          <button
            class="more-available-form__plain-button more-available-form__plain-button--secondary"
            :class="{ 'more-available-form__plain-button--checking': isCheckingStatus }"
            type="button"
            :style="{ backgroundImage: `url(${checkStatusButtonUrl})` }"
            aria-label="查询审核状态"
            :disabled="isCheckingStatus"
            @click="checkStatus"
          >
            {{ isCheckingStatus ? '查询中' : '查询审核状态' }}
          </button>

          <button
            class="more-available-form__plain-button more-available-form__plain-button--secondary more-available-form__plain-button--return"
            type="button"
            :style="{ backgroundImage: `url(${returnButtonUrl})` }"
            aria-label="返回"
            @click="goBack"
          >
            返回
          </button>
        </div>
      </form>

      <div v-if="activeDialog" class="more-available-dialog" role="dialog" aria-modal="true" :aria-label="dialogLabel">
        <button class="more-available-dialog__backdrop" type="button" aria-label="关闭弹框" @click="closeDialog" />

        <section class="more-available-dialog__panel">
          <img class="more-available-dialog__bg" :src="popUpBgUrl" alt="" aria-hidden="true" />
          <img
            class="more-available-dialog__icon"
            :class="dialogIconClass"
            :src="dialogImage"
            alt=""
            aria-hidden="true"
          />
          <p class="more-available-dialog__title">{{ dialogLabel }}</p>
          <button
            class="more-available-dialog__confirm"
            type="button"
            :style="{ backgroundImage: `url(${dialogConfirmButtonUrl})` }"
            :aria-label="`确定${dialogLabel}`"
            @click="closeDialog"
          >
            确认
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.more-available-page {
  --more-available-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--more-available-height);
  overflow: hidden;
  overscroll-behavior: none;
  background: linear-gradient(180deg, #006bff 0%, #54baff 56%, #72c8ff 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.more-available-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);
  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: var(--more-available-height);
  margin: 0 auto;
  overflow: hidden;
}

.more-available-stage__header {
  display: flex;
  align-items: flex-start;
  padding: clamp(20px, 4.1vw, 38px) clamp(24px, 4.6vw, 43px) 0;
}

.more-available-stage__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form {
  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  align-content: start;
  gap: clamp(7px, 1.25vw, 12px);
  padding: clamp(10px, 2vw, 20px) clamp(24px, 7vw, 148px) clamp(18px, 3vw, 36px);
  transform: translateY(5%);
}

.more-available-form__panel {
  position: relative;
  display: grid;
  grid-template-rows: auto auto auto 1fr;
  gap: clamp(10px, 2vw, 18px);
  width: min(calc(var(--stage-width) * 0.75), 659px);
  aspect-ratio: 649 / 637;
  box-sizing: border-box;
  padding: 15% 3% 8%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.more-available-form__title-image {
  position: absolute;
  top: -23%;
  left: 50%;
  z-index: 3;
  display: block;
  width: 29%;
  height: auto;
  transform: translateX(-50%);
  pointer-events: none;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form__materials {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(18px, 4vw, 38px);
  width: 78%;
  justify-self: center;
}

.more-available-form__material {
  position: relative;
  display: grid;
  place-items: center;
  aspect-ratio: 1;
  padding: 0;
  overflow: hidden;
  cursor: pointer;
  background: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: contain;
  border: 0;
  border-radius: clamp(10px, calc(var(--stage-width) * 0.024), 22px);
}

.more-available-form__material--filled {
  filter: drop-shadow(0 0 clamp(4px, 1vw, 10px) rgba(255, 255, 255, 0.9));
}

.more-available-form__material-button {
  display: block;
  width: 76%;
  height: auto;
  pointer-events: none;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form__material-preview {
  position: absolute;
  inset: 13%;
  z-index: 1;
  width: 74%;
  height: 60%;
  object-fit: contain;
  object-position: center;
  background: rgba(255, 255, 255, 0.5);
  border-radius: clamp(8px, 1.6vw, 15px);
}

.more-available-form__material-file {
  position: absolute;
  z-index: 2;
  right: 10%;
  bottom: 8%;
  left: 10%;
  display: block;
  padding: 0.22em 0.45em;
  overflow: hidden;
  color: #064cff;
  font-size: clamp(11px, calc(var(--stage-width) * 0.022), 20px);
  font-weight: 900;
  line-height: 1.2;
  text-overflow: ellipsis;
  white-space: nowrap;
  background: rgba(255, 255, 255, 0.86);
  border-radius: 999px;
}

.more-available-form__material-status {
  position: absolute;
  z-index: 2;
  top: 9%;
  right: 11%;
  display: grid;
  place-items: center;
  min-width: clamp(30px, 6vw, 56px);
  height: clamp(22px, 4.6vw, 42px);
  color: #ffffff;
  font-size: clamp(12px, calc(var(--stage-width) * 0.025), 22px);
  font-weight: 900;
  line-height: 1;
  background: #1265ff;
  border: 2px solid rgba(255, 255, 255, 0.78);
  border-radius: 999px;
}

.more-available-form__file-input {
  position: absolute;
  width: 1px;
  height: 1px;
  opacity: 0;
  pointer-events: none;
}

.more-available-form__upload-error {
  z-index: 2;
  justify-self: center;
  width: 80%;
  margin: 0;
  color: #ff2d2d;
  font-size: clamp(11px, calc(var(--stage-width) * 0.022), 20px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
}

.more-available-form__upload-status {
  z-index: 2;
  justify-self: center;
  width: 80%;
  margin: 0;
  color: #064cff;
  font-size: clamp(11px, calc(var(--stage-width) * 0.021), 19px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
}

.more-available-form__divider {
  display: block;
  width: 80%;
  height: auto;
  justify-self: center;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form__notes {
  display: grid;
  gap: clamp(3px, 0.7vw, 7px);
  align-self: center;
  width: 86%;
  justify-self: center;
  color: #1a2857;
  font-size: clamp(11px, calc(var(--stage-width) * 0.021), 19px);
  font-weight: 700;
  line-height: 1.38;
  text-align: left;
}

.more-available-form__notes p {
  margin: 0;
}

.more-available-form__field {
  display: flex;
  align-items: center;
  gap: 2%;
  width: min(calc(var(--stage-width) * 0.6), 508px);
  aspect-ratio: 564 / 103;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.more-available-form__label {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

.more-available-form__input {
  width: 100%;
  height: 100%;
  padding: 0 8% 0 0;
  color: #1d2b3f;
  font-size: clamp(16px, calc(var(--stage-width) * 0.026), 24px);
  font-weight: 700;
  letter-spacing: 0;
  background: transparent;
  border: 0;
  outline: 0;
}

.more-available-form__material:focus-visible,
.more-available-form__plain-button:focus-visible,
.more-available-dialog__backdrop:focus-visible,
.more-available-dialog__confirm:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.more-available-form__input::placeholder {
  color: #475c81;
  opacity: 1;
}

.more-available-form__input-icon {
  flex: none;
  width: clamp(18px, 3vw, 28px);
  height: clamp(18px, 3vw, 28px);
  margin-left: 8%;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form__submit,
.more-available-form__plain-button {
  display: grid;
  place-items: center;
  padding: 0;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.more-available-form__submit:disabled,
.more-available-form__plain-button:disabled {
  cursor: progress;
  opacity: 0.78;
}

.more-available-form__submit {
  width: min(calc(var(--stage-width) * 0.7), 508px);
  aspect-ratio: 680 / 120;
  color: #ffffff;
  font-size: clamp(24px, calc(var(--stage-width) * 0.048), 44px);
  font-weight: 900;
  line-height: 1;
}

.more-available-form__plain-button {
  width: min(calc(var(--stage-width) * 0.6), 508px);
  aspect-ratio: 518 / 97;
  color: #fff;
  font-size: clamp(20px, calc(var(--stage-width) * 0.04), 36px);
  font-weight: 900;
  line-height: 1;
}

.more-available-form__secondary-actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(8px, 2vw, 18px);
  width: min(calc(var(--stage-width) * 0.7), 508px);
}

.more-available-form__plain-button--secondary {
  width: 100%;
  font-size: clamp(18px, calc(var(--stage-width) * 0.034), 30px);
  aspect-ratio: 400 / 125;
}

.more-available-form__plain-button:active {
  transform: translateY(2px) scale(0.99);
}

.more-available-form__plain-button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}


.more-available-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
  padding: clamp(20px, 7vw, 68px);
}

.more-available-dialog__backdrop {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 16, 55, 0.62);
  border: 0;
}

.more-available-dialog__panel {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.7), 659px);
}

.more-available-dialog__bg {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-dialog__icon {
  position: absolute;
  top: 20%;
  left: 50%;
  display: block;
  width: 46%;
  height: auto;
  max-height: 34%;
  object-fit: contain;
  transform: translateX(-50%);
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-dialog__icon--submit-success {
  top: 23%;
  width: 61%;
}

.more-available-dialog__icon--under-review {
  top: 18%;
  width: 45%;
}

.more-available-dialog__icon--approved {
  top: 20%;
  width: 46%;
}

.more-available-dialog__title {
  position: absolute;
  right: 12%;
  bottom: 40%;
  left: 12%;
  margin: 0;
  color: #064cff;
  font-size: clamp(26px, calc(var(--stage-width) * 0.051), 48px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  letter-spacing: 0.03em;
}

.more-available-dialog__confirm {
  position: absolute;
  right: 28%;
  bottom: 7%;
  left: 28%;
  display: grid;
  place-items: center;
  aspect-ratio: 390 / 120;
  padding: 0;
  cursor: pointer;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--stage-width) * 0.043), 38px);
  font-weight: 900;
  line-height: 1;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.more-available-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

.more-available-dialog__confirm:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.more-available-page--compact .more-available-form {
  gap: clamp(7px, 1.5vw, 12px);
  padding-top: clamp(38px, 7.6vw, 62px);
  transform: translateY(8%);
}

.more-available-page--compact .more-available-form__panel {
  width: min(calc(var(--stage-width) * 0.7), 659px);
}
</style>
