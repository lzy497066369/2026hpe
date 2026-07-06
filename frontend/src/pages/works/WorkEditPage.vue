<script setup lang="ts">
import { computed, onMounted, reactive, shallowRef, useTemplateRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import infoPanelUrl from '@/assets/image/common/info-bg.png'
import infoItemUrl from '@/assets/image/common/info-item-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import editButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import releaseWorkBgUrl from '@/assets/image/release-work/work-bg.png'
import releaseWorkBorderUrl from '@/assets/image/release-work/work-border-bg.png'
import descriptionBgUrl from '@/assets/image/release-work/zuopinmiaoshu.png'
import promptTextBgUrl from '@/assets/image/release-work/zuopinmiaoshu-2.png'
import WorkAudioTurntable from '@/components/business/works/WorkAudioTurntable.vue'
import WorkEditDialog from '@/components/business/works/WorkEditDialog.vue'
import WorkVideoPreview from '@/components/business/works/WorkVideoPreview.vue'
import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useStableViewport } from '@/composables/useStableViewport'
import { limitWorkText, WORK_FIELD_LIMITS } from '@/constants/workFormLimits'
import { useActivityStore } from '@/stores/activity'
import type { WorkItem, WorkType } from '@/types/work'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'
import { resolveWorkMedia } from '@/utils/workMedia'

const route = useRoute()
const router = useRouter()
const activityStore = useActivityStore()
const isLoading = shallowRef(false)
const isSaving = shallowRef(false)
const errorMessage = shallowRef('')
const showEditDialog = shallowRef(true)
const imageLoadFailed = shallowRef(false)
const pageRef = useTemplateRef<HTMLElement>('page')
const { isCompactHeight, isWideAspect, viewportStyle } = useStableViewport()

useStableInputFocus(pageRef)

const form = reactive({
  title: '',
  description: '',
  toolName: '',
  promptText: '',
})

const workId = computed(() => String(route.params.workId || ''))
const routeType = computed(() => String(route.params.workType || 'traditional') as WorkType)
const currentWork = computed(() => activityStore.selectedWork)
const isAiWork = computed(() => (currentWork.value?.type ?? routeType.value) === 'ai')
const categoryLabel = computed(() => (isAiWork.value ? 'AI 创作' : '传统创作'))
const groupLabel = computed(() => (currentWork.value?.group === 'employee' ? '员工组' : '儿童组'))
const currentWorkMedia = computed(() => resolveWorkMedia(currentWork.value ?? {}))
const shouldShowWorkMedia = computed(() => Boolean(currentWorkMedia.value?.displayUrl) && !imageLoadFailed.value)
const isVideoWork = computed(() => currentWorkMedia.value?.kind === 'video')
const isAudioWork = computed(() => currentWorkMedia.value?.kind === 'audio')
const titlePlaceholder = computed(() => `请输入作品标题（${WORK_FIELD_LIMITS.title} 字符内）`)
const toolNamePlaceholder = computed(() => `请输入创作工具（${WORK_FIELD_LIMITS.toolName} 字符内）`)
const promptTextPlaceholder = computed(() => `请输入作品生成提示词\n（${WORK_FIELD_LIMITS.promptText} 字符内）`)
const descriptionPlaceholder = computed(() => `请输入作品描述（${WORK_FIELD_LIMITS.description} 字符内）`)

onMounted(() => {
  void loadWork()
})

async function loadWork() {
  if (!workId.value) {
    errorMessage.value = '作品信息不存在'
    return
  }

  isLoading.value = true
  errorMessage.value = ''

  try {
    const work = await activityStore.loadWorkDetail(workId.value)
    fillForm(work)
    imageLoadFailed.value = false
  } catch (error) {
    errorMessage.value = getAppErrorMessage(error, '作品信息加载失败，请稍后重试')
    showAppError(errorMessage.value)
  } finally {
    isLoading.value = false
  }
}

function fillForm(work: WorkItem) {
  form.title = work.title
  form.description = work.description
  form.toolName = work.toolName ?? ''
  form.promptText = work.promptText ?? ''
}

