<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import contactDialogButtonUrl from '@/assets/image/common/buttom-bg.png'
import contactDialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import ruleActionButtonUrl from '@/assets/image/common/buttom-bg-5.png'
import confirmButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import ruleBgUrl from '@/assets/image/common/login_bg.png'
import ruleFullContentUrl from '@/assets/image/rule/rule-wanzheng.png'
import ruleInfoBgLoggedInUrl from '@/assets/image/rule/rule-info-bg-2.png'
import ruleInfoBgUrl from '@/assets/image/rule/rule-info-bg.png'
import ruleTitleUrl from '@/assets/image/rule/rule-title.png'
import { computed, nextTick, shallowRef, useTemplateRef } from 'vue'
import { useRouter } from 'vue-router'

import { useAuthStore } from '@/stores/auth'

interface Props {
  confirmTo?: string
  declareTo?: string
}

const props = withDefaults(defineProps<Props>(), {
  confirmTo: '/login',
  declareTo: '/registration/more-available?from=rules',
})

const router = useRouter()
const authStore = useAuthStore()
const accepted = shallowRef(false)
const hasReadToEnd = shallowRef(false)
const showContactDialog = shallowRef(false)
const rulesContent = useTemplateRef<HTMLDivElement>('rulesContent')
const requiresReadAgreement = computed(() => authStore.isLoggedIn)
const ruleInfoBg = computed(() => (requiresReadAgreement.value ? ruleInfoBgLoggedInUrl : ruleInfoBgUrl))

const ruleAccessibilityText = [
  '一、活动主题',
  '二、活动时间',
  '6月26日9:00-7月9日17:00',
  '7月10日9:00开启',
  '7月10日17:00',
  '三、报名条件',
  '四、才艺大赛',
  '五、游戏挑战',
  '六、个人中心',
  '7月10日9:00',
  '2027年7月31日',
  '7月10日17:00',
]

function go(to: string) {
  void router.push(to)
}

function confirmRules() {
  if (!requiresReadAgreement.value) {
    go('/login')
    return
  }

  if (!hasReadToEnd.value || !accepted.value) {
    return
  }

  go(props.confirmTo)
}

function openContactDialog() {
  showContactDialog.value = true
}

function closeContactDialog() {
  showContactDialog.value = false
}

function updateRuleScrollProgress() {
  const el = rulesContent.value
  if (!el) {
    return
  }

  hasReadToEnd.value = el.scrollTop + el.clientHeight >= el.scrollHeight - 4
}

function handleAgreeClick(event: MouseEvent) {
  if (hasReadToEnd.value) {
    return
  }

  event.preventDefault()
  void nextTick(updateRuleScrollProgress)
}
</script>

