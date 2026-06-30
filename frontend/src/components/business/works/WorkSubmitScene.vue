<script setup lang="ts">
import { computed, reactive, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import infoBgUrl from '@/assets/image/common/info-bg.png'
import infoItemBgUrl from '@/assets/image/common/info-item-bg.png'
import primaryButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import submitSuccessDialogUrl from '@/assets/image/release-work/return-buttom-bg.png'
import descriptionBgUrl from '@/assets/image/release-work/zuopinmiaoshu.png'
import promptTextBgUrl from '@/assets/image/release-work/zuopinmiaoshu-2.png'
import releaseWorkBgUrl from '@/assets/image/release-work/work-bg.png'
import releaseWorkBorderUrl from '@/assets/image/release-work/work-border-bg.png'
import { useLocalUpload } from '@/composables/useLocalUpload'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { getAppErrorMessage, showAppError } from '@/utils/message'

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

const props = defineProps<Props>()

const router = useRouter()
const activityStore = useActivityStore()
const isSubmitting = shallowRef(false)
const submittedWork = shallowRef<WorkItem | null>(null)

const form = reactive<FormState>({
  type: props.type,
  group: 'children',
  title: '',
  description: '',
  toolName: '',
  promptText: '',
})

const isAiWork = computed(() => form.type === 'ai')
const categoryLabel = computed(() => (isAiWork.value ? '智能创作' : '传统创作'))
const groupLabel = computed(() => (form.group === 'children' ? '儿童组' : '员工组'))
const upload = useLocalUpload({
  usageType: 'work_content',
  accept: ['image/*'],
  formatErrorMessage: '文件格式不符合要求，请选择图片文件。',
})
const uploadLabel = computed(() => upload.fileSummaryLabel.value)
const uploadStatusText = computed(() => {
  if (upload.status.value === 'uploading') {
    return `上传中 ${upload.progress.value}%`
  }

  if (upload.status.value === 'uploaded') {
    return '上传成功，待业务提交确认'
  }

  if (upload.status.value === 'error') {
    return upload.errorMessage.value
  }

  return '支持图片文件，文件大小 20M 以内'
})
const shouldShowUploadStatus = computed(() => upload.status.value !== 'idle')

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
    return '请先上传作品图片。'
  }

  return ''
}

async function submitWork() {
  if (isSubmitting.value) {
    return
  }

  const validationMessage = getValidationMessage()
  if (validationMessage) {
    showAppError(validationMessage)
    return
  }

  const committedFile = upload.markCommitted()
  if (!committedFile) {
    showAppError('请先上传作品图片。')
    return
  }

  isSubmitting.value = true

  try {
    submittedWork.value = await activityStore.submitWork({
      ...form,
      type: form.type,
      description: form.description,
      uploadedFile: committedFile,
    })
  } catch (error) {
    showAppError(getAppErrorMessage(error, '作品提交失败，请稍后重试。'))
  } finally {
    isSubmitting.value = false
  }
}

function goBack() {
  void router.push('/works/home')
}

function viewMyWorks() {
  void router.push('/works/mine')
}
</script>

