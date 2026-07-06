<script setup lang="ts">
import buttonBgUrl from '@/assets/image/common/buttom-bg.png'
import fieldBgUrl from '@/assets/image/common/info-item-bg.png'
import loginBgUrl from '@/assets/image/common/login_bg.png'
import emailIconUrl from '@/assets/image/icon/email.png'
import employeeIconUrl from '@/assets/image/icon/id.png'
import titleUrl from '@/assets/image/login/title.png'
import nicknameIconUrl from '@/assets/image/icon/nickname.png'
import ruleIconUrl from '@/assets/image/icon/rule.png'
import logoUrl from '@/assets/image/logo.png'
import { computed, shallowRef, useTemplateRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import EntryRulesScene from '@/components/business/registration/EntryRulesScene.vue'
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { contactOrganizerActions, loginActions } from '@/constants/navigationFlow'
import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useStableViewport } from '@/composables/useStableViewport'
import { login as loginRequest } from '@/services/modules/auth'
import { useActivityStore } from '@/stores/activity'
import { useAuthStore } from '@/stores/auth'
import { resolveAuthRedirect } from '@/utils/authRedirect'
import { getAppErrorMessage, showAppError } from '@/utils/message'

const NICKNAME_MAX_LENGTH = 10

const route = useRoute()
const router = useRouter()
const activityStore = useActivityStore()
const authStore = useAuthStore()
const isSubmitting = shallowRef(false)
const isComposingNickname = shallowRef(false)
const loginPageRef = useTemplateRef<HTMLElement>('loginPage')
const { viewportStyle } = useStableViewport()
const { resetInputZoom } = useStableInputFocus(loginPageRef)

const dialogImage = computed(() => {
  if (route.query.dialog === 'contact') {
    return 'contact-organizer.png'
  }

  return 'login.png'
})

const dialogActions = computed(() => {
  if (route.query.dialog === 'contact') {
    return contactOrganizerActions
  }

  return loginActions
})

const isRulesMode = computed(() => route.query.dialog === 'rules')
const isContactMode = computed(() => route.query.dialog === 'contact')
const loginTarget = computed(() => {
  const redirect = Array.isArray(route.query.redirect) ? route.query.redirect[0] : route.query.redirect
  return resolveAuthRedirect(redirect, loginActions[0]?.to ?? '/home')
})

const rulesTarget = computed(() => ({
  path: '/rules',
  query: {
    redirect: loginTarget.value,
  },
}))

async function submitLogin() {
  resetInputZoom()

  const employeeNo = activityStore.loginForm.employeeNo.trim()
  const email = activityStore.loginForm.email.trim()
  const nickname = limitNickname(activityStore.loginForm.nickname).trim()
  activityStore.loginForm.nickname = nickname

  isSubmitting.value = true

  try {
    const response = await loginRequest({
      employeeNo,
      email,
      nickname,
    })

    authStore.setSession(response.data.token, response.data.user)
    activityStore.login({
      employeeNo: response.data.user.employeeNo || employeeNo,
      email,
      nickname: response.data.user.nickname || nickname,
    })
    resetInputZoom()
    await router.replace(rulesTarget.value)
  } catch (error) {
    showAppError(getAppErrorMessage(error, '登录失败，请稍后重试'))
  } finally {
    isSubmitting.value = false
  }
}

function openRules() {
  void router.push('/login?dialog=rules')
}

function handleNicknameInput(event: Event) {
  if (isComposingNickname.value || (event instanceof InputEvent && event.isComposing)) {
    return
  }

  const input = event.target as HTMLInputElement
  const nickname = limitNickname(input.value)
  input.value = nickname
  activityStore.loginForm.nickname = nickname
}

function handleNicknameCompositionStart() {
  isComposingNickname.value = true
}

function handleNicknameCompositionEnd(event: CompositionEvent) {
  isComposingNickname.value = false
  handleNicknameInput(event)
}

function limitNickname(value: string) {
  return Array.from(value).slice(0, NICKNAME_MAX_LENGTH).join('')
}

