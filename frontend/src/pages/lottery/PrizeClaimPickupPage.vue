<script setup lang="ts">
import { computed, reactive, shallowRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import confirmButtonUrl from '@/assets/image/common/buttom-bg-3.png'
import panelBgUrl from '@/assets/image/mine/lingqu-bg.png'
import { useActivityStore } from '@/stores/activity'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'

const router = useRouter()
const route = useRoute()
const activityStore = useActivityStore()
const isSubmitting = shallowRef(false)
const recordId = computed(() => {
  const value = route.params.recordId
  return Array.isArray(value) ? value[0] : value
})
const form = reactive({
  pickupName: activityStore.profileForm.pickupName || activityStore.profileForm.receiverName,
  pickupPhone: activityStore.profileForm.pickupPhone || activityStore.profileForm.receiverPhone,
  pickupEmployeeNo: activityStore.profileForm.pickupEmployeeNo || activityStore.loginForm.employeeNo,
  pickupRemark: activityStore.profileForm.pickupRemark ?? '',
})

async function submitPickupClaim() {
  if (!recordId.value || recordId.value === 'demo') {
    showAppError('未找到可领取的奖品记录，请先返回“我的奖品”选择中奖奖品')
    return
  }

  isSubmitting.value = true

  try {
    await activityStore.submitPrizeClaimByRecordId(recordId.value, {
      claimType: 'pickup',
      receiverName: activityStore.profileForm.receiverName,
      receiverPhone: activityStore.profileForm.receiverPhone,
      receiverAddress: activityStore.profileForm.receiverAddress,
      pickupName: form.pickupName,
      pickupPhone: form.pickupPhone,
      pickupEmployeeNo: form.pickupEmployeeNo,
      pickupRemark: form.pickupRemark,
    })
    showAppSuccess('现场领取信息已提交')
    window.setTimeout(() => {
      void router.push('/lottery/prizes')
    }, 350)
  } catch (error) {
    showAppError(getAppErrorMessage(error, '现场领取信息提交失败，请稍后重试'))
  } finally {
    isSubmitting.value = false
  }
}
</script>

<template>
  <main class="claim-page" aria-label="现场领取信息">
    <section class="claim-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="claim-header">
        <img class="claim-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <form class="claim-panel" :style="{ backgroundImage: `url(${panelBgUrl})` }" @submit.prevent="submitPickupClaim">
        <h1 class="claim-panel__title">礼品接收方式</h1>
        <p class="claim-panel__subtitle">现场领取</p>
        <label class="claim-field">
          <span>领取人</span>
          <input v-model="form.pickupName" placeholder="请输入领取人姓名" required />
        </label>
        <label class="claim-field">
          <span>联系电话</span>
          <input v-model="form.pickupPhone" inputmode="tel" placeholder="请输入手机号" required />
        </label>
        <label class="claim-field">
          <span>员工号</span>
          <input v-model="form.pickupEmployeeNo" placeholder="请输入员工号" required />
        </label>
        <label class="claim-field claim-field--area">
          <span>现场备注</span>
          <textarea v-model="form.pickupRemark" placeholder="如需代领，请填写备注" />
        </label>
        <p class="claim-panel__notice">*现场领取需核对员工号与手机号</p>
        <button
          class="claim-panel__submit"
          type="submit"
          :disabled="isSubmitting"
          :style="{ backgroundImage: `url(${confirmButtonUrl})` }"
          :aria-label="isSubmitting ? '现场领取信息提交中' : '确定现场领取信息'"
        />
      </form>
    </section>
  </main>
</template>

<style scoped>
.claim-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #0074ff 0%, #21adff 58%, #0b75d9 100%);
}

.claim-stage {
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

.claim-header {
  position: absolute;
  top: 3.3%;
  left: 5.3%;
  z-index: 2;
}

.claim-header__logo {
  display: block;
  width: calc(var(--stage-width) * 0.2);
  user-select: none;
  -webkit-user-drag: none;
}

.claim-panel {
  position: absolute;
  top: 17.1%;
  left: 17%;
  width: 65.9%;
  aspect-ratio: 620 / 634;
  box-sizing: border-box;
  padding: 5.2% 6.2% 4.8%;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.claim-panel__title {
  margin: 0;
  font-size: clamp(23px, 5.4vw, 50px);
  font-weight: 900;
  line-height: 1.1;
  text-align: center;
}

.claim-panel__subtitle {
  margin: 7.8% 0 4.5%;
  color: #1265ff;
  font-size: clamp(18px, 4vw, 38px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
}

.claim-field {
  display: grid;
  gap: clamp(4px, 1vw, 9px);
  margin-bottom: 2.8%;
}

.claim-field span {
  font-size: clamp(13px, 2.8vw, 26px);
  font-weight: 900;
}

.claim-field input,
.claim-field textarea {
  width: 100%;
  box-sizing: border-box;
  padding: 0.52em 0.75em;
  color: #071962;
  font-size: clamp(14px, 3vw, 28px);
  font-weight: 800;
  background: rgba(255, 255, 255, 0.78);
  border: 2px solid rgba(18, 101, 255, 0.28);
  border-radius: clamp(10px, 2.2vw, 20px);
  outline: 0;
}

.claim-field textarea {
  height: clamp(60px, 12.7vw, 119px);
  resize: none;
}

.claim-panel__notice {
  margin: 0;
  font-size: clamp(12px, 2.7vw, 25px);
  font-weight: 900;
  line-height: 1.2;
  text-align: center;
}

.claim-panel__notice {
  color: #1265ff;
}

.claim-panel__submit {
  position: absolute;
  right: 20%;
  bottom: 7.6%;
  left: 20%;
  height: 10.9%;
  padding: 0;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.claim-panel__submit:disabled {
  cursor: not-allowed;
  filter: grayscale(0.25) opacity(0.72);
}

@media (min-aspect-ratio: 3 / 4) {
  .claim-stage {
    --stage-width: min(calc(100dvh * 941 / 1672), 941px);
  }
}
</style>