<template>
  <main class="entry-rules-page" aria-label="活动规则">
    <section class="entry-rules-stage" :style="{ backgroundImage: `url(${ruleBgUrl})` }">
      <header class="entry-rules-stage__header">
        <img class="entry-rules-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form
        class="entry-rules-card"
        :class="{ 'entry-rules-card--logged-in': requiresReadAgreement }"
        @submit.prevent="confirmRules"
      >
        <div class="entry-rules-card__title" :style="{ backgroundImage: `url(${ruleTitleUrl})` }"></div>

        <div
          class="entry-rules-card__popup"
          :class="{ 'entry-rules-card__popup--logged-in': requiresReadAgreement }"
          :style="{ backgroundImage: `url(${ruleInfoBg})` }"
        >
          <div ref="rulesContent" class="entry-rules-card__rules" @scroll="updateRuleScrollProgress">
            <img
              class="entry-rules-card__rules-image"
              :src="ruleFullContentUrl"
              alt="活动规则完整内容"
              @load="updateRuleScrollProgress"
            />
            <div class="sr-only">
              <p v-for="text in ruleAccessibilityText" :key="text">{{ text }}</p>
            </div>
          </div>

          <label
            v-if="requiresReadAgreement"
            class="entry-rules-card__agree"
            :class="{ 'entry-rules-card__agree--locked': !hasReadToEnd }"
            @click="handleAgreeClick"
          >
            <input
              v-model="accepted"
              class="entry-rules-card__checkbox"
              type="checkbox"
              required
              :disabled="!hasReadToEnd"
            />
            <span class="entry-rules-card__checkbox-box" aria-hidden="true"></span>
            <span class="entry-rules-card__agree-text">
              {{ hasReadToEnd ? '我已知晓活动规则' : '请滑动阅读完整规则' }}
            </span>
          </label>
        </div>

        <button
          class="entry-rules-card__confirm"
          type="submit"
          :style="{ backgroundImage: `url(${confirmButtonUrl})` }"
          aria-label="确认"
        >
          确认
        </button>

        <div v-if="authStore.isLoggedIn" class="entry-rules-card__actions">
          <button
            class="entry-rules-card__minor-button"
            type="button"
            :style="{ backgroundImage: `url(${ruleActionButtonUrl})` }"
            aria-label="联系项目组"
            @click="openContactDialog"
          >
            联系项目组
          </button>

          <button
            class="entry-rules-card__minor-button"
            type="button"
            :style="{ backgroundImage: `url(${ruleActionButtonUrl})` }"
            aria-label="申请更多报名名额"
            @click="go(declareTo)"
          >
            申请更多报名名额
          </button>
        </div>
      </form>

      <div v-if="showContactDialog" class="contact-dialog" role="dialog" aria-modal="true" aria-label="项目组邮箱">
        <div class="contact-dialog__backdrop" @click="closeContactDialog"></div>

        <section class="contact-dialog__panel" :style="{ backgroundImage: `url(${contactDialogBgUrl})` }">
          <div class="contact-dialog__content">
            <h2 class="contact-dialog__title">项目组邮箱</h2>
            <p class="contact-dialog__email">hpechina.employeecommunications@hpe.com</p>
          </div>
          <button
            class="contact-dialog__button"
            type="button"
            :style="{ backgroundImage: `url(${contactDialogButtonUrl})` }"
            aria-label="确定"
            @click="closeContactDialog"
          >
            确定
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.entry-rules-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #006bff 0%, #54baff 56%, #72c8ff 100%);
}

.entry-rules-stage {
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

.entry-rules-stage__header {
  display: flex;
  align-items: flex-start;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px);
}