<template>
  <main class="work-submit-page" :aria-label="isAiWork ? '上传智能创作作品' : '上传传统作品'">
    <section class="work-submit-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="work-submit-header">
        <img class="work-submit-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="work-submit-content" @submit.prevent="submitWork">
        <label
          class="work-submit-upload"
          :class="`work-submit-upload--${upload.status.value}`"
          :style="{
            backgroundImage: `url(${releaseWorkBgUrl})`,
            borderImageSource: `url(${releaseWorkBorderUrl})`,
          }"
        >
          <input
            class="work-submit-upload__input"
            type="file"
            accept="image/*"
            aria-label="上传作品文件"
            @change="upload.selectFile"
          />
          <img
            v-if="upload.previewUrl.value"
            class="work-submit-upload__preview"
            :src="upload.previewUrl.value"
            alt=""
            aria-hidden="true"
          />
          <span v-if="!upload.previewUrl.value" class="work-submit-upload__placeholder">上传作品</span>
          <span v-else-if="uploadLabel" class="work-submit-upload__text">{{ uploadLabel }}</span>
          <span v-if="shouldShowUploadStatus" class="work-submit-upload__status">
            {{ uploadStatusText }}
          </span>
          <span v-else-if="!upload.previewUrl.value" class="work-submit-upload__hint">*作品大小限制在20M 以内</span>
        </label>

        <section
          class="work-submit-panel"
          :style="{ backgroundImage: `url(${infoBgUrl})` }"
          aria-label="作品信息"
        >
          <label class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品标题</span>
            <input v-model="form.title" class="work-submit-field__control" placeholder="请输入" />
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
              <option value="ai">智能创作</option>
            </select>
          </label>

          <label v-if="isAiWork" class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">创作工具</span>
            <input v-model="form.toolName" class="work-submit-field__control" placeholder="请输入" />
          </label>

          <label
            v-if="isAiWork"
            class="work-submit-field work-submit-field--prompt"
            :style="{ backgroundImage: `url(${promptTextBgUrl})` }"
          >
            <span class="work-submit-field__label">提示词</span>
            <textarea
              v-model="form.promptText"
              class="work-submit-field__control work-submit-field__control--prompt"
              placeholder="请输入"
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
              placeholder="请输入"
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
          aria-label="返回才艺大赛首页"
          :style="{ backgroundImage: `url(${returnButtonUrl})` }"
          @click="goBack"
        >
          返回
        </button>
      </form>

      <div
        v-if="submittedWork"
        class="work-submit-dialog"
        role="dialog"
        aria-modal="true"
        aria-label="作品提交成功"
      >
        <div class="work-submit-dialog__backdrop" aria-hidden="true" />
        <button class="work-submit-dialog__confirm" type="button" aria-label="提交成功，确定" @click="viewMyWorks">
          <img :src="submitSuccessDialogUrl" alt="" aria-hidden="true" />
        </button>
      </div>
    </section>
  </main>
</template>

<style scoped>
.work-submit-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #159bff 56%, #004fc8 100%);
}

.work-submit-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.work-submit-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(30px, 5.4vw, 51px) 0;
}