</script>

<template>
  <EntryRulesScene v-if="isRulesMode" confirm-to="/login" />

  <DesignScreenPage
    v-else-if="isContactMode"
    title="登录页"
    :image="dialogImage"
    :actions="dialogActions"
  />

  <template v-else>
    <main ref="loginPage" class="login-page" aria-label="登录页" :style="viewportStyle">
    <div class="login-page__background" aria-hidden="true">
      <div class="login-page__background-stage" :style="{ backgroundImage: `url(${loginBgUrl})` }" />
    </div>

    <section class="login-stage">
      <header class="login-stage__header">
        <img class="login-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <div class="login-auth-stack">
        <img class="login-stage__title" :src="titleUrl" alt="HPE 2026 活动登录" />

        <form id="login-form" class="login-form" @submit.prevent="submitLogin">
          <label
            class="login-form__field"
            :style="{ backgroundImage: `url(${fieldBgUrl})` }"
          >
            <img class="login-form__icon" :src="employeeIconUrl" alt="" aria-hidden="true" />
            <span class="login-form__label">员工工号</span>
            <input
              v-model="activityStore.loginForm.employeeNo"
              class="login-form__input"
              autocomplete="username"
              name="employeeNo"
              placeholder="请输入员工工号"
              required
            />
          </label>

          <label
            class="login-form__field"
            :style="{ backgroundImage: `url(${fieldBgUrl})` }"
          >
            <img class="login-form__icon" :src="emailIconUrl" alt="" aria-hidden="true" />
            <span class="login-form__label">邮箱</span>
            <input
              v-model="activityStore.loginForm.email"
              class="login-form__input"
              autocomplete="email"
              inputmode="email"
              name="email"
              placeholder="请输入邮箱"
              required
              type="email"
            />
          </label>

          <label
            class="login-form__field"
            :style="{ backgroundImage: `url(${fieldBgUrl})` }"
          >
            <img class="login-form__icon" :src="nicknameIconUrl" alt="" aria-hidden="true" />
            <span class="login-form__label">昵称</span>
            <input
              v-model="activityStore.loginForm.nickname"
              class="login-form__input"
              autocomplete="nickname"
              name="nickname"
              placeholder="请输入昵称（10 字符内）"
              @compositionend="handleNicknameCompositionEnd"
              @compositionstart="handleNicknameCompositionStart"
              @input="handleNicknameInput"
            />
          </label>

          <button class="login-form__rules" type="button" @click="openRules">
            <img class="login-form__rules-icon" :src="ruleIconUrl" alt="" aria-hidden="true" />
            <span>规则</span>
          </button>
          <button
            class="login-form__submit"
            type="submit"
            :style="{ backgroundImage: `url(${buttonBgUrl})` }"
            aria-label="登录"
            :disabled="isSubmitting"
          >
            <span class="login-form__submit-text">{{ isSubmitting ? '登录中' : '登 录' }}</span>
          </button>
        </form>
      </div>
    </section>
    </main>
  </template>
</template>

