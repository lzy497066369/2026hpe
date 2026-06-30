<script setup lang="ts">
import { computed, onMounted, shallowRef, watch } from 'vue'
import { useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import footerButtonUrl from '@/assets/image/common/buttom-bg-5.png'
import footerWideButtonUrl from '@/assets/image/common/buttom-bg.png'
import submitButtonUrl from '@/assets/image/common/buttom-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import avatarFrameUrl from '@/assets/image/mine/head-avatar.png'
import baseInfoBgUrl from '@/assets/image/mine/head-bg.png'
import pickupClaimPanelBgUrl from '@/assets/image/mine/lingqu-bg.png'
import shippingClaimPanelBgUrl from '@/assets/image/mine/lingqu-bg-2.png'
import lotteryCenterUrl from '@/assets/image/mine/choujiangzhongxin.png'
import myPrizeUrl from '@/assets/image/mine/wodejiangpin.png'
import myWorkUrl from '@/assets/image/mine/my-work.png'
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const isSubmitting = shallowRef(false)

onMounted(() => {
  void activityStore.bootstrap().finally(syncClaimDefaults)
})

const displayName = computed(() => activityStore.profileSummary?.name || activityStore.loginForm.nickname || 'HPE 伙伴')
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
const isShippingClaim = computed(() => activityStore.profileForm.claimType === 'shipping')
const claimPanelBgUrl = computed(() => (isShippingClaim.value ? shippingClaimPanelBgUrl : pickupClaimPanelBgUrl))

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

async function submitClaimForm() {
  isSubmitting.value = true

  try {
    if (isShippingClaim.value) {
      await activityStore.saveProfile({
        claimType: 'shipping',
        receiverName: activityStore.profileForm.receiverName,
        receiverPhone: activityStore.profileForm.receiverPhone,
        receiverAddress: activityStore.profileForm.receiverAddress,
        pickupName: activityStore.profileForm.pickupName ?? '',
        pickupPhone: activityStore.profileForm.pickupPhone ?? '',
        pickupEmployeeNo: activityStore.profileForm.pickupEmployeeNo ?? '',
        pickupRemark: activityStore.profileForm.pickupRemark ?? '',
      })
      showAppSuccess('邮寄信息已保存')
      return
    }

    await activityStore.saveProfile({
      claimType: 'pickup',
      receiverName: activityStore.profileForm.receiverName,
      receiverPhone: activityStore.profileForm.receiverPhone,
      receiverAddress: activityStore.profileForm.receiverAddress,
      pickupName: activityStore.profileForm.pickupName ?? '',
      pickupPhone: activityStore.profileForm.pickupPhone ?? '',
      pickupEmployeeNo: activityStore.profileForm.pickupEmployeeNo ?? '',
      pickupRemark: activityStore.profileForm.pickupRemark ?? '',
    })
    showAppSuccess('现场领取信息已保存')
  } catch (error) {
    showAppError(getAppErrorMessage(error, '信息保存失败，请稍后重试'))
  } finally {
    isSubmitting.value = false
  }
}

function go(path: string) {
  void router.push(path)
}
</script>

<template>
  <main class="profile-page" aria-label="个人中心">
    <section class="profile-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="profile-header">
        <img class="profile-header__logo" :src="logoUrl" alt="HPE" />
        <button class="profile-return" type="button" :style="{ backgroundImage: `url(${returnButtonUrl})` }" @click="go('/home')">
          返回首页
        </button>
      </header>

      <section class="profile-base" :style="{ backgroundImage: `url(${baseInfoBgUrl})` }" aria-label="个人基础信息">
        <img class="profile-base__avatar" :src="avatarFrameUrl" alt="" aria-hidden="true" />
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
      </nav>

      <form
        class="profile-claim-form"
        :class="{ 'profile-claim-form--shipping': isShippingClaim, 'profile-claim-form--pickup': !isShippingClaim }"
        :style="{ backgroundImage: `url(${claimPanelBgUrl})` }"
        aria-label="礼品接收方式"
        @submit.prevent="submitClaimForm"
      >
        <div class="profile-claim-form__methods" role="radiogroup" aria-label="礼品接收方式">
          <label class="profile-claim-form__method">
            <input v-model="activityStore.profileForm.claimType" type="radio" value="shipping" />
            <span>邮寄</span>
          </label>
          <label class="profile-claim-form__method">
            <input v-model="activityStore.profileForm.claimType" type="radio" value="pickup" />
            <span>现场领取</span>
          </label>
        </div>

        <div class="profile-claim-form__fields">
          <template v-if="isShippingClaim">
            <input v-model="activityStore.profileForm.receiverName" placeholder="请输入姓名" />
            <input v-model="activityStore.profileForm.receiverPhone" inputmode="tel" placeholder="请输入电话" />
            <input v-model="activityStore.profileForm.receiverAddress" placeholder="请输入地址" />
          </template>
          <template v-else>
            <input v-model="activityStore.profileForm.pickupName" placeholder="请输入姓名" />
            <input v-model="activityStore.profileForm.pickupEmployeeNo" placeholder="请输入员工号" />
          </template>
        </div>

        <button
          class="profile-claim-form__submit"
          type="submit"
          :style="{ backgroundImage: `url(${submitButtonUrl})` }"
          aria-label="确定"
          :disabled="isSubmitting"
        >
          确定
        </button>
        <p class="profile-claim-form__deadline">*礼品接收方式填写时间截止到7月9日，<br />请在规定时间内提交信息</p>

      </form>

      <div class="profile-footer-actions">
        <button
          class="profile-small-button"
          type="button"
          :style="{ backgroundImage: `url(${footerButtonUrl})` }"
          aria-label="联系项目组"
          @click="go('/login?dialog=contact')"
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
          :aria-label="registrationLabel"
          @click="go('/registration/status')"
        >
          查询审核状态
        </button>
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
  top: 2.6%;
  left: 5.3%;
  z-index: 2;
  right: 5.7%;
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
}

