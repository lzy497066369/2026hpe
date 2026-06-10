<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import loginBgUrl from '@/assets/image/login/bg.png'
import emailInputBgUrl from '@/assets/image/login/email-Input-bg.png'
import employeeInputBgUrl from '@/assets/image/login/employeeidinputbg.png'
import loginButtonUrl from '@/assets/image/login/login-buttom.png'
import nicknameInputBgUrl from '@/assets/image/login/nicakname-Input-bg.png'
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import EntryRulesScene from '@/components/business/registration/EntryRulesScene.vue'
import DesignScreenPage from '@/components/layout/DesignScreenPage.vue'
import { contactOrganizerActions, loginActions } from '@/constants/navigationFlow'
import { useActivityStore } from '@/stores/activity'

const route = useRoute()
const router = useRouter()
const activityStore = useActivityStore()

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
const loginTarget = loginActions[0]?.to ?? '/home'

function submitLogin() {
  activityStore.login(activityStore.loginForm)
  void router.push(loginTarget)
}

function openRules() {
  void router.push('/login?dialog=rules')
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
          :style="{ backgroundImage: `url(${employeeInputBgUrl})` }"
        >
          <span class="login-form__label">员工工号</span>
          <input
            v-model="activityStore.loginForm.employeeNo"
            class="login-form__input"
            autocomplete="username"
            placeholder="请输入员工工号"
            required
          />
        </label>

        <label class="login-form__field" :style="{ backgroundImage: `url(${emailInputBgUrl})` }">
          <span class="login-form__label">邮箱</span>
          <input
            v-model="activityStore.loginForm.email"
            class="login-form__input"
            autocomplete="email"
            inputmode="email"
            placeholder="请输入邮箱"
            required
            type="email"
          />
        </label>

        <label
          class="login-form__field"
          :style="{ backgroundImage: `url(${nicknameInputBgUrl})` }"
        >
          <span class="login-form__label">昵称</span>
          <input
            v-model="activityStore.loginForm.nickname"
            class="login-form__input"
            autocomplete="nickname"
            placeholder="请输入昵称"
          />
        </label>

        <button class="login-form__rules" type="button" @click="openRules">规则</button>
        <button
          class="login-form__submit"
          type="submit"
          :style="{ backgroundImage: `url(${loginButtonUrl})` }"
          aria-label="登录"
        />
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

.login-stage__header {
  display: flex;
  align-items: flex-start;
  padding: clamp(26px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px);
}

.login-stage__logo {
  display: block;
  width: clamp(116px, 18.3vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.login-form {
  position: relative;
  z-index: 2;
  display: grid;
  align-content: center;
  justify-items: center;
  align-self: stretch;
  gap: clamp(12px, 2.35vw, 27px);
  padding: min(24dvh, 238px) clamp(24px, 8vw, 190px) min(16dvh, 150px);
}

.login-form__field {
  display: flex;
  align-items: center;
  width: min(100%, calc(var(--stage-width) * 0.7), 562px);
  aspect-ratio: 562 / 99;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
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
  padding: 0 7% 0 19%;
  color: #1d2b3f;
  font-size: clamp(16px, 2.8vw, 32px);
  font-weight: 700;
  letter-spacing: 0;
  background: transparent;
  border: 0;
  outline: 0;
}

.login-form__input::placeholder {
  color: #263247;
  opacity: 1;
}

.login-form__rules {
  min-height: clamp(30px, 5vw, 56px);
  padding: 0 clamp(18px, 4vw, 32px);
  color: #064cff;
  font-size: clamp(20px, 3.7vw, 43px);
  font-weight: 900;
  line-height: 1;
  letter-spacing: 0;
  text-shadow: 0 2px 0 rgba(255, 255, 255, 0.36);
  cursor: pointer;
  background: transparent;
  border: 0;
}

.login-form__submit {
  width: min(100%, calc(var(--stage-width) * 0.7), 525px);
  aspect-ratio: 525 / 106;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

@media (min-aspect-ratio: 3 / 4) {
  .login-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .login-form {
    gap: clamp(9px, 1.8vw, 18px);
    padding-top: min(19dvh, 136px);
    padding-bottom: min(11dvh, 80px);
  }
}
</style>
