<script setup lang="ts">
import { computed, reactive, shallowRef, useTemplateRef } from 'vue'
import { useRouter } from 'vue-router'
import { ActionSheet } from 'vant'
import type { ActionSheetAction } from 'vant'

import logoUrl from '@/assets/image/logo.png'
import infoBgUrl from '@/assets/image/common/info-bg.png'
import infoItemBgUrl from '@/assets/image/common/info-item-bg.png'
import primaryButtonUrl from '@/assets/image/common/buttom-bg.png'
import popUpBgUrl from '@/assets/image/common/pop-up-bg.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import submitSuccessIconUrl from '@/assets/image/release-work/chenggong.png'
import descriptionBgUrl from '@/assets/image/release-work/zuopinmiaoshu.png'
import promptTextBgUrl from '@/assets/image/release-work/zuopinmiaoshu-2.png'
import submitTipIconUrl from '@/assets/image/release-work/tishi.png'
import releaseWorkBgUrl from '@/assets/image/release-work/work-bg.png'
import releaseWorkBorderUrl from '@/assets/image/release-work/work-border-bg.png'
import WorkAudioTurntable from '@/components/business/works/WorkAudioTurntable.vue'
import WorkVideoPreview from '@/components/business/works/WorkVideoPreview.vue'
import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useStableViewport } from '@/composables/useStableViewport'
import { useLocalUpload } from '@/composables/useLocalUpload'
import { limitWorkText, WORK_FIELD_LIMITS } from '@/constants/workFormLimits'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { ACTIVITY_ENDED_MESSAGE, isActivityEnded } from '@/utils/activityDeadline'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'

interface Props {
  type: WorkType
}

interface FormState {
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName: string
  promptText: string
}

type UploadMediaType = 'image' | 'video' | 'audio'

interface UploadMediaOption {
  type: UploadMediaType
  label: string
  accept: string[]
}

interface UploadMediaAction extends ActionSheetAction {
  type: UploadMediaType
}

const props = defineProps<Props>()

const router = useRouter()
const activityStore = useActivityStore()
const isSubmitting = shallowRef(false)
const shouldShowSubmitConfirmDialog = shallowRef(false)
const submittedWork = shallowRef<WorkItem | null>(null)
const pageRef = useTemplateRef<HTMLElement>('page')
const fileInputRef = useTemplateRef<HTMLInputElement>('fileInput')
const selectedUploadType = shallowRef<UploadMediaType>('image')
const shouldShowMediaPicker = shallowRef(false)
const { isCompactHeight, isWideAspect, viewportStyle } = useStableViewport()

useStableInputFocus(pageRef)

const form = reactive<FormState>({
  type: props.type,
  group: 'children',
  title: '',
  description: '',
  toolName: '',
  promptText: '',
})

const isAiWork = computed(() => form.type === 'ai')
const categoryLabel = computed(() => (isAiWork.value ? 'AI 创作' : '传统创作'))
const groupLabel = computed(() => (form.group === 'children' ? '儿童组' : '员工组'))
const shouldShowSubmitSuccessDialog = computed(() => submittedWork.value !== null)
const titlePlaceholder = computed(() => `请输入（${WORK_FIELD_LIMITS.title} 字符内）`)
const toolNamePlaceholder = computed(() => `请输入（${WORK_FIELD_LIMITS.toolName} 字符内）`)
const promptTextPlaceholder = computed(() => `请输入作品生成提示词\n（${WORK_FIELD_LIMITS.promptText} 字符内）`)
const descriptionPlaceholder = computed(() => `请输入（${WORK_FIELD_LIMITS.description} 字符内）`)
const uploadMediaOptions: UploadMediaOption[] = [
  { type: 'image', label: '图片', accept: ['image/*'] },
  { type: 'video', label: '视频', accept: ['video/*', '.mp4'] },
  { type: 'audio', label: '音频', accept: ['audio/mpeg', 'audio/mp3', '.mp3'] },
]
const uploadMediaActions = computed<UploadMediaAction[]>(() =>
  uploadMediaOptions.map((option) => ({
    type: option.type,
    name: option.label,
  }))
)
const activeUploadOption = computed(() => uploadMediaOptions.find((item) => item.type === selectedUploadType.value) ?? uploadMediaOptions[0])
const uploadAccept = computed(() => activeUploadOption.value.accept)
const uploadAcceptText = computed(() => uploadAccept.value.join(','))
const upload = useLocalUpload({
  usageType: 'work_content',
  accept: uploadAccept,
  formatErrorMessage: '文件格式不符合要求，请重新选择对应类型文件。',
})
const uploadStatusText = computed(() => {
  if (upload.status.value === 'uploading') {
    return `上传中 ${upload.progress.value}%`
  }

  if (upload.status.value === 'uploaded') {
    return '上传成功，待管理员提交确认'
  }

  if (upload.status.value === 'error') {
    return upload.errorMessage.value
  }

  return '支持图片、视频或音频文件，文件大小 20M 以内'
})
const shouldShowUploadStatus = computed(() => upload.status.value !== 'idle')
const shouldShowVisualPreview = computed(() => upload.previewUrl.value && upload.fileKind.value !== 'audio')
const shouldShowAudioPreview = computed(() => upload.previewUrl.value && upload.fileKind.value === 'audio')