.profile-header__logo {
  display: block;
  width: calc(var(--stage-width) * 0.21);
  user-select: none;
  -webkit-user-drag: none;
}

.profile-return {
  display: grid;
  place-items: center;
  width: 34.2%;
  aspect-ratio: 518 / 126;
  margin-top: 0.7%;
  padding: 0 0 0.04em;
  color: #ffffff;
  font-size: clamp(19px, 4.1vw, 38px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    2px 0 0 #000000,
    -2px 0 0 #000000,
    0 2px 0 #000000,
    0 -2px 0 #000000,
    0 4px 0 rgba(0, 0, 0, 0.35);
}

.profile-base {
  position: absolute;
  top: 10%;
  left: 16.9%;
  width: 70%;
  aspect-ratio: 622 / 278;
  box-sizing: border-box;
  padding: 0;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.profile-base__avatar {
  position: absolute;
  top: 19.8%;
  left: 6.4%;
  display: block;
  width: 25.8%;
  height: auto;
  user-select: none;
  -webkit-user-drag: none;
}

.profile-base__identity {
  position: absolute;
  top: 31.2%;
  left: 36.1%;
  display: grid;
  width: 24%;
  min-width: 0;
  gap: clamp(4px, 1.05vw, 10px);
  color: #02175e;
  font-weight: 900;
}

.profile-base__identity strong {
  overflow: hidden;
  color: #1166ff;
  font-size: clamp(16px, 3.45vw, 32px);
  line-height: 1;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.profile-base__identity span {
  overflow: hidden;
  font-size: clamp(12px, 2.45vw, 23px);
  line-height: 1.08;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.profile-base__divider {
  position: absolute;
  top: 18.5%;
  left: 70%;
  width: 0;
  height: 63%;
  border-left: 3px dotted rgba(18, 101, 255, 0.42);
}

.profile-base__stats {
  position: absolute;
  top: 18%;
  right: 6.1%;
  display: grid;
  width: 23%;
  align-content: center;
  min-width: 0;
  gap: clamp(7px, 1.5vw, 14px);
  font-weight: 900;
}

.profile-base__stats span {
  display: grid;
  justify-content: center;
  gap: 0.1em;
  min-width: 0;
  color: #031a62;
  font-size: clamp(13px, 2.7vw, 25px);
  line-height: 1.05;
  text-align: center;
  white-space: nowrap;
}

.profile-base__stats b {
  font: inherit;
}

.profile-base__stats em {
  font: inherit;
  color: #f18d00;
  font-size: 1.85em;
  font-style: normal;
}

.profile-small-button {
  display: grid;
  place-items: center;
  padding: 0;
  color: #ffffff;
  font-weight: 900;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    2px 0 0 #000000,
    -2px 0 0 #000000,
    0 2px 0 #000000,
    0 -2px 0 #000000,
    0 4px 0 rgba(0, 0, 0, 0.35);
}

.profile-small-button {
  width: min(100%, calc(var(--stage-width) * 0.27));
  aspect-ratio: 254 / 104;
  padding-bottom: 0.08em;
  font-size: clamp(15px, 2.5vw, 24px);
  line-height: 1;
}

.profile-small-button--wide {
  width: min(100%, calc(var(--stage-width) * 0.36));
  aspect-ratio: 100 / 35;
  font-size: clamp(16px, 2.55vw, 24px);
  letter-spacing: -0.02em;
}

.profile-actions {
  position: absolute;
  top: 26%;
  left: 16.8%;
  display: grid;
  gap: clamp(8px, 1.55vw, 15px);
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
.profile-claim-form__submit:active {
  transform: translateY(2px) scale(0.99);
}

.profile-claim-form {
  position: absolute;
  top: 50%;
  left: 16.8%;
  width: 70%;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.profile-claim-form--shipping {
  aspect-ratio: 620 / 664;
}

.profile-claim-form--pickup {
  top: 52.5%;
  aspect-ratio: 620 / 604;
}

.profile-claim-form__methods {
  position: absolute;
  top: 13.3%;
  right: 11.8%;
  left: 11.8%;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 13%;
}

.profile-claim-form__method {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: clamp(8px, 1.8vw, 16px);
  color: #071962;
  font-size: clamp(14px, 2.9vw, 28px);
  font-weight: 900;
}

.profile-claim-form__method input {
  width: clamp(20px, 4.35vw, 41px);
  height: clamp(20px, 4.35vw, 41px);
  accent-color: #1c57ff;
}

.profile-claim-form__fields {
  position: absolute;
  top: 30%;
  right: 9.5%;
  left: 9.5%;
  display: grid;
  gap: clamp(7px, 1.3vw, 12px);
}

.profile-claim-form__fields input {
  width: 100%;
  box-sizing: border-box;
  min-height: clamp(36px, 6.8vw, 64px);
  padding: 0 5%;
  color: #071962;
  font-size: clamp(14px, 2.9vw, 27px);
  font-weight: 800;
  background: rgba(233, 240, 252, 0.88);
  border: 3px solid rgba(91, 139, 255, 0.58);
  outline: 0;
}

.profile-claim-form__fields input::placeholder {
  color: #071962;
  opacity: 0.88;
}

.profile-claim-form__submit {
  position: absolute;
  right: 23.4%;
  bottom: 18.3%;
  left: 23.4%;
  display: grid;
  place-items: center;
  height: 12%;
  padding: 0;
  color: #ffffff;
  font-size: clamp(22px, 4.8vw, 45px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
  text-shadow:
    2px 0 0 #000000,
    -2px 0 0 #000000,
    0 2px 0 #000000,
    0 -2px 0 #000000,
    0 4px 0 rgba(0, 0, 0, 0.35);
}

.profile-claim-form--pickup .profile-claim-form__submit {
  bottom: 23%;
}

.profile-claim-form__deadline,
.profile-claim-form__notice {
  position: absolute;
  right: 8.5%;
  left: 8.5%;
  margin: 0;
  color: #0714a8;
  font-size: clamp(12px, 2.55vw, 24px);
  font-weight: 900;
  line-height: 1.22;
  text-align: center;
}

.profile-claim-form__deadline {
  bottom: 9.2%;
}

.profile-claim-form__notice {
  bottom: 4.9%;
  color: #0058ff;
}

.profile-claim-form--pickup .profile-claim-form__deadline {
  bottom: 11%;
}

.profile-claim-form--pickup .profile-claim-form__notice {
  display: none;
}

.profile-footer-actions {
  position: absolute;
  right: 3.8%;
  bottom: 3.1%;
  left: 3.8%;
  display: grid;
  grid-template-columns: 1fr 1.45fr 1fr;
  align-items: center;
  justify-items: center;
  gap: 2%;
}

@media (min-aspect-ratio: 3 / 4) {
  .profile-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
