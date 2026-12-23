<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import buttonBgUrl from '@/assets/image/common/buttom-bg.png'
import announcementButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import dialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import ruleIconUrl from '@/assets/image/icon/rule.png'
import logoUrl from '@/assets/image/logo.png'
import announcementUnavailableUrl from '@/assets/image/lottery-center/huojiangxinxizhanweichulu.png'
import unavailableDialogUrl from '@/assets/image/lottery-center/bukechoujiang.png'
import availableDialogUrl from '@/assets/image/lottery-center/keyichoujiang.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import fragranceNoUrl from '@/assets/image/lottery-center/shou-choujiang-no.png'
import fragranceUrl from '@/assets/image/lottery-center/shou-choujiang.png'
import titleUrl from '@/assets/image/lottery-center/title.png'
import loseDecorationUrl from '@/assets/image/lottery-center/weizhongjiang.png'
import winDecorationUrl from '@/assets/image/lottery-center/zhongjiang.png'
import dreamNoUrl from '@/assets/image/lottery-center/zhumengleyuan-no.png'
import dreamUrl from '@/assets/image/lottery-center/zhumengleyuan.png'
import { useStableViewport } from '@/composables/useStableViewport'
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError } from '@/utils/message'
import { goBack as navigateBack } from '@/utils/navigation'
import {
  hasRemainingChance,
  isBeforeLotteryAnnouncementOpen,
  isBeforeLotteryOpen,
  LOTTERY_ANNOUNCEMENT_NOT_OPEN_MESSAGE,
  resolveEligibleMessage,
  resolveIneligibleMessage,
  shouldShowLotteryCardActive,
  type LotteryDialog,
  type LotteryKind,
} from './lotteryHomeState'

const router = useRouter()
const activityStore = useActivityStore()
const selectedKind = shallowRef<LotteryKind>('fragrance')
const dialog = shallowRef<LotteryDialog>('')
const shouldShowAnnouncementUnavailable = shallowRef(false)
const lastPrizeName = shallowRef('')
const isDrawing = shallowRef(false)
const loadError = shallowRef('')
const { isCompactHeight, isWideAspect, viewportStyle } = useStableViewport()

const canDrawFragrance = computed(() => hasRemainingChance(activityStore.lotteryQualifications.fragrance))
const canDrawDream = computed(() => hasRemainingChance(activityStore.lotteryQualifications.dream))
const showFragranceActive = computed(() => shouldShowLotteryCardActive(activityStore.lotteryQualifications.fragrance))
const showDreamActive = computed(() => shouldShowLotteryCardActive(activityStore.lotteryQualifications.dream))
const selectedPrizeLabel = computed(() => (selectedKind.value === 'dream' ? '逐梦乐园奖' : '手有余香奖'))
const dialogTitle = computed(() => {
  if (dialog.value === 'win') {
    return '恭喜中奖'
  }

  if (dialog.value === 'lose') {
    return '很遗憾'
  }

  return selectedPrizeLabel.value
})
const dialogMessage = computed(() => {
  if (dialog.value === 'eligible') {
    return resolveEligibleMessage(selectedKind.value)
  }

  if (dialog.value === 'ineligible') {
    const qualification =
      selectedKind.value === 'dream' ? activityStore.lotteryQualifications.dream : activityStore.lotteryQualifications.fragrance

    return resolveIneligibleMessage(qualification)
  }

  if (dialog.value === 'win') {
    return `恭喜你中了${lastPrizeName.value || 'XXX'}大奖`
  }

  return '很遗憾，您未中奖'
})
const dialogDecorationUrl = computed(() => {
  if (dialog.value === 'eligible') {
    return availableDialogUrl
  }

  if (dialog.value === 'ineligible') {
    return unavailableDialogUrl
  }

  if (dialog.value === 'win') {
    return winDecorationUrl
  }

  if (dialog.value === 'lose') {
    return loseDecorationUrl
  }

  return ''
})
const dialogButtonLabel = computed(() => {
  if (dialog.value === 'eligible') {
    return '开始抽奖'
  }

  if (dialog.value === 'win') {
    return '查看奖品'
  }

  return '确定'
})

onMounted(() => {
  void loadQualification()
})

async function loadQualification() {
  loadError.value = ''

  try {
    await activityStore.loadLotteryQualifications()
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '抽奖资格加载失败，请稍后重试')
    showAppError(loadError.value)
  }
}