function getValidationMessage() {
  if (!form.title.trim()) {
    return '请输入作品标题。'
  }

  if (isAiWork.value && !form.toolName.trim()) {
    return '请输入创作工具。'
  }

  if (isAiWork.value && !form.promptText.trim()) {
    return '请输入提示词。'
  }

  if (!isAiWork.value && !form.description.trim()) {
    return '请输入作品描述。'
  }

  if (!upload.canSubmit.value) {
    return '请先上传作品文件。'
  }

  return ''
}

function requestSubmitWork() {
  if (isSubmitting.value) {
    return
  }

  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    return
  }

  const validationMessage = getValidationMessage()
  if (validationMessage) {
    showAppError(validationMessage)
    return
  }

  shouldShowSubmitConfirmDialog.value = true
}

function closeSubmitConfirmDialog() {
  if (!isSubmitting.value) {
    shouldShowSubmitConfirmDialog.value = false
  }
}

async function confirmSubmitWork() {
  if (isSubmitting.value) {
    return
  }

  shouldShowSubmitConfirmDialog.value = false
  await submitWork()
}

async function submitWork() {
  if (isSubmitting.value) {
    return
  }

  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    return
  }

  const validationMessage = getValidationMessage()
  if (validationMessage) {
    showAppError(validationMessage)
    return
  }

  const committedFile = upload.markCommitted()
  if (!committedFile) {
    showAppError('请先上传作品文件。')
    return
  }

  isSubmitting.value = true

  try {
    submittedWork.value = await activityStore.submitWork({
      ...form,
      type: form.type,
      title: limitWorkText(form.title, WORK_FIELD_LIMITS.title),
      description: limitWorkText(form.description, WORK_FIELD_LIMITS.description),
      toolName: limitWorkText(form.toolName, WORK_FIELD_LIMITS.toolName),
      promptText: limitWorkText(form.promptText, WORK_FIELD_LIMITS.promptText),
      uploadedFile: committedFile,
    })
  } catch (error) {
    showAppError(getAppErrorMessage(error, '作品提交失败，请稍后重试。'))
  } finally {
    isSubmitting.value = false
  }
}

function goBack() {
  navigateBack(router)
}

function openMediaPicker() {
  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    return
  }

  shouldShowMediaPicker.value = true
}

function closeMediaPicker() {
  shouldShowMediaPicker.value = false
}

function chooseUploadType(type: UploadMediaType) {
  if (isActivityEnded()) {
    showAppError(ACTIVITY_ENDED_MESSAGE)
    closeMediaPicker()
    return
  }

  selectedUploadType.value = type
  upload.clearFile()
  closeMediaPicker()
  window.setTimeout(() => fileInputRef.value?.click(), 0)
}

function chooseUploadAction(action: ActionSheetAction) {
  chooseUploadType((action as UploadMediaAction).type)
}

function viewMyWorks() {
  void router.push('/works/mine')
}
</script>