<style scoped>
.login-page {
  --login-stage-height: var(--stable-viewport-height, 100dvh);
  --login-stage-width: min(var(--stable-viewport-width, 100vw), 941px);

  position: fixed;
  inset: 0;
  display: grid;
  justify-items: center;
  width: var(--stable-viewport-width, 100vw);
  height: var(--login-stage-height);
  overflow: hidden;
  overscroll-behavior: none;
  touch-action: manipulation;
  background:
    linear-gradient(180deg, #006bff 0%, #50b8ff 56%, #7bcaff 100%);
}

.login-page__background {
  position: fixed;
  inset: 0;
  z-index: 0;
  display: grid;
  justify-items: center;
  width: var(--stable-viewport-width, 100vw);
  height: var(--login-stage-height);
  overflow: hidden;
  pointer-events: none;
}

.login-page__background-stage {
  position: relative;
  width: var(--stable-viewport-width, 100vw);
  height: var(--login-stage-height);
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.login-stage {
  --stage-width: var(--login-stage-width);

  position: relative;
  z-index: 1;
  width: var(--stage-width);
  height: var(--login-stage-height);
  margin: 0 auto;
  overflow: hidden;
}

.login-stage__header {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: flex-start;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px);
}

.login-stage__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.login-auth-stack {
  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  width: 100%;
  transition: transform 180ms ease;
}

.login-auth-stack:focus-within {
  transform: translateY(clamp(-70px, -8vh, -34px));
}

.login-stage__title {
  z-index: 2;
  display: block;
  width: min(calc(var(--stage-width) * 0.55), 620px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.login-form {
  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  width: min(calc(var(--stage-width) * 0.7), 548px);
  gap: clamp(13px, 2.4vw, 23px);
  margin-top: 3vh;
}

.login-form__field {
  position: relative;
  display: flex;
  align-items: center;
  width: 100%;
  aspect-ratio: 562 / 99;
  padding: 0;
  text-align: left;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  cursor: text;
  filter: drop-shadow(0 4px 0 rgba(4, 54, 145, 0.08));
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.login-form__field:focus-within {
  filter:
    brightness(1.08)
    saturate(1.12)
    drop-shadow(0 0 12px rgba(255, 255, 255, 0.86))
    drop-shadow(0 9px 12px rgba(0, 92, 255, 0.24));
  transform: translateY(-2px) scale(1.018);
}

.login-form__icon {
  position: absolute;
  left: 5.4%;
  width: clamp(24px, 4.2vw, 40px);
  height: clamp(24px, 4.2vw, 40px);
  object-fit: contain;
  user-select: none;
  transition:
    filter 180ms ease,
    transform 180ms ease;
  -webkit-user-drag: none;
}

.login-form__field:focus-within .login-form__icon {
  filter: brightness(1.12) drop-shadow(0 0 6px rgba(255, 255, 255, 0.72));
  transform: scale(1.08);
}

.login-form__label {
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

.login-form__input {
  width: 100%;
  height: 100%;
  padding: 0 7% 0 18.4%;
  color: #1d2b3f;
  font-size: clamp(16px, calc(var(--stage-width) * 0.03), 28px);
  font-weight: 700;
  letter-spacing: 0;
  background: transparent;
  border: 0;
  caret-color: #064cff;
  outline: 0;
}

.login-form__input:focus {
  color: #063a9e;
}

.login-form__rules:focus-visible,
.login-form__submit:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.login-form__input::placeholder {
  color: #242b36;
  opacity: 1;
}

.login-form__rules {
  display: inline-flex;
  gap: clamp(8px, 1.6vw, 15px);
  align-items: center;
  justify-content: center;
  min-height: clamp(28px, 4.6vw, 43px);
  padding: 0 clamp(10px, 2vw, 19px);
  color: #064cff;
  font-size: clamp(21px, calc(var(--stage-width) * 0.041), 39px);
  font-weight: 900;
  line-height: 1;
  letter-spacing: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.login-form__rules-icon {
  width: clamp(22px, 3.9vw, 37px);
  height: clamp(22px, 3.9vw, 37px);
  object-fit: contain;
  user-select: none;
  -webkit-user-drag: none;
}

.login-form__submit {
  position: relative;
  display: grid;
  place-items: center;
  width: 100%;
  aspect-ratio: 525 / 106;
  color: #ffffff;
  font-size: clamp(30px, calc(var(--stage-width) * 0.058), 55px);
  font-weight: 900;
  letter-spacing: 0.08em;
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

.login-form__submit-text {
  position: absolute;
  top: 50%;
  left: 50%;
  display: block;
  transform: translate(-50%, -55%);
  line-height: 1;
  white-space: nowrap;
}

.login-form__submit:disabled {
  cursor: progress;
  opacity: 0.8;
}

.login-form__submit:active {
  transform: translateY(2px) scale(0.99);
}

.login-form__submit:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.22));
}

</style>
