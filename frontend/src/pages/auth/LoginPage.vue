<script setup lang="ts">
import buttonBgUrl from '@/assets/image/common/buttom-bg.png'
import fieldBgUrl from '@/assets/image/common/info-item-bg.png'
import loginBgUrl from '@/assets/image/common/login_bg.png'
import emailIconUrl from '@/assets/image/icon/email.png'
import employeeIconUrl from '@/assets/image/icon/id.png'
import nicknameIconUrl from '@/assets/image/icon/nickname.png'
import ruleIconUrl from '@/assets/image/icon/rule.png'
import logoUrl from '@/assets/image/logo.png'
import { computed, shallowRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import EntryRulesScene from '@/components/business/registration/EntryRulesScene.vue'
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { contactOrganizerActions, loginActions } from '@/constants/navigationFlow'
import { login as loginRequest } from '@/services/modules/auth'
import { useActivityStore } from '@/stores/activity'
import { useAuthStore } from '@/stores/auth'
import { getAppErrorMessage, showAppError } from '@/utils/message'

const route = useRoute()
const router = useRouter()
const activityStore = useActivityStore()
const authStore = useAuthStore()
const isSubmitting = shallowRef(false)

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
  if (isSafeRedirectPath(redirect)) {
    return redirect
  }

  return loginActions[0]?.to ?? '/home'
})

const rulesTarget = computed(() => ({
  path: '/rules',
  query: {
    redirect: loginTarget.value,
  },
}))

async function submitLogin() {
  const employeeNo = activityStore.loginForm.employeeNo.trim()
  const email = activityStore.loginForm.email.trim()
  const nickname = activityStore.loginForm.nickname.trim()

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

function isSafeRedirectPath(path: unknown): path is string {
  return typeof path === 'string' && path.startsWith('/') && !path.startsWith('//') && path !== '/login' && path !== '/rules'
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

  <main v-else class="login-page" aria-label="登录页">
    <section class="login-stage" :style="{ backgroundImage: `url(${loginBgUrl})` }">
      <header class="login-stage__header">
        <img class="login-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="login-form" @submit.prevent="submitLogin">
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

        <label class="login-form__field" :style="{ backgroundImage: `url(${fieldBgUrl})` }">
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
            placeholder="请输入昵称"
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
    </section>
  </main>
</template>

<style scoped>
.login-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #50b8ff 56%, #7bcaff 100%);
}

.login-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.login-stage__header {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: flex-start;
  padding: clamp(27px, 5.4vw, 51px) clamp(34px, 5.4vw, 51px);
}

.login-stage__logo {
  display: block;
  width: clamp(100px, 20.8vw, 196px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.login-form {
  position: absolute;
  top: min(43.3dvh, calc(var(--stage-width) * 0.77));
  left: 50%;
  z-index: 2;
  display: grid;
  justify-items: center;
  width: min(calc(var(--stage-width) * 0.7), 548px);
  gap: clamp(13px, 2.4vw, 23px);
  transform: translateX(-50%);
}

.login-form__field {
  position: relative;
  display: flex;
  align-items: center;
  width: 100%;
  aspect-ratio: 562 / 99;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.login-form__icon {
  position: absolute;
  left: 5.4%;
  width: clamp(24px, 4.2vw, 40px);
  height: clamp(24px, 4.2vw, 40px);
  object-fit: contain;
  user-select: none;
  -webkit-user-drag: none;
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
  font-size: clamp(16px, 3vw, 28px);
  font-weight: 700;
  letter-spacing: 0;
  background: transparent;
  border: 0;
  outline: 0;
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
  font-size: clamp(21px, 4.1vw, 39px);
  font-weight: 900;
  line-height: 1;
  letter-spacing: 0;
  text-shadow: 0 2px 0 rgba(255, 255, 255, 0.36);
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
  font-size: clamp(30px, 5.8vw, 55px);
  font-weight: 900;
  letter-spacing: 0.08em;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 4px 0 #000000,
    -2px 0 0 #000000,
    2px 0 0 #000000,
    0 -2px 0 #000000;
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

@media (min-aspect-ratio: 3 / 4) {
  .login-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .login-form {
    top: 41.2dvh;
    gap: clamp(8px, 1.5vw, 14px);
    width: min(calc(var(--stage-width) * 0.7), 518px);
  }
}
</style>
