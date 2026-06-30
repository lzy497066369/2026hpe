<script setup lang="ts">
import { computed, onMounted, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import buttonBgUrl from '@/assets/image/common/buttom-bg.png'
import dialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import ruleIconUrl from '@/assets/image/icon/rule.png'
import logoUrl from '@/assets/image/logo.png'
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
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError } from '@/utils/message'

type LotteryKind = 'fragrance' | 'dream'
type LotteryDialog = 'eligible' | 'ineligible' | 'win' | 'lose' | ''

const router = useRouter()
const activityStore = useActivityStore()
const selectedKind = shallowRef<LotteryKind>('fragrance')
const dialog = shallowRef<LotteryDialog>('')
const lastPrizeName = shallowRef('')
const isDrawing = shallowRef(false)
const loadError = shallowRef('')

const canDrawFragrance = computed(() => activityStore.remainingLotteryChances > 0)
const canDrawDream = computed(() => activityStore.canJoinDreamLottery)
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
    return '您已获得抽奖资格\n是否开始抽奖？'
  }

  if (dialog.value === 'ineligible') {
    return '您暂时没有抽奖资格'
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

  return '确定'
})

onMounted(() => {
  void loadQualification()
})

async function loadQualification() {
  loadError.value = ''

  try {
    await activityStore.loadLotteryQualification()
  } catch (error) {
    loadError.value = getAppErrorMessage(error, '抽奖资格加载失败，请稍后重试')
    showAppError(loadError.value)
  }
}

function openDraw(kind: LotteryKind) {
  selectedKind.value = kind
  lastPrizeName.value = ''
  const qualified = kind === 'dream' ? canDrawDream.value : canDrawFragrance.value
  dialog.value = qualified ? 'eligible' : 'ineligible'
}

function openRules() {
  go('/rules')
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

function go(path: string) {
  void router.push(path)
}
</script>

<template>
  <main class="lottery-page" aria-label="抽奖中心">
    <section class="lottery-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="lottery-header">
        <img class="lottery-logo" :src="logoUrl" alt="HPE" />
      </header>

      <img class="lottery-title" :src="titleUrl" alt="抽奖中心" />

      <section class="lottery-prizes" aria-label="抽奖入口">
        <button class="lottery-prize-card" type="button" @click="openDraw('fragrance')">
          <img :src="canDrawFragrance ? fragranceUrl : fragranceNoUrl" alt="手有余香奖" />
        </button>
        <button class="lottery-prize-card" type="button" @click="openDraw('dream')">
          <img :src="canDrawDream ? dreamUrl : dreamNoUrl" alt="逐梦乐园奖" />
        </button>
      </section>

      <p v-if="loadError" class="lottery-error" role="alert">{{ loadError }}</p>

      <button class="lottery-rules" type="button" @click="openRules">
        <img class="lottery-rules__icon" :src="ruleIconUrl" alt="" aria-hidden="true" />
        <span>规则</span>
      </button>

      <button class="lottery-return" type="button" @click="go('/home')">
        <span class="lottery-return__bg" :style="{ backgroundImage: `url(${returnButtonUrl})` }" aria-hidden="true" />
        <span class="lottery-return__text">返回首页</span>
      </button>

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
    </section>
  </main>
</template>

<style scoped>
.lottery-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #0074ff 0%, #45b8ff 58%, #0b75d9 100%);
}

