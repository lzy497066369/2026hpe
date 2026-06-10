<script setup lang="ts">
import { computed, reactive } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import infoBgUrl from '@/assets/image/common/info-bg.png'
import infoItemBgUrl from '@/assets/image/common/info-item-bg.png'
import infoItemLargeBgUrl from '@/assets/image/common/info-item-bg2.png'
import primaryButtonUrl from '@/assets/image/common/submit-buttom.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/return-buttom.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkGroup, WorkType } from '@/types/work'

interface Props {
  type: WorkType
  successTo: string
}

interface FormState {
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName: string
  promptText: string
  fileName: string
}

const props = defineProps<Props>()

const router = useRouter()
const activityStore = useActivityStore()

const form = reactive<FormState>({
  type: props.type,
  group: 'children',
  title: '',
  description: '',
  toolName: '',
  promptText: '',
  fileName: '',
})

const isAiWork = computed(() => props.type === 'ai')
const categoryLabel = computed(() => (isAiWork.value ? 'AI创作' : '传统创作'))
const uploadLabel = computed(() => form.fileName.trim())

function submitWork() {
  activityStore.submitWork({
    ...form,
    type: props.type,
    description: isAiWork.value ? form.promptText : form.description,
  })
  void router.push(props.successTo)
}

function goBack() {
  void router.push('/works/home')
}
</script>

<template>
  <main class="work-submit-page" :aria-label="isAiWork ? '上传AI作品' : '上传传统作品'">
    <section class="work-submit-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="work-submit-header">
        <img class="work-submit-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="work-submit-content" @submit.prevent="submitWork">
        <label class="work-submit-upload">
          <input
            v-model="form.fileName"
            class="work-submit-upload__input"
            aria-label="上传作品文件名"
            placeholder="上传作品文件名"
          />
          <span v-if="uploadLabel" class="work-submit-upload__text">{{ uploadLabel }}</span>
        </label>

        <section
          class="work-submit-panel"
          :class="{ 'work-submit-panel--ai': isAiWork }"
          :style="{ backgroundImage: `url(${infoBgUrl})` }"
          aria-label="作品信息"
        >
          <label class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品标题</span>
            <input v-model="form.title" class="work-submit-field__control" placeholder="请输入作品标题" required />
          </label>

          <label class="work-submit-field work-submit-field--select" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品分组</span>
            <span class="work-submit-field__value">{{ form.group === 'children' ? '儿童组' : '员工组' }}</span>
            <select v-model="form.group" class="work-submit-field__native" aria-label="作品分组">
              <option value="children">儿童组</option>
              <option value="employee">员工组</option>
            </select>
          </label>

          <label class="work-submit-field work-submit-field--select" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">作品分类</span>
            <span class="work-submit-field__value">{{ categoryLabel }}</span>
            <select class="work-submit-field__native" aria-label="作品分类" disabled>
              <option>{{ categoryLabel }}</option>
            </select>
          </label>

          <label v-if="isAiWork" class="work-submit-field" :style="{ backgroundImage: `url(${infoItemBgUrl})` }">
            <span class="work-submit-field__label">创作工具</span>
            <input v-model="form.toolName" class="work-submit-field__control" placeholder="请输入创作工具" />
          </label>

          <label class="work-submit-field work-submit-field--area" :style="{ backgroundImage: `url(${infoItemLargeBgUrl})` }">
            <span class="work-submit-field__label">{{ isAiWork ? '提示词' : '作品描述' }}</span>
            <textarea
              v-if="isAiWork"
              v-model="form.promptText"
              class="work-submit-field__control work-submit-field__control--area"
              placeholder="请输入作品提示词"
            />
            <textarea
              v-else
              v-model="form.description"
              class="work-submit-field__control work-submit-field__control--area"
              placeholder="请输入作品描述"
            />
          </label>
        </section>

        <button
          class="work-submit-primary"
          type="submit"
          :style="{ backgroundImage: `url(${primaryButtonUrl})` }"
        >
          提交作品
        </button>

        <button class="work-submit-return" type="button" aria-label="返回才艺大赛首页" @click="goBack">
          <img :src="returnButtonUrl" alt="" aria-hidden="true" />
        </button>
      </form>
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
  gap: clamp(10px, 1.8vw, 17px);
  width: var(--content-width);
  margin: 0 auto;
  padding: clamp(8px, 1.7vw, 16px) 0 clamp(20px, 3.6vw, 34px);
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
  background:
    linear-gradient(135deg, rgba(0, 240, 255, 0.16) 0 2px, transparent 2px 18px),
    repeating-linear-gradient(90deg, rgba(65, 120, 255, 0.08) 0 12px, transparent 12px 24px),
    repeating-linear-gradient(0deg, rgba(65, 120, 255, 0.08) 0 12px, transparent 12px 24px),
    linear-gradient(180deg, #0034b8 0%, #002587 100%);
  border: clamp(4px, 0.85vw, 8px) solid #7ecbff;
  border-radius: clamp(12px, 2.4vw, 22px);
  box-shadow:
    inset 0 0 0 clamp(3px, 0.7vw, 6px) #1135c4,
    inset 0 0 0 clamp(6px, 1.2vw, 11px) rgba(255, 255, 255, 0.82),
    inset 0 0 clamp(34px, 6vw, 58px) rgba(0, 206, 255, 0.22),
    0 clamp(3px, 0.7vw, 6px) 0 #1231a8;
}