.work-submit-header__logo {
  display: block;
  width: clamp(116px, 23.2vw, 218px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-content {
  --content-width: min(calc(var(--stage-width) * 0.75), 704px);

  position: relative;
  z-index: 2;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: clamp(9px, 1.65vw, 15px);
  width: min(var(--content-width), calc(100vw - 42px));
  margin: 0 auto;
  padding: clamp(6px, 1.4vw, 14px) 0 clamp(18px, 3vw, 30px);
}

.work-submit-upload {
  position: relative;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 100%;
  height: calc(var(--content-width) * 484 / 712);
  max-height: 29dvh;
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
  text-shadow:
    0 2px 0 #15338d,
    0 0 8px rgba(83, 248, 255, 0.75);
  transform: translate(-50%, -50%);
}

.work-submit-upload__input {
  position: absolute;
  inset: 0;
  z-index: 3;
  width: 100%;
  height: 100%;
  padding: 0;
  cursor: pointer;
  opacity: 0;
}

.work-submit-upload__text {
  position: relative;
  z-index: 2;
  max-width: 70%;
  overflow: hidden;
  color: #ffffff;
  font-size: clamp(18px, calc(var(--content-width) * 0.06), 48px);
  font-weight: 900;
  line-height: 1.15;
  text-align: center;
  text-overflow: ellipsis;
  white-space: nowrap;
  text-shadow:
    0 3px 0 #1235b0,
    0 0 10px rgba(80, 245, 255, 0.55);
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

.work-submit-upload__status {
  position: relative;
  z-index: 2;
  display: block;
  max-width: 72%;
  color: #ffffff;
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  text-shadow:
    0 2px 0 #1235b0,
    0 0 10px rgba(80, 245, 255, 0.55);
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
  text-shadow:
    0 2px 0 #15338d,
    0 0 8px rgba(83, 248, 255, 0.62);
}

.work-submit-upload--error .work-submit-upload__status {
  color: #ffeb3b;
}

.work-submit-panel {
  display: grid;
  align-content: start;
  flex: 0 0 auto;
  gap: clamp(9px, 1.8vw, 16px);
  width: 100%;
  height: calc(var(--content-width) * 708 / 706);
  max-height: 43dvh;
  box-sizing: border-box;
  padding: 6.1% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-panel--ai {
  gap: clamp(5px, 1vw, 9px);
  height: calc(var(--content-width) * 800 / 706);
  max-height: 48dvh;
  padding-top: 5.2%;
  padding-bottom: 5.2%;
}

.work-submit-field {
  position: relative;
  display: grid;
  grid-template-columns: 28% minmax(0, 1fr);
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
  font-size: clamp(15px, calc(var(--content-width) * 0.052), 36px);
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
  font-size: clamp(24px, calc(var(--content-width) * 0.078), 55px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    3px 0 0 #0b0500,
    -3px 0 0 #0b0500,
    0 3px 0 #0b0500,
    0 -3px 0 #0b0500,
    2px 2px 0 #0b0500,
    -2px 2px 0 #0b0500,
    2px -2px 0 #0b0500,
    -2px -2px 0 #0b0500;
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
  font-size: clamp(24px, calc(var(--content-width) * 0.078), 55px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    3px 0 0 #0b0500,
    -3px 0 0 #0b0500,
    0 3px 0 #0b0500,
    0 -3px 0 #0b0500,
    2px 2px 0 #0b0500,
    -2px 2px 0 #0b0500,
    2px -2px 0 #0b0500,
    -2px -2px 0 #0b0500;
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

.work-submit-dialog__backdrop {
  position: absolute;
  inset: 0;
  background: rgba(0, 20, 74, 0.64);
}

.work-submit-dialog__confirm {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.82), 617px);
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  filter: drop-shadow(0 clamp(12px, 4vw, 34px) clamp(20px, 6vw, 56px) rgba(0, 31, 118, 0.42));
}

.work-submit-dialog__confirm img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-submit-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

@media (min-aspect-ratio: 3 / 4) {
  .work-submit-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 760px) {
  .work-submit-content {
    --content-width: min(calc(var(--stage-width) * 0.7), 640px);

    gap: clamp(5px, 1vw, 9px);
    padding-top: clamp(3px, 0.7vw, 7px);
  }

  .work-submit-upload {
    max-height: 27dvh;
  }

  .work-submit-panel {
    gap: clamp(5px, 1vw, 9px);
    height: calc(var(--content-width) * 680 / 706);
    max-height: 39dvh;
    padding-top: 5.2%;
    padding-bottom: 5.2%;
  }

  .work-submit-panel--ai {
    gap: clamp(4px, 0.8vw, 7px);
    height: calc(var(--content-width) * 760 / 706);
    max-height: 46dvh;
    padding-top: 4.7%;
    padding-bottom: 4.7%;
  }

  .work-submit-field {
    height: calc((var(--content-width) * 0.882) * 96 / 622);
  }

  .work-submit-field--area {
    height: calc((var(--content-width) * 0.882) * 230 / 622);
  }

  .work-submit-field--prompt {
    height: calc((var(--content-width) * 0.882) * 146 / 622);
  }

  .work-submit-field__control--area {
    height: clamp(74px, 14vw, 128px);
  }

  .work-submit-field__control--prompt {
    height: clamp(44px, 8vw, 82px);
  }

  .work-submit-primary {
    width: min(92%, 620px);
    height: calc(min(var(--content-width) * 0.92, 620px) * 112 / 680);
  }

  .work-submit-return {
    width: min(92%, 620px);
    height: calc(min(var(--content-width) * 0.92, 620px) * 112 / 680);
  }
}
</style>