function openDraw(kind: LotteryKind) {
  selectedKind.value = kind
  lastPrizeName.value = ''

  if (isBeforeLotteryOpen()) {
    dialog.value = 'ineligible'
    return
  }

  const qualified = kind === 'dream' ? canDrawDream.value : canDrawFragrance.value
  dialog.value = qualified ? 'eligible' : 'ineligible'
}

function openRules() {
  void router.push({
    path: '/rules',
    query: {
      source: 'lottery',
      redirect: '/lottery',
    },
  })
}

function openAnnouncement() {
  if (isBeforeLotteryAnnouncementOpen()) {
    shouldShowAnnouncementUnavailable.value = true
    return
  }

  go('/lottery/announcement')
}

async function confirmDialog() {
  if (dialog.value === 'ineligible' || dialog.value === 'lose') {
    dialog.value = ''
    return
  }

  if (dialog.value === 'win') {
    dialog.value = ''
    go('/lottery/prizes')
    return
  }

  isDrawing.value = true

  try {
    const record = await activityStore.drawLottery(selectedKind.value)
    lastPrizeName.value = record.prize?.name ?? ''
    dialog.value = record.prize ? 'win' : 'lose'
  } catch (error) {
    showAppError(getAppErrorMessage(error, '抽奖失败，请稍后重试'))
  } finally {
    isDrawing.value = false
  }
}

function closeDialog() {
  dialog.value = ''
}

function closeAnnouncementUnavailable() {
  shouldShowAnnouncementUnavailable.value = false
}

function confirmAnnouncementUnavailable() {
  shouldShowAnnouncementUnavailable.value = false
}

function go(path: string) {
  void router.push(path)
}

function goBack() {
  navigateBack(router)
}
</script>

<template>
  <main
    class="lottery-page"
    :class="{
      'lottery-page--compact': isCompactHeight,
      'lottery-page--wide': isWideAspect,
    }"
    aria-label="抽奖中心"
    :style="viewportStyle"
  >
    <section class="lottery-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="lottery-header">
        <img class="lottery-logo" :src="logoUrl" alt="HPE" />
      </header>

      <div class="lottery-content">
        <img class="lottery-title" :src="titleUrl" alt="抽奖中心" />

        <section class="lottery-prizes" aria-label="抽奖入口">
          <button class="lottery-prize-card" type="button" :aria-label="`手有余香奖，${canDrawFragrance ? '可抽奖' : '不可抽奖'}`" @click="openDraw('fragrance')">
            <img :src="showFragranceActive ? fragranceUrl : fragranceNoUrl" alt="手有余香奖" />
          </button>
          <button class="lottery-prize-card" type="button" :aria-label="`逐梦乐园奖，${canDrawDream ? '可抽奖' : '不可抽奖'}`" @click="openDraw('dream')">
            <img :src="showDreamActive ? dreamUrl : dreamNoUrl" alt="逐梦乐园奖" />
          </button>
        </section>

        <p v-if="loadError" class="lottery-error" role="alert">{{ loadError }}</p>

        <button class="lottery-rules" type="button" @click="openRules">
          <img class="lottery-rules__icon" :src="ruleIconUrl" alt="" aria-hidden="true" />
          <span>规则</span>
        </button>

        <button class="lottery-announcement" type="button" aria-label="获奖公示" @click="openAnnouncement">
          <span class="lottery-announcement__bg" :style="{ backgroundImage: `url(${announcementButtonUrl})` }" aria-hidden="true" />
          <span class="lottery-announcement__text">获奖公示</span>
        </button>

        <button class="lottery-return" type="button" aria-label="返回" @click="goBack">
          <span class="lottery-return__bg" :style="{ backgroundImage: `url(${returnButtonUrl})` }" aria-hidden="true" />
          <span class="lottery-return__text">返回</span>
        </button>
      </div>

      <div v-if="dialog" class="lottery-dialog" role="dialog" aria-modal="true" :aria-label="dialogTitle">
        <button class="lottery-dialog__mask" type="button" aria-label="关闭弹窗" @click="closeDialog" />
        <section
          class="lottery-dialog__panel"
          :class="`lottery-dialog__panel--${dialog}`"
          :style="{ backgroundImage: `url(${dialogBgUrl})` }"
        >
          <img
            v-if="dialogDecorationUrl"
            class="lottery-dialog__decor"
            :src="dialogDecorationUrl"
            alt=""
            aria-hidden="true"
          />

          <div class="lottery-dialog__content">
            <p>{{ dialogMessage }}</p>
          </div>
          <button
            class="lottery-dialog__button"
            type="button"
            :style="{ backgroundImage: `url(${buttonBgUrl})` }"
            :disabled="isDrawing"
            @click="confirmDialog"
          >
            {{ dialogButtonLabel }}
          </button>
        </section>
      </div>

      <div
        v-if="shouldShowAnnouncementUnavailable"
        class="lottery-dialog lottery-announcement-dialog"
        role="dialog"
        aria-modal="true"
        aria-label="获奖信息暂未出炉"
      >
        <button class="lottery-dialog__mask" type="button" aria-label="关闭弹窗" @click="closeAnnouncementUnavailable" />
        <section class="lottery-announcement-dialog__panel" :style="{ backgroundImage: `url(${dialogBgUrl})` }">
          <img class="lottery-announcement-dialog__decor" :src="announcementUnavailableUrl" alt="" aria-hidden="true" />
          <p class="lottery-announcement-dialog__message">
            <span>获奖信息暂未出炉</span>
            <span>{{ LOTTERY_ANNOUNCEMENT_NOT_OPEN_MESSAGE }}</span>
          </p>
          <button
            class="lottery-announcement-dialog__button"
            type="button"
            :style="{ backgroundImage: `url(${buttonBgUrl})` }"
            @click="confirmAnnouncementUnavailable"
          >
            确定
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.lottery-page {
  --lottery-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--lottery-height);
  overflow: hidden;
  overscroll-behavior: none;
  background: linear-gradient(180deg, #0074ff 0%, #45b8ff 58%, #0b75d9 100%);
}