<template>
  <main
    ref="page"
    class="work-submit-page"
    :class="{ 'work-submit-page--compact': isCompactHeight, 'work-submit-page--wide': isWideAspect }"
    :aria-label="isAiWork ? '上传AI 创作作品' : '上传传统作品'"
    :style="{ ...viewportStyle, backgroundImage: `url(${bgUrl})` }"
  >
    <section class="work-submit-stage">
      <header class="work-submit-header">
        <img class="work-submit-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="work-submit-content" @submit.prevent="requestSubmitWork">
        <div
          class="work-submit-upload"
          :class="`work-submit-upload--${upload.status.value}`"
          :style="{
            backgroundImage: `url(${releaseWorkBgUrl})`,
            borderImageSource: `url(${releaseWorkBorderUrl})`,
          }"
          role="button"
          tabindex="0"
          aria-label="选择并上传作品文件"
          @click="openMediaPicker"
          @keydown.enter.prevent="openMediaPicker"
          @keydown.space.prevent="openMediaPicker"
        >
          <input
            ref="fileInput"
            class="work-submit-upload__input"
            type="file"
            :accept="uploadAcceptText"
            aria-label="上传作品文件"
            tabindex="-1"
            @click.stop
            @change="upload.selectFile"
          />
          <img
            v-if="shouldShowVisualPreview && upload.fileKind.value === 'image'"
            class="work-submit-upload__preview"
            :src="upload.previewUrl.value"
            alt=""
            aria-hidden="true"
          />
          <WorkVideoPreview
            v-else-if="shouldShowVisualPreview"
            class="work-submit-upload__preview"
            :src="upload.previewUrl.value"
            label="作品视频预览"
            @click.stop
          />
          <WorkAudioTurntable
            v-else-if="shouldShowAudioPreview && upload.previewUrl.value"
            class="work-submit-upload__audio"
            :src="upload.previewUrl.value"
            :label="upload.fileSummaryLabel.value || '音频作品'"
            @click.stop
          />
          <span v-if="!upload.previewUrl.value" class="work-submit-upload__placeholder"></span>
          <span v-if="shouldShowUploadStatus" class="work-submit-upload__status">
            {{ uploadStatusText }}
          </span>
          <span v-else-if="!upload.previewUrl.value" class="work-submit-upload__hint">*支持图片/视频/音频，作品大小限制在20M 以内</span>
        </div>

        <section
          class="work-submit-panel"
          :style="{ backgroundImage: `url(${infoBgUrl})` }"
          aria-label="作品信息"
        >
          <label class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品标题</span>
            <input
              v-model="form.title"
              class="work-submit-field__control"
              :placeholder="titlePlaceholder"
              :maxlength="WORK_FIELD_LIMITS.title"
            />
          </label>

          <label class="work-submit-field work-submit-field--select" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品分组</span>
            <span class="work-submit-field__value">{{ groupLabel }}</span>
            <select v-model="form.group" class="work-submit-field__native" aria-label="作品分组">
              <option value="children">儿童组</option>
              <option value="employee">员工组</option>
            </select>
          </label>

          <label class="work-submit-field work-submit-field--select" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品分类</span>
            <span class="work-submit-field__value">{{ categoryLabel }}</span>
            <select v-model="form.type" class="work-submit-field__native" aria-label="作品分类">
              <option value="traditional">传统创作</option>
              <option value="ai">AI 创作</option>
            </select>
          </label>

          <label v-if="isAiWork" class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">创作工具</span>
            <input
              v-model="form.toolName"
              class="work-submit-field__control"
              :placeholder="toolNamePlaceholder"
              :maxlength="WORK_FIELD_LIMITS.toolName"
            />
          </label>

          <label
            v-if="isAiWork"
            class="work-submit-field work-submit-field--prompt"
            :style="{ backgroundImage: `url(${promptTextBgUrl})` }"
          >
            <span class="work-submit-field__label">作品描述</span>
            <textarea
              v-model="form.promptText"
              class="work-submit-field__control work-submit-field__control--prompt"
              :placeholder="promptTextPlaceholder"
              :maxlength="WORK_FIELD_LIMITS.promptText"
            />
          </label>

          <label
            v-if="!isAiWork"
            class="work-submit-field work-submit-field--area"
            :style="{ backgroundImage: `url(${descriptionBgUrl})` }"
          >
            <span class="work-submit-field__label">作品描述</span>
            <textarea
              v-model="form.description"
              class="work-submit-field__control work-submit-field__control--area"
              :placeholder="descriptionPlaceholder"
              :maxlength="WORK_FIELD_LIMITS.description"
            />
          </label>
        </section>

        <button
          class="work-submit-primary"
          type="submit"
          :disabled="isSubmitting"
          :style="{ backgroundImage: `url(${primaryButtonUrl})` }"
        >
          {{ isSubmitting ? '提交中' : '提交作品' }}
        </button>

        <button
          class="work-submit-return"
          type="button"
          aria-label="返回"
          :style="{ backgroundImage: `url(${returnButtonUrl})` }"
          @click="goBack"
        >
          返回
        </button>
      </form>

      <ActionSheet
        v-model:show="shouldShowMediaPicker"
        class="work-submit-picker"
        title="选择上传类型"
        description="请选择作品文件类型"
        cancel-text="取消"
        teleport="body"
        :actions="uploadMediaActions"
        @select="chooseUploadAction"
        @cancel="closeMediaPicker"
      />

      <div
        v-if="shouldShowSubmitConfirmDialog"
        class="work-submit-dialog work-submit-confirm-dialog"
        role="dialog"
        aria-modal="true"
        aria-label="作品提交前提醒"
      >
        <div class="work-submit-dialog__backdrop" aria-hidden="true" @click="closeSubmitConfirmDialog" />
        <section class="work-submit-dialog__panel work-submit-confirm-dialog__panel">
          <img class="work-submit-dialog__bg" :src="popUpBgUrl" alt="" aria-hidden="true" />
          <img class="work-submit-confirm-dialog__mark" :src="submitTipIconUrl" alt="" aria-hidden="true" />
          <p class="work-submit-confirm-dialog__message">
            <span>作品上传后无法删除</span>
            <span>只可对作品标题、描述进行调整</span>
            <span>无法修改作品的分组和类型</span>
            <span>请谨慎填写</span>
          </p>
          <button
            class="work-submit-dialog__confirm work-submit-confirm-dialog__confirm"
            type="button"
            aria-label="确认提交作品"
            :disabled="isSubmitting"
            @click="confirmSubmitWork"
          >
            <span class="work-submit-dialog__confirm-bg" :style="{ backgroundImage: `url(${primaryButtonUrl})` }" />
            <span class="work-submit-dialog__confirm-text">{{ isSubmitting ? '提交中' : '确认' }}</span>
          </button>
        </section>
      </div>

      <div
        v-if="shouldShowSubmitSuccessDialog"
        class="work-submit-dialog"
        role="dialog"
        aria-modal="true"
        aria-label="作品提交成功"
      >
        <div class="work-submit-dialog__backdrop" aria-hidden="true" />
        <section class="work-submit-dialog__panel">
          <img class="work-submit-dialog__bg" :src="popUpBgUrl" alt="" aria-hidden="true" />
          <img class="work-submit-dialog__icon" :src="submitSuccessIconUrl" alt="" aria-hidden="true" />
          <p class="work-submit-dialog__title">提交成功</p>
          <button class="work-submit-dialog__confirm" type="button" aria-label="提交成功，确定" @click="viewMyWorks">
            <span class="work-submit-dialog__confirm-bg" :style="{ backgroundImage: `url(${primaryButtonUrl})` }" />
            <span class="work-submit-dialog__confirm-text">确定</span>
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.work-submit-page {
  --work-submit-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--work-submit-height);
  overflow: hidden;
  overscroll-behavior: none;
  touch-action: manipulation;
  background:
    linear-gradient(180deg, #006bff 0%, #159bff 56%, #004fc8 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: var(--work-submit-height);
  margin: 0 auto;
  overflow: hidden;
}

