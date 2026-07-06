<script setup lang="ts">
import { computed, onMounted, shallowRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import footerButtonUrl from '@/assets/image/common/buttom-bg-5.png'
import footerWideButtonUrl from '@/assets/image/common/buttom-bg.png'
import contactDialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import approvedIconUrl from '@/assets/image/more-available/through-ok.png'
import underReviewIconUrl from '@/assets/image/more-available/Under-ok.png'
import avatarFrameUrl from '@/assets/image/mine/head-avatar.png'
import baseInfoBgUrl from '@/assets/image/mine/head-bg.png'
import giftReceiveUrl from '@/assets/image/mine/jiangpinlingqufangshi.png'
import lotteryCenterUrl from '@/assets/image/mine/choujiangzhongxin.png'
import myPrizeUrl from '@/assets/image/mine/wodejiangpin.png'
import myWorkUrl from '@/assets/image/mine/my-work.png'
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const isCheckingStatus = shallowRef(false)
const showContactDialog = shallowRef(false)
const statusDialog = shallowRef<'approved' | 'under-review' | null>(null)

onMounted(() => {
  void activityStore.bootstrap().finally(syncClaimDefaults)
})

const displayName = computed(() => activityStore.loginForm.nickname  || activityStore.profileSummary?.name ||   'HPE 伙伴')
const avatarInitial = computed(() => {
  const source = displayName.value.trim() || employeeNo.value.trim()
  return source.charAt(0).toUpperCase()
})
const employeeNo = computed(() => activityStore.loginForm.employeeNo || '未登录')
const email = computed(() => activityStore.loginForm.email || '待填写')
const registrationLabel = computed(() => {
  if (activityStore.registrationStatus === 'approved') {
    return '审核通过'
  }

  if (activityStore.registrationStatus === 'submitted') {
    return '审核中'
  }

  return '未提交'
})
const votedCount = computed(() => Math.max(0, 5 - activityStore.votesToday))
const statusDialogLabel = computed(() => (statusDialog.value === 'approved' ? '审核通过' : '审核中'))
const statusDialogIconUrl = computed(() => (statusDialog.value === 'approved' ? approvedIconUrl : underReviewIconUrl))
const statusDialogIconClass = computed(() => ({
  'profile-status-dialog__icon--approved': statusDialog.value === 'approved',
  'profile-status-dialog__icon--under-review': statusDialog.value === 'under-review',
}))

watch(
  () => [activityStore.profileSummary, activityStore.loginForm.employeeNo],
  () => syncClaimDefaults(),
  { immediate: true },
)

function syncClaimDefaults() {
  const profile = activityStore.profileSummary
  const fallbackName = profile?.name || activityStore.loginForm.nickname

  if (!activityStore.profileForm.receiverName && fallbackName) {
    activityStore.profileForm.receiverName = fallbackName
  }

  if (!activityStore.profileForm.receiverPhone && profile?.phone) {
    activityStore.profileForm.receiverPhone = profile.phone
  }

  if (!activityStore.profileForm.receiverAddress && profile?.address) {
    activityStore.profileForm.receiverAddress = profile.address
  }

  if (!activityStore.profileForm.pickupName && fallbackName) {
    activityStore.profileForm.pickupName = fallbackName
  }

  if (!activityStore.profileForm.pickupPhone && (profile?.phone || activityStore.profileForm.receiverPhone)) {
    activityStore.profileForm.pickupPhone = profile?.phone || activityStore.profileForm.receiverPhone
  }

  if (!activityStore.profileForm.pickupEmployeeNo && activityStore.loginForm.employeeNo) {
    activityStore.profileForm.pickupEmployeeNo = activityStore.loginForm.employeeNo
  }
}

function go(path: string) {
  void router.push(path)
}

async function checkRegistrationStatus() {
  if (isCheckingStatus.value) {
    return
  }

  isCheckingStatus.value = true

  try {
    const status = await activityStore.loadRegistrationStatus({ applicationType: 'extra_quota' })
    statusDialog.value = status.auditStatus === 'approved' ? 'approved' : 'under-review'
  } catch (error) {
    showAppError(getAppErrorMessage(error, '查询审核状态失败，请稍后重试'))
  } finally {
    isCheckingStatus.value = false
  }
}

function openContactDialog() {
  showContactDialog.value = true
}

function closeContactDialog() {
  showContactDialog.value = false
}

function closeStatusDialog() {
  statusDialog.value = null
}
</script>

<template>
  <main class="profile-page" aria-label="个人中心">
    <section class="profile-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="profile-header">
        <img class="profile-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="profile-base" :style="{ backgroundImage: `url(${baseInfoBgUrl})` }" aria-label="个人基础信息">
        <div class="profile-base__avatar" aria-label="用户头像占位">
          <img class="profile-base__avatar-frame" :src="avatarFrameUrl" alt="" aria-hidden="true" />
        </div>
        <div class="profile-base__identity">
          <strong>{{ displayName }}</strong>
          <span>{{ employeeNo }}</span>
          <span>{{ email }}</span>
        </div>
        <i class="profile-base__divider" aria-hidden="true" />
        <div class="profile-base__stats">
          <span>
            <b>剩余票数</b>
            <em>{{ activityStore.votesToday }}</em>
          </span>
          <span>
            <b>已投票数</b>
            <em>{{ votedCount }}</em>
          </span>
        </div>
      </section>

      <nav class="profile-actions" aria-label="个人中心操作">
        <button
          class="profile-image-button"
          type="button"
          :style="{ backgroundImage: `url(${myWorkUrl})` }"
          aria-label="我的作品"
          @click="go('/works/mine')"
        />
        <button
          class="profile-image-button"
          type="button"
          :style="{ backgroundImage: `url(${lotteryCenterUrl})` }"
          aria-label="抽奖中心"
          @click="go('/lottery')"
        />
        <button
          class="profile-image-button"
          type="button"
          :style="{ backgroundImage: `url(${myPrizeUrl})` }"
          aria-label="我的奖品"
          @click="go('/lottery/prizes')"
        />
        <button
          class="profile-image-button"
          type="button"
          :style="{ backgroundImage: `url(${giftReceiveUrl})` }"
          aria-label="礼品接收方式"
          @click="go('/profile/gift-receive')"
        />
        <button class="profile-return" type="button" :style="{ backgroundImage: `url(${returnButtonUrl})` }" @click="go('/home')">
          返回首页
        </button>
      </nav>


      <div class="profile-footer-actions">
        <button
          class="profile-small-button"
          type="button"
          :style="{ backgroundImage: `url(${footerButtonUrl})` }"
          aria-label="联系项目组"
          @click="openContactDialog"
        >
          联系项目组
        </button>
        <button
          class="profile-small-button profile-small-button--wide"
          type="button"
          :style="{ backgroundImage: `url(${footerWideButtonUrl})` }"
          aria-label="申请更多报名名额"
          @click="go('/registration/more-available')"
        >
          申请更多报名名额
        </button>
        <button
          class="profile-small-button"
          type="button"
          :style="{ backgroundImage: `url(${footerButtonUrl})` }"
          :aria-label="isCheckingStatus ? '查询中' : registrationLabel"
          :disabled="isCheckingStatus"
          @click="checkRegistrationStatus"
        >
          {{ isCheckingStatus ? '查询中' : '查询审核状态' }}
        </button>
      </div>

      <div v-if="showContactDialog" class="profile-contact-dialog" role="dialog" aria-modal="true" aria-label="项目组邮箱">
        <button class="profile-contact-dialog__backdrop" type="button" aria-label="关闭弹框" @click="closeContactDialog" />

        <section class="profile-contact-dialog__panel" :style="{ backgroundImage: `url(${contactDialogBgUrl})` }">
          <div class="profile-contact-dialog__content">
            <h2 class="profile-contact-dialog__title">项目组邮箱</h2>
            <p class="profile-contact-dialog__email">hpechina.employeecommunications@hpe.com</p>
          </div>
          <button
            class="profile-contact-dialog__button"
            type="button"
            :style="{ backgroundImage: `url(${footerWideButtonUrl})` }"
            aria-label="确定"
            @click="closeContactDialog"
          >
            确定
          </button>
        </section>
      </div>

      <div v-if="statusDialog" class="profile-status-dialog" role="dialog" aria-modal="true" :aria-label="statusDialogLabel">
        <button class="profile-status-dialog__backdrop" type="button" aria-label="关闭弹框" @click="closeStatusDialog" />

        <section class="profile-status-dialog__panel">
          <img class="profile-status-dialog__bg" :src="contactDialogBgUrl" alt="" aria-hidden="true" />
          <img
            class="profile-status-dialog__icon"
            :class="statusDialogIconClass"
            :src="statusDialogIconUrl"
            alt=""
            aria-hidden="true"
          />
          <p class="profile-status-dialog__title">{{ statusDialogLabel }}</p>
          <button
            class="profile-status-dialog__confirm"
            type="button"
            :style="{ backgroundImage: `url(${footerWideButtonUrl})` }"
            :aria-label="`确定${statusDialogLabel}`"
            @click="closeStatusDialog"
          >
            确认
          </button>
        </section>
      </div>
    </section>
  </main>
</template>

<style scoped>
.profile-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background:
    linear-gradient(180deg, #0074ff 0%, #21adff 58%, #0b75d9 100%);
}

.profile-stage {
  --stage-width: min(100vw, 941px);

  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.profile-header {
  position: absolute;
  top: clamp(24px, 4.8vw, 45px);
  left: clamp(24px, 4.6vw, 43px);
  z-index: 2;
  right: clamp(24px, 4.6vw, 43px);
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
}

.profile-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  user-select: none;
  -webkit-user-drag: none;
}

.profile-return {
  z-index: 2;
  display: grid;
  place-items: center;
  width: 100%;
  aspect-ratio: 400 / 70;
  padding: 0 0 0.04em;
  color: #ffffff;
  font-size: clamp(26px, calc(var(--stage-width) * 0.048), 64px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.profile-base {
  position: relative;
  margin: 0 auto;
  margin-top: 15%;
  width: 70%;
  aspect-ratio: 622 /350;
  box-sizing: border-box;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.profile-base__avatar {
  position: absolute;
  top: 11.4%;
  left: 6.7%;
  display: grid;
  place-items: center;
  width: 24.6%;
  aspect-ratio: 1;
}

.profile-base__avatar-frame {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  user-select: none;
  -webkit-user-drag: none;
}

.profile-base__avatar-initial {
  position: relative;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 72%;
  height: 72%;
  color: #1166ff;
  font-size: clamp(34px, calc(var(--stage-width) * 0.073), 68px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  background:
    linear-gradient(135deg, rgba(255, 255, 255, 0.94), rgba(228, 239, 255, 0.86));
}

.profile-base__identity {
  position: absolute;
  top: 19.5%;
  left: 36%;
  display: grid;
  width: 52%;
  min-width: 0;
  gap: clamp(4px, 1.05vw, 10px);
  color: #02175e;
  font-weight: 900;
}

.profile-base__identity strong {
  overflow: hidden;
  color: #1166ff;
  font-size: clamp(16px, calc(var(--stage-width) * 0.0345), 32px);
  line-height: 1;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.profile-base__identity span {
  overflow: hidden;
  font-size: clamp(12px, calc(var(--stage-width) * 0.0245), 23px);
  line-height: 1.08;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.profile-base__divider {
  position: absolute;
  bottom: 35%;
  right: 8%;
  left: 8%;
  height: 0;
  border-top: 3px dotted rgba(18, 101, 255, 0.42);
}

.profile-base__stats {
  position: absolute;
  bottom: 6%;
  right: 11.5%;
  left: 11.5%;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-content: center;
  align-items: start;
  min-width: 0;
  gap: clamp(14px, calc(var(--stage-width) * 0.034), 32px);
  font-weight: 900;
}

.profile-base__stats span {
  display: grid;
  justify-items: center;
  justify-content: center;
  gap: 0.02em;
  min-width: 0;
  color: #031a62;
  font-size: clamp(14px, calc(var(--stage-width) * 0.029), 27px);
  line-height: 1.2 ;
  text-align: center;
  white-space: nowrap;
}

.profile-base__stats b {
  font: inherit;
}

.profile-base__stats em {
  font: inherit;
  color: #f18d00;
  font-size: 1.65em;
  font-style: normal;
}

.profile-small-button {
  display: grid;
  place-items: center;
  min-height: clamp(50px, 10vw, 100px);
  padding: 0;
  color: #ffffff;
  font-size: clamp(16px, calc(var(--stage-width) * 0.032), 30px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.profile-small-button {
  width: min(100%, calc(var(--stage-width) * 0.27));
  aspect-ratio: 254 / 104;
  padding-bottom: 0.08em;
}

.profile-small-button--wide {
  width: min(100%, calc(var(--stage-width) * 0.36));
  aspect-ratio: 100 / 35;
  font-size: clamp(15px, calc(var(--stage-width) * 0.024), 23px);
  letter-spacing: 0;
}

.profile-actions {
  position: relative;
  display: grid;
  margin: 10px auto;
  gap: clamp(6px, 1vw, 18px);
  width: 70%;
}

.profile-image-button {
  width: 100%;
  aspect-ratio: 623 / 126;
  padding: 0;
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

.profile-image-button:active,
.profile-small-button:active,
.profile-return:active {
  transform: translateY(2px) scale(0.99);
}

.profile-small-button:disabled {
  cursor: progress;
  opacity: 0.78;
}

.profile-return:focus-visible,
.profile-image-button:focus-visible,
.profile-small-button:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

.profile-footer-actions {
  position: absolute;
  right: 0%;
  bottom: 3%;
  left: 0%;
  display: grid;
  grid-template-columns: 1fr 1.45fr 1fr;
  align-items: center;
  justify-items: center;
}

.profile-contact-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
}

.profile-contact-dialog__backdrop {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 16, 55, 0.62);
  border: 0;
}

.profile-contact-dialog__panel {
  position: relative;
  z-index: 1;
  display: grid;
  justify-items: center;
  align-content: start;
  width: min(calc(var(--stage-width) * 0.7), 659px);
  aspect-ratio: 649 / 653;
  padding: 15.5% 10%;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.profile-contact-dialog__content {
  display: grid;
  align-content: center;
  justify-items: center;
  width: 100%;
  text-align: center;
}

.profile-contact-dialog__title {
  margin: 0 0 clamp(14px, 2.8vw, 26px);
  color: #071962;
  font-size: clamp(19px, calc(var(--stage-width) * 0.037), 34px);
  font-weight: 900;
  line-height: 1.1;
}

.profile-contact-dialog__email {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(17px, calc(var(--stage-width) * 0.0345), 32px);
  font-weight: 900;
  line-height: 1.12;
  overflow-wrap: anywhere;
}

.profile-contact-dialog__button {
  position: absolute;
  left: 50%;
  bottom: 7%;
  display: grid;
  place-items: center;
  width: min(58%, 330px);
  aspect-ratio: 390 / 120;
  margin: 0;
  padding: 0;
  color: #ffffff;
  font-size: clamp(24px, calc(var(--stage-width) * 0.052), 46px);
  font-weight: 900;
  line-height: 1;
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

.profile-status-dialog {
  position: absolute;
  inset: 0;
  z-index: 20;
  display: grid;
  place-items: center;
}

.profile-status-dialog__backdrop {
  position: absolute;
  inset: 0;
  padding: 0;
  cursor: pointer;
  background: rgba(0, 16, 55, 0.62);
  border: 0;
}

.profile-status-dialog__panel {
  position: relative;
  z-index: 1;
  width: min(calc(var(--stage-width) * 0.7), 659px);
}

.profile-status-dialog__bg {
  display: block;
  width: 100%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.profile-status-dialog__icon {
  position: absolute;
  left: 50%;
  display: block;
  height: auto;
  object-fit: contain;
  transform: translateX(-50%);
  user-select: none;
  -webkit-user-drag: none;
}

.profile-status-dialog__icon--under-review {
  top: 18%;
  width: 45%;
}

.profile-status-dialog__icon--approved {
  top: 20%;
  width: 46%;
}

.profile-status-dialog__title {
  position: absolute;
  right: 12%;
  bottom: 40%;
  left: 12%;
  margin: 0;
  color: #064cff;
  font-size: clamp(26px, calc(var(--stage-width) * 0.051), 48px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
  letter-spacing: 0.03em;
}

.profile-status-dialog__confirm {
  position: absolute;
  right: 28%;
  bottom: 7%;
  left: 28%;
  display: grid;
  place-items: center;
  aspect-ratio: 390 / 120;
  padding: 0;
  color: #ffffff;
  font-size: clamp(22px, calc(var(--stage-width) * 0.043), 38px);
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

.profile-contact-dialog__button:hover,
.profile-status-dialog__confirm:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.profile-contact-dialog__button:active {
  transform: translateX(-50%) translateY(2px) scale(0.99);
}

.profile-status-dialog__confirm:active {
  transform: translateY(2px) scale(0.99);
}

@media (min-aspect-ratio: 3 / 4) {
  .profile-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
