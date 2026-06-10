<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import confirmButtonUrl from '@/assets/image/common/submit-buttom.png'
import ruleBgUrl from '@/assets/image/rule/bg.png'
import declareButtonUrl from '@/assets/image/rule/declare-bottom.png'
import contactConfirmButtonUrl from '@/assets/image/rule/projectteam-pop-up-bottom.png'
import contactDialogBgUrl from '@/assets/image/rule/projectteam-pop-up.png'
import projectTeamButtonUrl from '@/assets/image/rule/projectteam-bottom.png'
import rulePopupUrl from '@/assets/image/rule/rule-pop-up.png'
import { shallowRef } from 'vue'
import { useRouter } from 'vue-router'

interface Props {
  confirmTo?: string
  declareTo?: string
}

const props = withDefaults(defineProps<Props>(), {
  confirmTo: '/login',
  declareTo: '/registration/more-available?from=rules',
})

const router = useRouter()
const accepted = shallowRef(false)
const showContactDialog = shallowRef(false)

function go(to: string) {
  void router.push(to)
}

function confirmRules() {
  if (!accepted.value) {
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
</script>

<template>
  <main class="entry-rules-page" aria-label="活动规则">
    <section class="entry-rules-stage" :style="{ backgroundImage: `url(${ruleBgUrl})` }">
      <header class="entry-rules-stage__header">
        <img class="entry-rules-stage__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="entry-rules-card" @submit.prevent="confirmRules">
        <div class="entry-rules-card__popup">
          <img class="entry-rules-card__popup-image" :src="rulePopupUrl" alt="" aria-hidden="true" />
          <label class="entry-rules-card__agree">
            <input v-model="accepted" class="entry-rules-card__checkbox" type="checkbox" required />
            <span class="entry-rules-card__checkbox-box" aria-hidden="true"></span>
            <span class="entry-rules-card__agree-text">我已知晓活动规则</span>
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

        <div class="entry-rules-card__actions">
          <button
            class="entry-rules-card__minor-button"
            type="button"
            aria-label="联系项目组"
            @click="openContactDialog"
          >
            <img :src="projectTeamButtonUrl" alt="" aria-hidden="true" />
          </button>

          <button
            class="entry-rules-card__minor-button"
            type="button"
            aria-label="申请更多报名名额"
            @click="go(declareTo)"
          >
            <img :src="declareButtonUrl" alt="" aria-hidden="true" />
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

          <button class="contact-dialog__button" type="button" aria-label="确定" @click="closeContactDialog">
            <img :src="contactConfirmButtonUrl" alt="" aria-hidden="true" />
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
  padding: min(1dvh, 52px) clamp(26px, 8vw, 150px) min(5dvh, 52px);
}

.entry-rules-card__popup {
  position: relative;
  width: min(calc(var(--stage-width) * 0.75), 628px);
}

.entry-rules-card__popup-image {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.entry-rules-card__agree {
  position: absolute;
  right: 10%;
  bottom: 7%;
  left: 10%;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: clamp(12px, 2.4vw, 22px);
  color: #064cff;
  font-size: clamp(19px, 3.6vw, 34px);
  font-weight: 900;
  line-height: 1.2;
  cursor: pointer;
}

.entry-rules-card__checkbox {
  position: absolute;
  width: 1px;
  height: 1px;
  opacity: 0;
}

.entry-rules-card__checkbox-box {
  width: clamp(34px, 6.1vw, 58px);
  aspect-ratio: 1;
  background: #ffffff;
  border: clamp(3px, 0.45vw, 4px) solid #064cff;
  border-radius: clamp(5px, 1vw, 10px);
}

.entry-rules-card__checkbox:checked + .entry-rules-card__checkbox-box {
  background:
    linear-gradient(135deg, transparent 45%, #064cff 46% 57%, transparent 58%),
    linear-gradient(45deg, transparent 46%, #064cff 47% 58%, transparent 59%),
    #ffffff;
}

.entry-rules-card__confirm {
  width: min(calc(var(--stage-width) * 0.75), 569px);
  aspect-ratio: 636 / 130;
  margin-top: clamp(18px, 3.3vw, 32px);
  padding: 0;
  color: #08216f;
  cursor: pointer;
  font-size: clamp(28px, 5.3vw, 50px);
  font-weight: 900;
  line-height: 1;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    0 2px 0 rgba(255, 255, 255, 0.72),
    0 0 8px rgba(255, 255, 255, 0.6);
}

.entry-rules-card__minor-button img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.entry-rules-card__actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(14px, 3vw, 30px);
  width: min(calc(var(--stage-width) * 0.75), 570px);
  margin-top: clamp(14px, 2.8vw, 26px);
}

.entry-rules-card__minor-button {
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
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
  width: min(calc(var(--stage-width) * 0.75), 638px);
  aspect-ratio: 638 / 602;
  padding: 19% 10% 8%;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.contact-dialog__content {
  display: grid;
  align-content: center;
  justify-items: center;
  width: 100%;
  min-height: 48%;
  text-align: center;
}

.contact-dialog__title {
  margin: 0 0 clamp(14px, 3vw, 28px);
  color: #05070d;
  font-size: clamp(24px, 5vw, 45px);
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: 0;
}

.contact-dialog__email {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(18px, 4vw, 38px);
  font-weight: 900;
  line-height: 1.25;
  letter-spacing: 0;
  overflow-wrap: anywhere;
}

.contact-dialog__button {
  align-self: end;
  width: min(74%, 364px);
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
}

.contact-dialog__button img {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

@media (min-aspect-ratio: 3 / 4) {
  .entry-rules-stage {
    --stage-width: min(calc(100dvh * 941 / 1670), 941px);
  }
}

@media (max-height: 720px) {
  .entry-rules-card {
    padding-top: min(1dvh, 10px);
    padding-bottom: min(2dvh, 18px);
  }
}
</style>
