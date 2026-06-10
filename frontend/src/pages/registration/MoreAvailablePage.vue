<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import ruleBgUrl from '@/assets/image/rule/bg.png'
import approvedDialogUrl from '@/assets/image/more-available/approved-pop-up.png'
import checkStatusButtonUrl from '@/assets/image/more-available/check-status-buttom.png'
import submitButtonUrl from '@/assets/image/common/submit-buttom.png'
import emailInputBgUrl from '@/assets/image/more-available/email-input-bg.png'
import employeeInputBgUrl from '@/assets/image/more-available/employeeid-input-bg.png'
import materialOneUrl from '@/assets/image/more-available/material1.png'
import materialTwoUrl from '@/assets/image/more-available/material2.png'
import returnButtonUrl from '@/assets/image/more-available/return-buttom.png'
import submitSuccessDialogUrl from '@/assets/image/more-available/submit-success-pop-up.png'
import underReviewDialogUrl from '@/assets/image/more-available/underreview-pop-up.png'
import uploadMaterialsBgUrl from '@/assets/image/more-available/upload-materials-bg.png'
import { computed, shallowRef, useTemplateRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import { useActivityStore } from '@/stores/activity'

type DialogType = 'submit-success' | 'under-review' | 'approved'
type MaterialSlot = 'one' | 'two'

const router = useRouter()
const route = useRoute()
const activityStore = useActivityStore()
const activeDialog = shallowRef<DialogType | null>(null)
const materialOneFile = shallowRef<File | null>(null)
const materialTwoFile = shallowRef<File | null>(null)
const uploadError = shallowRef('')
const materialOneInput = useTemplateRef<HTMLInputElement>('materialOneInput')
const materialTwoInput = useTemplateRef<HTMLInputElement>('materialTwoInput')

const materialOneFileName = computed(() => materialOneFile.value?.name ?? '')
const materialTwoFileName = computed(() => materialTwoFile.value?.name ?? '')
const materialFileName = computed(() =>
  [materialOneFileName.value, materialTwoFileName.value].filter(Boolean).join('、'),
)

const dialogImage = computed(() => {
  if (activeDialog.value === 'submit-success') {
    return submitSuccessDialogUrl
  }

  if (activeDialog.value === 'approved') {
    return approvedDialogUrl
  }

  return underReviewDialogUrl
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

function submitMaterials() {
  if (!materialOneFile.value || !materialTwoFile.value) {
    uploadError.value = '请先上传材料1和材料2'
    return
  }

  activityStore.submitRegistration({
    childrenCount: activityStore.registrationForm.childrenCount,
    materialFileName: materialFileName.value,
  })
  activeDialog.value = 'submit-success'
}

function checkStatus() {
  activeDialog.value =
    route.query.status === 'approved' || activityStore.registrationStatus === 'approved'
      ? 'approved'
      : 'under-review'
}

function goBack() {
  if (route.query.from === 'rules') {
    void router.replace('/login?dialog=rules')
    return
  }

  const previousPath = window.history.state?.back
  if (typeof previousPath === 'string' && previousPath.includes('dialog=rules')) {
    void router.back()
    return
  }

  void router.replace('/login?dialog=rules')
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
  const input = event.target as HTMLInputElement
  const file = input.files?.[0] ?? null

  if (slot === 'one') {
    materialOneFile.value = file
  } else {
    materialTwoFile.value = file
  }

  if (materialOneFile.value && materialTwoFile.value) {
    uploadError.value = ''
  }
}
</script>

<template>
  <main class="more-available-page" aria-label="申请更多报名名额">
    <section class="more-available-stage" :style="{ backgroundImage: `url(${ruleBgUrl})` }">
      <header class="more-available-stage__header">
        <img class="more-available-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="more-available-form" @submit.prevent="submitMaterials">
        <section class="more-available-form__panel" aria-label="上传材料">
          <img
            class="more-available-form__panel-image"
            :src="uploadMaterialsBgUrl"
            alt=""
            aria-hidden="true"
          />

          <div class="more-available-form__materials">
            <button
              class="more-available-form__material"
              :class="{ 'more-available-form__material--filled': materialOneFileName }"
              type="button"
              aria-label="上传材料1"
              @click="openMaterialPicker('one')"
            >
              <img :src="materialOneUrl" alt="" aria-hidden="true" />
              <span v-if="materialOneFileName" class="more-available-form__material-file">
                {{ materialOneFileName }}
              </span>
            </button>

            <button
              class="more-available-form__material"
              :class="{ 'more-available-form__material--filled': materialTwoFileName }"
              type="button"
              aria-label="上传材料2"
              @click="openMaterialPicker('two')"
            >
              <img :src="materialTwoUrl" alt="" aria-hidden="true" />
              <span v-if="materialTwoFileName" class="more-available-form__material-file">
                {{ materialTwoFileName }}
              </span>
            </button>
          </div>

          <input
            ref="materialOneInput"
            class="more-available-form__file-input"
            type="file"
            accept="image/*,.pdf,.doc,.docx,.xls,.xlsx"
            @change="handleMaterialChange('one', $event)"
          />
          <input
            ref="materialTwoInput"
            class="more-available-form__file-input"
            type="file"
            accept="image/*,.pdf,.doc,.docx,.xls,.xlsx"
            @change="handleMaterialChange('two', $event)"
          />
          <p v-if="uploadError" class="more-available-form__upload-error" role="alert">
            {{ uploadError }}
          </p>
        </section>

        <label
          class="more-available-form__field"
          :style="{ backgroundImage: `url(${employeeInputBgUrl})` }"
        >
          <span class="more-available-form__label">员工号</span>
          <input
            v-model="activityStore.loginForm.employeeNo"
            class="more-available-form__input"
            autocomplete="username"
            placeholder="请输入员工号"
            required
          />
        </label>

        <label
          class="more-available-form__field"
          :style="{ backgroundImage: `url(${emailInputBgUrl})` }"
        >
          <span class="more-available-form__label">邮箱</span>
          <input
            v-model="activityStore.loginForm.email"
            class="more-available-form__input"
            autocomplete="email"
            inputmode="email"
            placeholder="请输入邮箱"
            required
            type="email"
          />
        </label>

        <button
          class="more-available-form__submit"
          type="submit"
          :style="{ backgroundImage: `url(${submitButtonUrl})` }"
          aria-label="提交材料"
        >
          提交材料
        </button>

        <button
          class="more-available-form__plain-button"
          type="button"
          :style="{ backgroundImage: `url(${checkStatusButtonUrl})` }"
          aria-label="查询审核状态"
          @click="checkStatus"
        />

        <button
          class="more-available-form__plain-button"
          type="button"
          :style="{ backgroundImage: `url(${returnButtonUrl})` }"
          aria-label="返回"
          @click="goBack"
        />
      </form>

      <div
        v-if="activeDialog"
        class="more-available-dialog"
        role="dialog"
        aria-modal="true"
        :aria-label="dialogLabel"
      >
        <button class="more-available-dialog__backdrop" type="button" aria-label="关闭弹框" @click="closeDialog" />

        <section class="more-available-dialog__panel">
          <img class="more-available-dialog__image" :src="dialogImage" alt="" aria-hidden="true" />
          <button class="more-available-dialog__confirm" type="button" :aria-label="`确定${dialogLabel}`" @click="closeDialog" />
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.more-available-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #54baff 56%, #72c8ff 100%);
}

.more-available-stage {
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

.more-available-stage__header {
  display: flex;
  align-items: flex-start;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px);
}

.more-available-stage__logo {
  display: block;
  width: clamp(116px, 18.3vw, 172px);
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
  gap: clamp(9px, 1.9vw, 18px);
  padding: 0 clamp(24px, 7vw, 148px) clamp(18px, 3vw, 36px);
}

.more-available-form__panel {
  position: relative;
  width: min(calc(var(--stage-width) * 0.69), 645px);
}

.more-available-form__panel-image,
.more-available-form__material img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-form__materials {
  position: absolute;
  top: 35%;
  right: 8.6%;
  left: 8.6%;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8%;
}

.more-available-form__material {
  position: relative;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.more-available-form__material--filled {
  filter: drop-shadow(0 0 clamp(4px, 1vw, 10px) rgba(255, 255, 255, 0.9));
}

.more-available-form__material-file {
  position: absolute;
  right: 10%;
  bottom: 8%;
  left: 10%;
  display: block;
  padding: 0.22em 0.45em;
  overflow: hidden;
  color: #064cff;
  font-size: clamp(11px, 2.2vw, 20px);
  font-weight: 900;
  line-height: 1.2;
  text-overflow: ellipsis;
  white-space: nowrap;
  background: rgba(255, 255, 255, 0.86);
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
  position: absolute;
  right: 9%;
  bottom: 6%;
  left: 9%;
  margin: 0;
  color: #ff2d2d;
  font-size: clamp(13px, 2.6vw, 24px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
  text-shadow: 0 2px 0 #ffffff;
}

.more-available-form__field {
  display: flex;
  align-items: center;
  width: min(calc(var(--stage-width) * 0.6), 564px);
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
  padding: 0 8% 0 18%;
  color: #1d2b3f;
  font-size: clamp(17px, 3vw, 30px);
  font-weight: 700;
  letter-spacing: 0;
  background: transparent;
  border: 0;
  outline: 0;
}

.more-available-form__input::placeholder {
  color: #6a7286;
  opacity: 1;
}

.more-available-form__submit,
.more-available-form__plain-button {
  width: min(calc(var(--stage-width) * 0.59), 559px);
  padding: 0;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.more-available-form__submit {
  aspect-ratio: 559 / 111;
  color: #08216f;
  font-size: clamp(24px, 4.8vw, 44px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    0 2px 0 rgba(255, 255, 255, 0.72),
    0 0 8px rgba(255, 255, 255, 0.6);
}

.more-available-form__plain-button {
  aspect-ratio: 549 / 99;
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
  width: min(calc(var(--stage-width) * 0.75), 638px);
}

.more-available-dialog__image {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.more-available-dialog__confirm {
  position: absolute;
  right: 18%;
  bottom: 7%;
  left: 18%;
  height: 18%;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

@media (min-aspect-ratio: 3 / 4) {
  .more-available-stage {
    --stage-width: min(calc(100dvh * 941 / 1670), 941px);
  }
}

@media (max-height: 720px) {
  .more-available-form {
    gap: clamp(7px, 1.5vw, 12px);
  }

  .more-available-form__panel {
    width: min(calc(var(--stage-width) * 0.62), 645px);
  }
}
</style>