.lottery-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);

  position: relative;
  width: var(--stage-width);
  height: var(--lottery-height);
  margin: 0 auto;
  overflow: hidden;
  background-position: center center;
  background-repeat: no-repeat;
  background-size: cover;
}

.lottery-content {
  position: relative;
  z-index: 2;
  display: grid;
  justify-items: center;
  align-content: start;
  width: 100%;
  min-height: 0;
}

.lottery-header {
  position: relative;
  z-index: 2;
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.lottery-logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-title {
  display: block;
  width: min(55.4%, 521px);
  height: auto;
  user-select: none;
  margin: 1vh auto;
  margin-top: 3vh;
  -webkit-user-drag: none;
}

.lottery-prizes {
  display: grid;
  gap: min(4dvh, 67px);
  width: min(66.3%, 624px);
  margin: 30px auto;
}

.lottery-prize-card {
  display: block;
  width: 100%;
  aspect-ratio: 620 / 264;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-prize-card img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-prize-card:active,
.lottery-announcement:active,
.lottery-return:active {
  transform: translateY(3px) scale(0.99);
}

.lottery-prize-card:hover,
.lottery-announcement:hover,
.lottery-return:hover {
  filter: brightness(1.04) drop-shadow(0 8px 12px rgba(0, 58, 180, 0.22));
}

.lottery-rules {
  display: inline-flex;
  gap: clamp(8px, 1.6vw, 15px);
  align-items: center;
  justify-content: center;
  width: max-content;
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

.lottery-rules__icon {
  width: clamp(22px, 3.9vw, 37px);
  height: clamp(22px, 3.9vw, 37px);
  object-fit: contain;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-return {
  position: relative;
  display: grid;
  place-items: center;
  width: min(56.4%, 518px);
  aspect-ratio: 518 / 126;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transform: translateX(0%);
  margin: 1vh auto;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-announcement {
  position: relative;
  display: grid;
  place-items: center;
  width: min(56.4%, 518px);
  aspect-ratio: 518 / 126;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  margin: 1.2vh auto 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-return__bg,
.lottery-announcement__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-return__text,
.lottery-announcement__text {
  position: relative;
  z-index: 1;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--stage-width) * 0.04), 64px);
  font-weight: 900;
  line-height: 1;
}

.lottery-announcement__text {
  font-size: clamp(22px, calc(var(--stage-width) * 0.046), 48px);
}

.lottery-return:active {
  transform: translateX(-50%) translateY(3px) scale(0.99);
}

.lottery-error {
  position: absolute;
  right: 14%;
  bottom: 18.5%;
  left: 14%;
  z-index: 3;
  margin: 0;
  color: #ffeb3b;
  font-size: clamp(18px, calc(var(--stage-width) * 0.036), 34px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
}

.lottery-dialog {
  position: absolute;
  inset: 0;
  z-index: 10;
  display: grid;
  place-items: center;
  padding: clamp(34px, 7vw, 66px);
}

.lottery-dialog__mask {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 15, 78, 0.62);
  border: 0;
}

.lottery-dialog__panel {
  position: relative;
  z-index: 1;
  display: grid;
  justify-items: center;
  align-content: center;
  width: min(60vw, 649px);
  aspect-ratio: 649 / 653;
  padding: 5% 6% 22%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-dialog__decor {
  z-index: 2;
  display: block;
  width: min(24%, 186px);
  height: auto;
  pointer-events: none;
  user-select: none;
  margin-bottom: 1vw;
  -webkit-user-drag: none;
}
.lottery-dialog__panel--lose .lottery-dialog__decor{
  width: min(80%);
}
.lottery-dialog__panel--eligible .lottery-dialog__decor{
  width: min(24%, 186px);
}
.lottery-dialog__panel--ineligible .lottery-dialog__decor{
  width: min(40%, 372px);
}
.lottery-dialog__panel--win {
  padding: 5% 10% 22%;
}
.lottery-dialog__panel--win .lottery-dialog__decor{
  width: min(45%, 372px);
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%) translateY(-11%);
}

.lottery-dialog__content {
  display: grid;
  align-content: center;
  justify-items: center;
  width: 100%;
  text-align: center;
}

.lottery-dialog__panel--eligible .lottery-dialog__content,
.lottery-dialog__panel--ineligible .lottery-dialog__content,
.lottery-dialog__panel--win .lottery-dialog__content,
.lottery-dialog__panel--lose .lottery-dialog__content {
  transform: translateY(4%);
}

.lottery-dialog__content h2 {
  margin: 0 0 clamp(14px, 2.8vw, 26px);
  color: #071962;
  font-size: clamp(26px, calc(var(--stage-width) * 0.056), 52px);
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: 0;
}

.lottery-dialog__content p {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(18px, calc(var(--stage-width) * 0.036), 34px);
  font-weight: 900;
  line-height: 1.42;
  letter-spacing: 0;
  white-space: pre-line;
}

.lottery-dialog__panel--eligible .lottery-dialog__content p,
.lottery-dialog__panel--ineligible .lottery-dialog__content p,
.lottery-dialog__panel--win .lottery-dialog__content p,
.lottery-dialog__panel--lose .lottery-dialog__content p {
  color: #071962;
  font-size: clamp(23px, calc(var(--stage-width) * 0.049), 46px);
  line-height: 1.42;
}

.lottery-dialog__panel--ineligible .lottery-dialog__content p {
  font-size: clamp(20px, calc(var(--stage-width) * 0.043), 40px);
  line-height: 1.34;
}

.lottery-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 7%;
  display: grid;
  place-items: center;
  width: min(59%, 390px);
  aspect-ratio: 390 / 120;
  margin: 0;
  padding: 0;
  color: #ffffff;
  font-size: clamp(24px, calc(var(--stage-width) * 0.052), 46px);
  font-weight: 900;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transform: translateX(-50%);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-dialog__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.lottery-dialog__button:active {
  transform: translateX(-50%) translateY(2px) scale(0.99);
}

.lottery-dialog__button:disabled {
  cursor: progress;
  opacity: 0.82;
}

.lottery-announcement-dialog__panel {
  position: relative;
  z-index: 1;
  display: grid;
  justify-items: center;
  align-content: center;
  width: min(60vw, 649px);
  aspect-ratio: 649 / 653;
  padding: 10% 10% 24%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-announcement-dialog__decor {
  display: block;
  width: min(30%, 156px);
  height: auto;
  user-select: none;
  margin-bottom: clamp(16px, calc(var(--stage-width) * 0.032), 30px);
  -webkit-user-drag: none;
}

.lottery-announcement-dialog__message {
  display: grid;
  gap: clamp(6px, calc(var(--stage-width) * 0.014), 14px);
  max-width: 100%;
  margin: 0;
  color: #071962;
  font-size: clamp(20px, calc(var(--stage-width) * 0.042), 39px);
  font-weight: 900;
  line-height: 1.3;
  text-align: center;
  letter-spacing: 0;
}

.lottery-announcement-dialog__message span {
  display: block;
}

.lottery-announcement-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 7%;
  display: grid;
  place-items: center;
  width: min(59%, 390px);
  aspect-ratio: 390 / 120;
  margin: 0;
  padding: 0;
  color: #ffffff;
  font-size: clamp(24px, calc(var(--stage-width) * 0.052), 46px);
  font-weight: 900;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  transform: translateX(-50%);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

@media (min-aspect-ratio: 3 / 4) {
  .lottery-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .lottery-title {
    width: min(50%, 480px);
  }

  .lottery-prizes {
    gap: 3dvh;
    width: min(61%, 590px);
  }

  .lottery-announcement {
    width: min(51%, 500px);
  }

  .lottery-return {
    width: min(51%, 500px);
  }
}
</style>