.work-submit-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.work-submit-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-content {
  --content-width: min(calc(var(--stage-width) * 0.7), 659px);

  position: relative;
  z-index: 2;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: clamp(9px, 1.65vw, 15px);
  width: min(var(--content-width), calc(var(--stable-viewport-width, 100vw) - 42px));
  min-height: 0;
  max-height: 100%;
  margin: 0 auto;
  padding: clamp(6px, 1.4vw, 14px) 0 clamp(18px, 3vw, 30px);
  overflow-x: hidden;
  overflow-y: auto;
  overscroll-behavior: contain;
  -webkit-overflow-scrolling: touch;
}

.work-submit-upload {
  position: relative;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 100%;
  height: calc(var(--content-width) * 484 / 712);
  max-height: calc(var(--work-submit-height) * 0.29);
  overflow: hidden;
  box-sizing: border-box;
  background-color: #002d9d;
  background-position: center;
  background-repeat: no-repeat;
  background-clip: padding-box;
  background-origin: padding-box;
  background-size: 100% 100%;
  border: clamp(18px, 3.6vw, 34px) solid transparent;
  border-image-slice: 42;
  border-image-repeat: stretch;
}

.work-submit-upload__placeholder {
  position: absolute;
  top: 49%;
  left: 50%;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 30.5%;
  aspect-ratio: 1;
  color: #ffffff;
  font-size: clamp(18px, calc(var(--content-width) * 0.054), 38px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  white-space: nowrap;
  transform: translate(-50%, -50%);
}

.work-submit-upload__input {
  position: absolute;
  width: 1px;
  height: 1px;
  z-index: 3;
  padding: 0;
  opacity: 0;
  pointer-events: none;
}

.work-submit-upload__preview {
  position: absolute;
  inset: 0;
  z-index: 1;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: center;
  background: rgba(255, 255, 255, 0.18);
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-upload__audio {
  position: absolute;
  inset: 0;
  z-index: 1;
}

.work-submit-upload__status {
  position: relative;
  z-index: 2;
  display: block;
  max-width: 72%;
  color: #ffffff;
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
}

.work-submit-upload__status {
  position: absolute;
  right: 12%;
  bottom: 12%;
  left: 12%;
  padding: 0.2em 0.5em;
  font-size: clamp(12px, calc(var(--content-width) * 0.036), 28px);
  background: rgba(0, 23, 98, 0.58);
  border-radius: 999px;
}

.work-submit-upload__hint {
  position: absolute;
  right: 8%;
  bottom: 8.5%;
  left: 8%;
  z-index: 2;
  color: #ffffff;
  font-size: clamp(11px, calc(var(--content-width) * 0.033), 24px);
  font-weight: 900;
  line-height: 1.15;
  text-align: center;
}

.work-submit-upload--error .work-submit-upload__status {
  color: #ffeb3b;
}

.work-submit-panel {
  display: grid;
  align-content: start;
  flex: 0 0 auto;
  gap: clamp(7px, 1.25vw, 16px);
  width: 100%;
  height: calc(var(--content-width) * 708 / 706);
  max-height: calc(var(--work-submit-height) * 0.43);
  box-sizing: border-box;
  padding: 6.1% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-panel--ai {
  gap: clamp(5px, 1vw, 9px);
  height: calc(var(--content-width) * 800 / 706);
  max-height: calc(var(--work-submit-height) * 0.48);
  padding-top: 5.2%;
  padding-bottom: 5.2%;
}

.work-submit-field {
  position: relative;
  display: grid;
  grid-template-columns: 30% minmax(0, 1fr);
  align-items: center;
  width: 100%;
  height: calc((var(--content-width) * 0.882) * 102 / 622);
  box-sizing: border-box;
  padding: 0 6.2%;
  color: #09176f;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-field--area {
  align-items: start;
  height: calc((var(--content-width) * 0.882) * 261 / 622);
  padding-top: 5.3%;
}

.work-submit-field--prompt {
  align-items: start;
  height: calc((var(--content-width) * 0.882) * 164 / 622);
  padding-top: 4.2%;
}

.work-submit-field__label,
.work-submit-field__value,
.work-submit-field__control {
  color: #071962;
  font-size: clamp(13px, calc(var(--content-width) * 0.032), 36px);
  font-weight: 900;
  line-height: 1.18;
}

.work-submit-field__label {
  white-space: nowrap;
}

.work-submit-field--select .work-submit-field__label,
.work-submit-field--select .work-submit-field__value {
  pointer-events: none;
}

.work-submit-field__control {
  width: 100%;
  min-width: 0;
  box-sizing: border-box;
  padding: 0;
  color: #1265ff;
  background: transparent;
  border: 0;
  outline: 0;
}

.work-submit-primary:focus-visible,
.work-submit-return:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.work-submit-field__control::placeholder {
  color: #1472ff;
  opacity: 1;
}

.work-submit-field__control--area {
  height: clamp(92px, 18vw, 174px);
  resize: none;
}

.work-submit-field__control--prompt {
  height: clamp(54px, 10vw, 104px);
  resize: none;
}

.work-submit-field__control--prompt::placeholder {
  white-space: pre-line;
}

.work-submit-field__value {
  color: #1265ff;
}

.work-submit-field--select::after {
  position: absolute;
  top: 50%;
  right: 7%;
  width: 0;
  height: 0;
  content: "";
  border-top: clamp(8px, 1.6vw, 15px) solid #071962;
  border-right: clamp(8px, 1.6vw, 15px) solid transparent;
  border-left: clamp(8px, 1.6vw, 15px) solid transparent;
  pointer-events: none;
  transform: translateY(-35%);
}

.work-submit-field__native {
  position: absolute;
  inset: 0;
  z-index: 2;
  width: 100%;
  height: 100%;
  cursor: pointer;
  opacity: 0;
}

.work-submit-primary {
  flex: 0 0 auto;
  width: min(96.6%, 680px);
  height: calc(min(var(--content-width) * 0.966, 680px) * 120 / 680);
  padding: 0;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--content-width) * 0.060), 55px);
  font-weight: 900;
  line-height: 1;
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

.work-submit-primary:disabled {
  cursor: pointer;
  filter: none;
  opacity: 1;
}

.work-submit-return {
  flex: 0 0 auto;
  display: grid;
  place-items: center;
  width: min(96.6%, 680px);
  height: calc(min(var(--content-width) * 0.966, 680px) * 120 / 680);
  padding: 0;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--content-width) * 0.060), 55px);
  font-weight: 900;
  line-height: 1;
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