async function saveWork() {
  if (!workId.value) {
    return
  }

  isSaving.value = true
  errorMessage.value = ''

  try {
    await activityStore.updateMyWork({
      workId: workId.value,
      title: limitWorkText(form.title, WORK_FIELD_LIMITS.title),
      description: limitWorkText(form.description, WORK_FIELD_LIMITS.description),
      toolName: limitWorkText(form.toolName, WORK_FIELD_LIMITS.toolName),
      promptText: limitWorkText(form.promptText, WORK_FIELD_LIMITS.promptText),
    })
    showAppSuccess('作品信息已保存')
    void router.push('/works/mine')
  } catch (error) {
    showAppError(getAppErrorMessage(error, '作品信息保存失败，请稍后重试'))
  } finally {
    isSaving.value = false
  }
}

function goBack() {
  navigateBack(router)
}

function closeEditDialog() {
  showEditDialog.value = false
}

function markImageFailed() {
  imageLoadFailed.value = true
}
</script>

<template>
  <main
    ref="page"
    class="work-edit-page"
    :class="{ 'work-edit-page--compact': isCompactHeight, 'work-edit-page--wide': isWideAspect }"
    aria-label="编辑作品信息"
    :style="{ ...viewportStyle, backgroundImage: `url(${bgUrl})` }"
  >
    <section class="work-edit-stage">
      <header class="work-edit-header">
        <img class="work-edit-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="work-edit-content" @submit.prevent="saveWork">
        <p v-if="isLoading" class="work-edit-state">作品加载中...</p>

        <template v-else>
          <figure
            class="work-edit-cover"
            :style="{
              backgroundImage: `url(${releaseWorkBgUrl})`,
              borderImageSource: `url(${releaseWorkBorderUrl})`,
            }"
          >
            <span class="work-edit-cover__viewport">
              <img
                v-if="shouldShowWorkMedia && !isVideoWork && !isAudioWork"
                class="work-edit-cover__image"
                :src="currentWorkMedia?.displayUrl"
                :alt="form.title || '作品'"
                @error="markImageFailed"
              />
              <WorkVideoPreview
                v-else-if="shouldShowWorkMedia && isVideoWork"
                class="work-edit-cover__image"
                :src="currentWorkMedia?.displayUrl ?? ''"
                :poster="currentWorkMedia?.posterUrl"
                label="作品视频"
              />
              <WorkAudioTurntable
                v-else-if="shouldShowWorkMedia && isAudioWork"
                class="work-edit-cover__audio"
                :src="currentWorkMedia?.displayUrl ?? ''"
              />
              <span v-else class="work-edit-cover__empty">暂无作品</span>
            </span>
          </figure>

          <section
            class="work-edit-panel"
            :class="{ 'work-edit-panel--ai': isAiWork }"
            :style="{ backgroundImage: `url(${infoPanelUrl})` }"
            aria-label="编辑作品信息"
          >
          <label class="work-edit-field" :style="{ backgroundImage: `url(${infoItemUrl})` }">
            <span>作品标题</span>
            <input
              v-model="form.title"
              required
              :placeholder="titlePlaceholder"
              :maxlength="WORK_FIELD_LIMITS.title"
            />
          </label>

          <div class="work-edit-field" :style="{ backgroundImage: `url(${infoItemUrl})` }">
            <span>作品分组</span>
            <strong>{{ groupLabel }}</strong>
          </div>

          <div class="work-edit-field" :style="{ backgroundImage: `url(${infoItemUrl})` }">
            <span>作品分类</span>
            <strong>{{ categoryLabel }}</strong>
          </div>

          <label v-if="isAiWork" class="work-edit-field" :style="{ backgroundImage: `url(${infoItemUrl})` }">
            <span>创作工具</span>
            <input v-model="form.toolName" :placeholder="toolNamePlaceholder" :maxlength="WORK_FIELD_LIMITS.toolName" />
          </label>

          <label
            class="work-edit-field work-edit-field--large"
            :style="{ backgroundImage: `url(${isAiWork ? promptTextBgUrl : descriptionBgUrl})` }"
          >
            <span>作品描述</span>
            <textarea
              v-if="isAiWork"
              v-model="form.promptText"
              :placeholder="promptTextPlaceholder"
              :maxlength="WORK_FIELD_LIMITS.promptText"
            />
            <textarea
              v-else
              v-model="form.description"
              :placeholder="descriptionPlaceholder"
              :maxlength="WORK_FIELD_LIMITS.description"
            />
          </label>
          </section>
        </template>

        <p v-if="errorMessage" class="work-edit-state work-edit-state--error" role="alert">{{ errorMessage }}</p>

        <div class="work-edit-actions">
          <button
            class="work-edit-actions__submit"
            type="submit"
            :aria-label="isSaving ? '保存中' : '保存作品信息'"
            :disabled="isLoading || isSaving"
            :style="{ backgroundImage: `url(${editButtonUrl})` }"
          >
            {{ isSaving ? '保存中' : '保存修改' }}
          </button>
          <button
            class="work-edit-actions__return"
            type="button"
            aria-label="返回"
            :style="{ backgroundImage: `url(${returnButtonUrl})` }"
            @click="goBack"
          >
            返回
          </button>
        </div>
      </form>

      <WorkEditDialog :open="showEditDialog" @confirm="closeEditDialog" />
    </section>
  </main>