.lottery-stage {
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

.lottery-header {
  position: relative;
  z-index: 2;
  padding: clamp(26px, 5vw, 47px) clamp(32px, 5.3vw, 50px) 0;
}

.lottery-logo {
  display: block;
  width: clamp(120px, 18.6vw, 175px);
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-title {
  position: absolute;
  top: min(9.3dvh, 156px);
  left: 50%;
  z-index: 2;
  display: block;
  width: min(55.4%, 521px);
  height: auto;
  user-select: none;
  transform: translateX(-50%);
  -webkit-user-drag: none;
}

.lottery-prizes {
  position: absolute;
  top: min(25dvh, 441px);
  left: 50%;
  z-index: 2;
  display: grid;
  gap: min(4dvh, 67px);
  width: min(66.3%, 624px);
  transform: translateX(-50%);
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
.lottery-return:active {
  transform: translateY(3px) scale(0.99);
}

.lottery-prize-card:hover,
.lottery-return:hover {
  filter: brightness(1.04) drop-shadow(0 8px 12px rgba(0, 58, 180, 0.22));
}

.lottery-rules {
  position: absolute;
  right: 0;
  bottom: min(32dvh, 484px);
  left: 0;
  z-index: 2;
  display: inline-flex;
  gap: clamp(8px, 1.6vw, 15px);
  align-items: center;
  justify-content: center;
  width: max-content;
  min-height: clamp(28px, 4.6vw, 43px);
  padding: 0 clamp(10px, 2vw, 19px);
  margin: 0 auto;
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

.lottery-rules__icon {
  width: clamp(22px, 3.9vw, 37px);
  height: clamp(22px, 3.9vw, 37px);
  object-fit: contain;
  user-select: none;
  -webkit-user-drag: none;
}

.lottery-return {
  position: absolute;
  bottom: min(23dvh, 390px);
  left: 50%;
  z-index: 2;
  display: grid;
  place-items: center;
  width: min(56.4%, 518px);
  aspect-ratio: 518 / 126;
  padding: 0;
  cursor: pointer;
  background: transparent;
  border: 0;
  transform: translateX(-50%);
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.lottery-return__bg {
  position: absolute;
  inset: 0;
  display: block;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-return__text {
  position: relative;
  z-index: 1;
  color: #ffffff;
  font-size: clamp(30px, 6.8vw, 64px);
  font-weight: 900;
  line-height: 1;
  text-shadow:
    2px 0 0 #000000,
    -2px 0 0 #000000,
    0 2px 0 #000000,
    0 -2px 0 #000000,
    0 4px 0 rgba(0, 0, 0, 0.35);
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
  font-size: clamp(18px, 3.6vw, 34px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
  text-shadow: 0 3px 0 #071962;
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
  width: min(88vw, 649px);
  aspect-ratio: 649 / 653;
  padding: 19% 11% 25%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.lottery-dialog__decor {
  position: absolute;
  top: 16.2%;
  left: 50%;
  z-index: 2;
  display: block;
  width: min(24%, 186px);
  height: auto;
  pointer-events: none;
  user-select: none;
  transform: translateX(-50%);
  -webkit-user-drag: none;
}

.lottery-dialog__panel--ineligible .lottery-dialog__decor {
  top: 14.6%;
  width: min(30%, 233px);
}

.lottery-dialog__panel--win .lottery-dialog__decor {
  top: 10.2%;
  width: min(46%, 300px);
}

.lottery-dialog__panel--lose .lottery-dialog__decor {
  top: 12.8%;
  width: min(76%, 516px);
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
  font-size: clamp(26px, 5.6vw, 52px);
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: 0;
}

.lottery-dialog__content p {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(18px, 3.6vw, 34px);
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
  font-size: clamp(23px, 4.9vw, 46px);
  line-height: 1.42;
}

.lottery-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 10.2%;
  display: grid;
  place-items: center;
  width: min(59%, 390px);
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

.lottery-dialog__button:disabled {
  cursor: progress;
  opacity: 0.82;
}

@media (min-aspect-ratio: 3 / 4) {
  .lottery-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}

@media (max-height: 720px) {
  .lottery-title {
    top: 8.4dvh;
    width: min(50%, 480px);
  }

  .lottery-prizes {
    top: 24dvh;
    gap: 3dvh;
    width: min(61%, 590px);
  }

  .lottery-rules {
    bottom: 27dvh;
  }

  .lottery-return {
    bottom: 21.2dvh;
    width: min(51%, 500px);
  }
}
</style>