.work-submit-primary:active,
.work-submit-return:active {
  transform: translateY(2px) scale(0.99);
}

.work-submit-primary:hover,
.work-submit-return:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.work-submit-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
  padding: clamp(20px, 5vw, 48px);
}

.work-submit-picker {
  --van-action-sheet-header-font-size: clamp(20px, 5vw, 28px);
  --van-action-sheet-description-font-size: clamp(13px, 3.5vw, 18px);
  --van-action-sheet-item-font-size: clamp(18px, 4.8vw, 26px);
  --van-action-sheet-item-text-color: #071962;
  --van-action-sheet-cancel-text-color: #1265ff;
  --van-action-sheet-item-background: #ffffff;
  --van-action-sheet-cancel-padding-color: rgba(7, 25, 98, 0.08);

  width: min(100vw, 941px);
  right: 0;
  left: 0;
  overflow: hidden;
  margin: 0 auto;
  background: rgba(255, 247, 217, 0.98);
  border-radius: clamp(18px, 4vw, 34px) clamp(18px, 4vw, 34px) 0 0;
  box-shadow: 0 -18px 56px rgba(0, 20, 74, 0.28);
}

.work-submit-picker :deep(.van-action-sheet__header),
.work-submit-picker :deep(.van-action-sheet__item),
.work-submit-picker :deep(.van-action-sheet__cancel) {
  font-weight: 900;
}