</template>

<style scoped>
.work-edit-page {
  --work-edit-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--work-edit-height);
  overflow: hidden;
  overscroll-behavior: none;
  touch-action: manipulation;
  background: linear-gradient(180deg, #006bff 0%, #159bff 56%, #004fc8 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-edit-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);
  --content-width: min(calc(var(--stage-width) * 0.7), 659px);

  display: grid;
  grid-template-rows: auto minmax(0, 1fr);
  width: var(--stage-width);
  height: var(--work-edit-height);
  margin: 0 auto;
  overflow: hidden;
}

.work-edit-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.work-edit-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.work-edit-content {
  position: relative;
  z-index: 2;
  display: grid;
  align-content: start;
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

.work-edit-panel {
  display: grid;
  align-content: start;
  gap: clamp(9px, 1.8vw, 16px);
  width: 100%;
  box-sizing: border-box;
  height: calc(var(--content-width) * 708 / 706);
  max-height: calc(var(--work-edit-height) * 0.43);
  padding: 6.1% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-edit-panel--ai {
  gap: clamp(6px, calc(var(--content-width) * 0.018), 12px);
  padding-top: 4.8%;
  padding-bottom: 4.8%;
}

.work-edit-cover {
  position: relative;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 100%;
  height: calc(var(--content-width) * 484 / 712);
  max-height: calc(var(--work-edit-height) * 0.29);
  overflow: hidden;
  box-sizing: border-box;
  margin: 0;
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

.work-edit-cover__viewport {
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  overflow: hidden;
  background: rgba(255, 255, 255, 0.36);
  border-radius: clamp(8px, 1.6vw, 16px);
}

.work-edit-cover__image {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: center;
  user-select: none;
  -webkit-user-drag: none;
}

.work-edit-cover__audio {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
}

.work-edit-cover__empty {
  color: #1265ff;
  font-size: clamp(22px, calc(var(--content-width) * 0.064), 42px);
  font-weight: 900;
}

.work-edit-field {
  display: grid;
  grid-template-columns: 31% minmax(0, 1fr);
  align-items: center;
  height: calc((var(--content-width) * 0.882) * 102 / 622);
  box-sizing: border-box;
  padding: 0 6%;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-edit-field--large {
  align-items: start;
  height: calc((var(--content-width) * 0.882) * 261 / 622);
  padding-top: 5.3%;
}

.work-edit-panel--ai .work-edit-field {
  height: calc((var(--content-width) * 0.882) * 88 / 622);
}

.work-edit-panel--ai .work-edit-field--large {
  height: calc((var(--content-width) * 0.882) * 164 / 622);
  padding-top: 4.6%;
}

.work-edit-field span,
.work-edit-field strong,
.work-edit-field input,
.work-edit-field textarea {
  min-width: 0;
  color: #071962;
  font-size: clamp(13px, calc(var(--content-width) * 0.032), 36px);
  font-weight: 900;
  line-height: 1.18;
}

.work-edit-field strong,
.work-edit-field input,
.work-edit-field textarea {
  color: #1265ff;
}

.work-edit-field input,
.work-edit-field textarea {
  width: 100%;
  box-sizing: border-box;
  padding: 0;
  background: transparent;
  border: 0;
  outline: 0;
}

.work-edit-actions__return:focus-visible,
.work-edit-actions__submit:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.work-edit-field textarea {
  height: clamp(92px, 18vw, 174px);
  resize: none;
}

.work-edit-panel--ai .work-edit-field textarea {
  height: clamp(58px, calc(var(--content-width) * 0.17), 108px);
}

.work-edit-panel--ai .work-edit-field textarea::placeholder {
  white-space: pre-line;
}

.work-edit-field input::placeholder,
.work-edit-field textarea::placeholder {
  color: rgba(18, 101, 255, 0.56);
  opacity: 1;
}

.work-edit-actions {
  display: grid;
  grid-template-columns: 1fr;
  gap: clamp(9px, 1.65vw, 15px);
  align-items: center;
  width: 100%;
  justify-self: center;
  padding-top: clamp(2px, 0.6vw, 8px);
}

.work-edit-actions__return,
.work-edit-actions__submit {
  position: relative;
  display: grid;
  place-items: center;
  width: min(96.6%, 680px);
  height: calc(min(var(--content-width) * 0.966, 680px) * 120 / 680);
  justify-self: center;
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
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.work-edit-actions__submit:disabled {
  cursor: not-allowed;
  filter: grayscale(0.55);
  opacity: 0.68;
}

.work-edit-actions__return:active,
.work-edit-actions__submit:active {
  transform: translateY(2px) scale(0.99);
}

.work-edit-actions__return:hover,
.work-edit-actions__submit:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.work-edit-state {
  padding: clamp(38px, 7vw, 70px) clamp(22px, 4vw, 40px);
  margin: 0;
  color: #071962;
  font-size: clamp(24px, calc(var(--content-width) * 0.071), 48px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  background: rgba(255, 247, 217, 0.94);
  border: 4px solid #071962;
  border-radius: 18px;
  box-shadow: 0 8px 0 #071962;
}

.work-edit-state--error {
  color: #b31616;
}

.work-edit-page--compact .work-edit-stage {
    --content-width: min(calc(var(--stage-width) * 0.7), 640px);
}

.work-edit-page--compact .work-edit-content {
    gap: clamp(5px, 1vw, 9px);
    padding-top: clamp(3px, 0.7vw, 7px);
}

.work-edit-page--compact .work-edit-cover {
    max-height: calc(var(--work-edit-height) * 0.27);
}

.work-edit-page--compact .work-edit-panel {
    gap: clamp(5px, 1vw, 9px);
    height: calc(var(--content-width) * 680 / 706);
    max-height: calc(var(--work-edit-height) * 0.39);
    padding-top: 5.2%;
    padding-bottom: 5.2%;
}

.work-edit-page--compact .work-edit-field {
    height: calc((var(--content-width) * 0.882) * 96 / 622);
}

.work-edit-page--compact .work-edit-field--large {
    height: calc((var(--content-width) * 0.882) * 230 / 622);
}

.work-edit-page--compact .work-edit-field textarea {
    height: clamp(74px, 14vw, 128px);
}

.work-edit-page--compact .work-edit-panel--ai {
    gap: clamp(4px, calc(var(--content-width) * 0.014), 8px);
}

.work-edit-page--compact .work-edit-panel--ai .work-edit-field {
    height: calc((var(--content-width) * 0.882) * 82 / 622);
}

.work-edit-page--compact .work-edit-panel--ai .work-edit-field--large {
    height: calc((var(--content-width) * 0.882) * 156 / 622);
}

.work-edit-page--compact .work-edit-panel--ai .work-edit-field textarea {
    height: clamp(52px, calc(var(--content-width) * 0.15), 94px);
}

.work-edit-page--compact .work-edit-actions {
    padding-top: 0;
}
</style>