.entry-rules-stage__logo {
  display: block;
  width: clamp(116px, 18.3vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.entry-rules-card {
  position: relative;
  z-index: 2;
  display: grid;
  align-content: start;
  justify-items: center;
  align-self: stretch;
  padding: 0 clamp(24px, 8vw, 150px) min(4dvh, 46px);
  transform: translateY(clamp(-22px, -2.2dvh, -10px));
}

.entry-rules-card--logged-in {
  padding-right: clamp(24px, 8vw, 150px);
  padding-left: clamp(24px, 8vw, 150px);
  transform: translateY(clamp(-22px, -2.2dvh, -10px));
}

.entry-rules-card__title {
  position: relative;
  z-index: 2;
  width: min(calc(var(--stage-width) * 0.44), 413px);
  aspect-ratio: 413 / 162;
  margin-bottom: clamp(-48px, -5vw, -26px);
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.entry-rules-card--logged-in .entry-rules-card__title {
  width: min(calc(var(--stage-width) * 0.44), 413px);
  margin-bottom: clamp(-48px, -5vw, -26px);
}

.entry-rules-card__popup {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.69), 649px);
  aspect-ratio: 649 / 1099;
  margin-top: clamp(6px, 1vw, 14px);
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.entry-rules-card--logged-in .entry-rules-card__popup {
  width: min(calc(var(--stage-width) * 0.69), 649px);
  margin-top: clamp(6px, 1vw, 14px);
}

.entry-rules-card__popup--logged-in .entry-rules-card__rules {
  top: 12.2%;
  right: 9%;
  bottom: 16.5%;
  left: 9%;
}

.entry-rules-card__popup--logged-in .entry-rules-card__agree {
  bottom: 7%;
}

.entry-rules-card__agree {
  position: absolute;
  right: 10%;
  bottom: 4.2%;
  left: 10%;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: clamp(10px, 2vw, 18px);
  color: #064cff;
  font-size: clamp(17px, 3.2vw, 31px);
  font-weight: 900;
  line-height: 1.2;
  cursor: pointer;
}

.entry-rules-card__rules {
  position: absolute;
  top: 12.5%;
  right: 9%;
  bottom: 10.5%;
  left: 9%;
  padding: 0;
  overflow-y: auto;
  color: #102a75;
  scrollbar-color: #0b6dff rgba(7, 77, 192, 0.12);
  scrollbar-width: thin;
}

.entry-rules-card__rules-image {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  white-space: nowrap;
  border: 0;
  clip: rect(0, 0, 0, 0);
}

.entry-rules-card__agree--locked {
  cursor: not-allowed;
  opacity: 0.76;
}

.entry-rules-card__checkbox {
  position: absolute;
  width: 1px;
  height: 1px;
  opacity: 0;
}

.entry-rules-card__checkbox-box {
  width: clamp(18px, 3.8vw, 30px);
  aspect-ratio: 1;
  background: #ffffff;
  border: clamp(2px, 0.35vw, 3px) solid #064cff;
  border-radius: clamp(4px, 0.8vw, 8px);
}

.entry-rules-card__checkbox:checked + .entry-rules-card__checkbox-box {
  position: relative;
}

.entry-rules-card__checkbox:checked + .entry-rules-card__checkbox-box::after {
  position: absolute;
  top: 43%;
  left: 50%;
  width: 58%;
  height: 30%;
  border-bottom: clamp(3px, 0.55vw, 5px) solid #064cff;
  border-left: clamp(3px, 0.55vw, 5px) solid #064cff;
  content: '';
  transform: translate(-50%, -50%) rotate(-45deg);
  transform-origin: center;
}

.entry-rules-card__confirm {
  width: min(calc(var(--stage-width) * 0.72), 680px);
  aspect-ratio: 680 / 120;
  margin-top: clamp(18px, 3.4vw, 32px);
  padding: 0;
  color: #ffffff;
  cursor: pointer;
  font-size: clamp(25px, 5vw, 48px);
  font-weight: 900;
  line-height: 1;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 3px 0 #05070d,
    2px 0 0 #05070d,
    -2px 0 0 #05070d,
    0 -2px 0 #05070d;
}

.entry-rules-card--logged-in .entry-rules-card__confirm {
  width: min(calc(var(--stage-width) * 0.72), 680px);
  margin-top: clamp(10px, 2.4vw, 22px);
}

.entry-rules-card__actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(14px, 3vw, 30px);
  width: min(calc(var(--stage-width) * 0.75), 570px);
  margin-top: clamp(14px, 2.8vw, 26px);
}

.entry-rules-card__minor-button {
  display: grid;
  place-items: center;
  min-height: clamp(50px, 10vw, 100px);
  padding: 0;
  color: #ffffff;
  font-size: clamp(16px, 3.2vw, 30px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 3px 0 #05070d,
    2px 0 0 #05070d,
    -2px 0 0 #05070d,
    0 -2px 0 #05070d;
}

.contact-dialog {
  position: absolute;
  inset: 0;
  z-index: 10;
  display: grid;
  place-items: center;
}

.contact-dialog__backdrop {
  position: absolute;
  inset: 0;
  background: rgba(0, 16, 55, 0.62);
}

.contact-dialog__panel {
  position: relative;
  z-index: 1;
  display: grid;
  justify-items: center;
  align-content: start;
  width: min(calc(var(--stage-width) * 0.70), 649px);
  aspect-ratio: 649 / 653;
  padding: 15.5% 11% 25%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.contact-dialog__content {
  display: grid;
  align-content: center;
  justify-items: center;
  width: 100%;
  text-align: center;
}

.contact-dialog__title {
  margin: 0 0 clamp(14px, 2.8vw, 26px);
  color: #071962;
  font-size: clamp(19px, 3.7vw, 34px);
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: 0;
}

.contact-dialog__email {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(17px, 3.45vw, 32px);
  font-weight: 900;
  line-height: 1.12;
  letter-spacing: 0;
  overflow-wrap: anywhere;
}

.contact-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 10.5%;
  display: grid;
  place-items: center;
  width: min(58%, 330px);
  aspect-ratio: 390 / 120;
  margin: 0;
  padding: 0;
  color: #ffffff;
  font-size: clamp(24px, 5.2vw, 46px);
  font-weight: 900;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 3px 0 #05070d,
    2px 0 0 #05070d,
    -2px 0 0 #05070d,
    0 -2px 0 #05070d;
  transform: translateX(-50%);
}

@media (min-aspect-ratio: 3 / 4) {
  .entry-rules-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .entry-rules-card {
    padding-bottom: min(2dvh, 18px);
    transform: translateY(-14px);
  }
}
</style>