.work-submit-picker :deep(.van-action-sheet__description) {
  padding-top: 0;
  color: rgba(7, 25, 98, 0.72);
  font-weight: 800;
}

.work-submit-picker :deep(.van-action-sheet__item),
.work-submit-picker :deep(.van-action-sheet__cancel) {
  min-height: clamp(54px, 12vw, 82px);
}

.work-submit-dialog__backdrop {
  position: absolute;
  inset: 0;
  background: rgba(0, 20, 74, 0.64);
}

.work-submit-dialog__panel {
  --dialog-width: clamp(280px, 50vw, 520px);

  position: relative;
  z-index: 1;
  width: min(var(--dialog-width), calc(var(--stage-width) - 40px));
  container-type: inline-size;
  filter: drop-shadow(0 clamp(12px, 4vw, 34px) clamp(20px, 6vw, 56px) rgba(0, 31, 118, 0.42));
}

.work-submit-dialog__bg {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-dialog__icon {
  position: absolute;
  top: 23%;
  left: 50%;
  display: block;
  width: 61%;
  height: auto;
  max-height: 34%;
  object-fit: contain;
  transform: translateX(-50%);
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-dialog__title {
  position: absolute;
  right: 12%;
  bottom: 40%;
  left: 12%;
  margin: 0;
  color: #064cff;
  font-size: clamp(24px, calc(var(--dialog-width) * 0.092), 42px);
  font-size: clamp(24px, 9.2cqw, 42px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  letter-spacing: 0.03em;
}

.work-submit-dialog__confirm {
  position: absolute;
  right: 28%;
  bottom: 7%;
  left: 28%;
  display: block;
  aspect-ratio: 10 / 3.5;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.work-submit-dialog__confirm-bg,
.work-submit-dialog__confirm-text {
  position: absolute;
  inset: 0;
}

.work-submit-dialog__confirm-bg {
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-dialog__confirm-text {
  display: grid;
  place-items: center;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--dialog-width) * 0.088), 40px);
  font-size: clamp(22px, 8.8cqw, 40px);
  font-weight: 900;
  line-height: 1;
}

.work-submit-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

.work-submit-confirm-dialog__panel {
  --dialog-width: clamp(310px, 68vw, 650px);
}

.work-submit-confirm-dialog__mark {
  position: absolute;
  top: 14%;
  left: 50%;
  display: block;
  width: 30%;
  height: auto;
  user-select: none;
  transform: translateX(-50%);
  -webkit-user-drag: none;
}

.work-submit-confirm-dialog__message {
  position: absolute;
  top: 36%;
  right: 12%;
  left: 12%;
  display: grid;
  gap: clamp(7px, 1.4cqw, 12px);
  margin: 0;
  color: #071962;
  font-size: clamp(16px, calc(var(--dialog-width) * 0.048), 30px);
  font-size: clamp(16px, 4.8cqw, 30px);
  font-weight: 900;
  line-height: 1.12;
  text-align: center;
  letter-spacing: 0.02em;
}

.work-submit-confirm-dialog__confirm {
  right: 30%;
  bottom: 8%;
  left: 30%;
}

.work-submit-confirm-dialog__confirm:disabled {
  cursor: default;
}

.work-submit-page--compact .work-submit-content {
    --content-width: min(calc(var(--stage-width) * 0.7), 640px);

    gap: clamp(5px, 1vw, 9px);
    padding-top: clamp(3px, 0.7vw, 7px);
}

.work-submit-page--compact .work-submit-upload {
    max-height: calc(var(--work-submit-height) * 0.27);
}

.work-submit-page--compact .work-submit-panel {
    gap: clamp(5px, 1vw, 9px);
    height: calc(var(--content-width) * 680 / 706);
    max-height: calc(var(--work-submit-height) * 0.39);
    padding-top: 5.2%;
    padding-bottom: 5.2%;
}

.work-submit-page--compact .work-submit-panel--ai {
    gap: clamp(4px, 0.8vw, 7px);
    height: calc(var(--content-width) * 760 / 706);
    max-height: calc(var(--work-submit-height) * 0.46);
    padding-top: 4.7%;
    padding-bottom: 4.7%;
}

.work-submit-page--compact .work-submit-field {
    height: calc((var(--content-width) * 0.882) * 96 / 622);
}

.work-submit-page--compact .work-submit-field--area {
    height: calc((var(--content-width) * 0.882) * 230 / 622);
}

.work-submit-page--compact .work-submit-field--prompt {
    height: calc((var(--content-width) * 0.882) * 146 / 622);
}

.work-submit-page--compact .work-submit-field__control--area {
    height: clamp(74px, 14vw, 128px);
}

.work-submit-page--compact .work-submit-field__control--prompt {
    height: clamp(44px, 8vw, 82px);
}

.work-submit-page--compact .work-submit-primary {
    width: min(92%, 620px);
    height: calc(min(var(--content-width) * 0.92, 620px) * 112 / 680);
}

.work-submit-page--compact .work-submit-return {
    width: min(92%, 620px);
    height: calc(min(var(--content-width) * 0.92, 620px) * 112 / 680);
}
</style>