.work-submit-upload::before {
  position: absolute;
  inset: clamp(16px, 3vw, 28px);
  pointer-events: none;
  content: "";
  background:
    linear-gradient(#22f0ff, #22f0ff) left top / clamp(22px, 4.4vw, 42px) clamp(5px, 0.9vw, 8px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) left top / clamp(5px, 0.9vw, 8px) clamp(22px, 4.4vw, 42px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) right top / clamp(22px, 4.4vw, 42px) clamp(5px, 0.9vw, 8px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) right top / clamp(5px, 0.9vw, 8px) clamp(22px, 4.4vw, 42px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) left bottom / clamp(22px, 4.4vw, 42px) clamp(5px, 0.9vw, 8px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) left bottom / clamp(5px, 0.9vw, 8px) clamp(22px, 4.4vw, 42px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) right bottom / clamp(22px, 4.4vw, 42px) clamp(5px, 0.9vw, 8px) no-repeat,
    linear-gradient(#22f0ff, #22f0ff) right bottom / clamp(5px, 0.9vw, 8px) clamp(22px, 4.4vw, 42px) no-repeat;
}

.work-submit-upload__input {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  padding: 0;
  cursor: text;
  opacity: 0;
}

.work-submit-upload__text {
  max-width: 70%;
  overflow: hidden;
  color: #ffffff;
  font-size: clamp(24px, 5.2vw, 48px);
  font-weight: 900;
  line-height: 1.15;
  text-align: center;
  text-overflow: ellipsis;
  white-space: nowrap;
  text-shadow:
    0 3px 0 #1235b0,
    0 0 10px rgba(80, 245, 255, 0.55);
}

.work-submit-panel {
  display: grid;
  align-content: start;
  flex: 0 0 auto;
  gap: clamp(10px, 2vw, 18px);
  width: 100%;
  height: calc(var(--content-width) * 708 / 706);
  max-height: 43dvh;
  box-sizing: border-box;
  padding: 6.4% 5.9%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-panel--ai {
  gap: clamp(7px, 1.35vw, 13px);
  padding-top: 5.3%;
  padding-bottom: 5.3%;
}

.work-submit-field {
  position: relative;
  display: grid;
  grid-template-columns: 31% minmax(0, 1fr);
  align-items: center;
  width: 100%;
  height: calc((var(--content-width) * 0.882) * 102 / 622);
  box-sizing: border-box;
  padding: 0 6%;
  color: #09176f;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.work-submit-field--area {
  align-items: start;
  height: calc((var(--content-width) * 0.882) * 164 / 622);
  padding-top: 4.6%;
}

.work-submit-field__label,
.work-submit-field__value,
.work-submit-field__control {
  color: #071962;
  font-size: clamp(18px, 3.8vw, 36px);
  font-weight: 900;
  line-height: 1.18;
}

.work-submit-field__label {
  white-space: nowrap;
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
  color: rgba(18, 101, 255, 0.62);
  opacity: 1;
}

.work-submit-field__control--area {
  height: clamp(54px, 11vw, 104px);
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
  transform: translateY(-35%);
}

.work-submit-field__native {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  cursor: pointer;
  opacity: 0;
}

.work-submit-primary {
  flex: 0 0 auto;
  width: min(96%, 636px);
  height: calc(min(var(--content-width) * 0.96, 636px) * 130 / 636);
  padding: 0;
  color: #3c2100;
  font-size: clamp(28px, 5.2vw, 50px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 2px 0 rgba(255, 255, 255, 0.7),
    0 0 8px rgba(255, 255, 255, 0.45);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.work-submit-return {
  flex: 0 0 auto;
  width: min(88%, 529px);
  padding: 0;
  cursor: pointer;
  background: transparent;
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

.work-submit-return img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

@media (min-aspect-ratio: 3 / 4) {
  .work-submit-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 760px) {
  .work-submit-content {
    --content-width: min(calc(var(--stage-width) * 0.72), 660px);

    gap: clamp(7px, 1.35vw, 13px);
    padding-top: clamp(5px, 1.2vw, 12px);
  }

  .work-submit-panel {
    gap: clamp(7px, 1.35vw, 12px);
    padding-top: 5%;
    padding-bottom: 5%;
  }
}
</style>
