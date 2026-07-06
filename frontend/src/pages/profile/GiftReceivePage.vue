<script setup lang="ts">
import { computed, onMounted, shallowRef, useTemplateRef, watch } from 'vue'
import { useRouter } from 'vue-router'
import { Cascader, Popup } from 'vant'
import type { AreaOption } from '@/constants/chinaAreaOptions'

import logoUrl from '@/assets/image/logo.png'
import bgUrl from '@/assets/image/common/work-page-bg.png'
import returnButtonUrl from '@/assets/image/common/buttom-bg-4.png'
import confirmButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import panelBgUrl from '@/assets/image/mine/lingqu-bg.png'
import titleUrl from '@/assets/image/mine/lingpinjieshoufangshi-title.png'
import { chinaAreaOptions } from '@/constants/chinaAreaOptions'
import { useStableInputFocus } from '@/composables/useStableInputFocus'
import { useStableViewport } from '@/composables/useStableViewport'
import { useActivityStore } from '@/stores/activity'
import { buildShippingAddress, parseShippingAddress } from '@/utils/shippingAddress'
import { getAppErrorMessage, showAppError, showAppSuccess } from '@/utils/message'

const router = useRouter()
const activityStore = useActivityStore()
const pageRef = useTemplateRef<HTMLElement>('page')
const isSubmitting = shallowRef(false)
const shouldShowAreaPicker = shallowRef(false)
const selectedAreaCode = shallowRef('')
const selectedAreaLabels = shallowRef<string[]>([])
const detailedAddress = shallowRef('')
const pickupAddressOptions = [
  { label: '7.16 北京-望京', value: '7.16 北京-望京' },
  { label: '7.16广州', value: '7.16广州' },
  { label: '7.24北京-盈科', value: '7.24北京-盈科' },
  { label: '7.24上海', value: '7.24上海' },
  { label: '7.24大连', value: '7.24大连' },
] as const
const defaultPickupAddress = pickupAddressOptions[0].value
const isShippingClaim = computed(() => activityStore.profileForm.claimType === 'shipping')
const isPickupClaim = computed(() => activityStore.profileForm.claimType === 'pickup')
const savedClaimRecord = computed(() => activityStore.prizeRecords.find((record) => record.claimType))
const savedClaimType = computed(() => activityStore.profileSummary?.claimType ?? savedClaimRecord.value?.claimType)
const selectedClaimTypeLabel = computed(() => {
  if (savedClaimType.value === 'shipping') {
    return '邮寄'
  }

  if (savedClaimType.value === 'pickup') {
    return '现场领取'
  }

  return '未选择'
})
const selectedAreaLabel = computed(() => selectedAreaLabels.value.join(' / '))
const areaFieldNames = {
  text: 'label',
  value: 'code',
  children: 'children',
}
const { viewportStyle } = useStableViewport()

useStableInputFocus(pageRef)

onMounted(() => {
  void activityStore.bootstrap().finally(() => {
    syncClaimTypeFromServer()
    syncClaimDefaults()
  })
})

watch(
  () => [activityStore.profileSummary, activityStore.loginForm.employeeNo],
  () => syncClaimDefaults(),
  { immediate: true },
)

watch(
  savedClaimType,
  () => syncClaimTypeFromServer(),
  { immediate: true },
)

watch(
  () => activityStore.profileForm.receiverAddress,
  (address) => syncShippingAddressFields(address),
  { immediate: true },
)

function syncClaimTypeFromServer() {
  const record = savedClaimRecord.value

  if (activityStore.profileSummary?.claimType) {
    activityStore.profileForm.claimType = activityStore.profileSummary.claimType
    activityStore.profileForm.receiverName = activityStore.profileSummary.receiverName ?? activityStore.profileForm.receiverName
    activityStore.profileForm.receiverPhone = activityStore.profileSummary.receiverPhone ?? activityStore.profileForm.receiverPhone
    activityStore.profileForm.receiverAddress = activityStore.profileSummary.receiverAddress ?? activityStore.profileForm.receiverAddress
    activityStore.profileForm.pickupName = activityStore.profileSummary.pickupName ?? activityStore.profileForm.pickupName
    activityStore.profileForm.pickupPhone = activityStore.profileSummary.pickupPhone ?? activityStore.profileForm.pickupPhone
    activityStore.profileForm.pickupEmployeeNo = activityStore.profileSummary.pickupEmployeeNo ?? activityStore.profileForm.pickupEmployeeNo
    activityStore.profileForm.pickupAddress = activityStore.profileSummary.pickupAddress ?? activityStore.profileForm.pickupAddress
    activityStore.profileForm.pickupRemark = activityStore.profileSummary.pickupRemark ?? activityStore.profileForm.pickupRemark
    return
  }

  if (!record) {
    return
  }

  activityStore.profileForm.claimType = record.claimType ?? activityStore.profileForm.claimType
  activityStore.profileForm.receiverName = record.receiverName ?? activityStore.profileForm.receiverName
  activityStore.profileForm.receiverPhone = record.receiverPhone ?? activityStore.profileForm.receiverPhone
  activityStore.profileForm.receiverAddress = record.receiverAddress ?? activityStore.profileForm.receiverAddress
  activityStore.profileForm.pickupName = record.pickupName ?? activityStore.profileForm.pickupName
  activityStore.profileForm.pickupPhone = record.pickupPhone ?? activityStore.profileForm.pickupPhone
  activityStore.profileForm.pickupEmployeeNo = record.pickupEmployeeNo ?? activityStore.profileForm.pickupEmployeeNo
  activityStore.profileForm.pickupAddress = record.pickupAddress ?? activityStore.profileForm.pickupAddress
  activityStore.profileForm.pickupRemark = record.pickupRemark ?? activityStore.profileForm.pickupRemark
}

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

  if (!activityStore.profileForm.pickupAddress) {
    activityStore.profileForm.pickupAddress = defaultPickupAddress
  }
}

function syncShippingAddressFields(address?: string) {
  const parsed = parseShippingAddress(address)
  selectedAreaLabels.value = parsed.region
  selectedAreaCode.value = findAreaCodeByLabels(parsed.region)
  detailedAddress.value = parsed.detail
}

function findAreaCodeByLabels(labels: string[]) {
  if (labels.length !== 3) {
    return ''
  }

  const province = chinaAreaOptions.find((item) => item.label === labels[0])
  const city = province?.children?.find((item) => item.label === labels[1])
  const area = city?.children?.find((item) => item.label === labels[2])

  return area?.code ?? ''
}

function confirmAreaSelection(payload: { selectedOptions: AreaOption[] }) {
  const selectedOptions = payload.selectedOptions
  selectedAreaLabels.value = selectedOptions.map((item) => item.label)
  selectedAreaCode.value = selectedOptions.at(-1)?.code ?? ''
  shouldShowAreaPicker.value = false
}

function syncReceiverAddressForSubmit() {
  activityStore.profileForm.receiverAddress = buildShippingAddress(selectedAreaLabels.value, detailedAddress.value)
}

function syncPickupAddressForSubmit() {
  activityStore.profileForm.pickupAddress = activityStore.profileForm.pickupAddress || defaultPickupAddress
}

async function submitClaimForm() {
  const claimType = activityStore.profileForm.claimType

  if (!claimType) {
    showAppError('请选择礼品接收方式')
    return
  }

  if (isShippingClaim.value && selectedAreaLabels.value.length !== 3) {
    showAppError('请选择省市区')
    return
  }

  if (isShippingClaim.value && !detailedAddress.value.trim()) {
    showAppError('请输入详细地址')
    return
  }

  isSubmitting.value = true

  try {
    if (isShippingClaim.value) {
      syncReceiverAddressForSubmit()
    } else {
      syncPickupAddressForSubmit()
    }

    const payload = {
      claimType,
      receiverName: activityStore.profileForm.receiverName,
      receiverPhone: activityStore.profileForm.receiverPhone,
      receiverAddress: activityStore.profileForm.receiverAddress,
      pickupName: activityStore.profileForm.pickupName ?? '',
      pickupPhone: activityStore.profileForm.pickupPhone ?? '',
      pickupEmployeeNo: activityStore.profileForm.pickupEmployeeNo ?? '',
      pickupAddress: activityStore.profileForm.pickupAddress ?? '',
      pickupRemark: activityStore.profileForm.pickupRemark ?? '',
    }

    await activityStore.saveProfile(payload)

    const latestPrizeRecords = await activityStore.loadMyPrizes()
    const claimableRecords = latestPrizeRecords.filter((record) => record.id)

    await Promise.all(
      claimableRecords.map((record) => activityStore.submitPrizeClaimByRecordId(record.id, payload)),
    )
    await Promise.all([
      activityStore.loadProfileSummary(),
      activityStore.loadMyPrizes(),
    ])
    syncClaimTypeFromServer()

    showAppSuccess(isShippingClaim.value ? '邮寄信息已保存' : '现场领取信息已保存')
  } catch (error) {
    showAppError(getAppErrorMessage(error, '信息保存失败，请稍后重试'))
  } finally {
    isSubmitting.value = false
  }
}

function goBack() {
  void router.back()
}
</script>

<template>
  <main
    ref="page"
    class="gift-receive-page"
    aria-label="礼品接收方式"
    :style="{ ...viewportStyle, backgroundImage: `url(${bgUrl})` }"
  >
    <section class="gift-receive-stage">
      <header class="gift-receive-header">
        <img class="gift-receive-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <img class="gift-receive-title" :src="titleUrl" alt="礼品接收方式" />
      <p class="gift-receive-selected">已选择方式：{{ selectedClaimTypeLabel }}</p>
      <form class="gift-receive-panel" :style="{ backgroundImage: `url(${panelBgUrl})` }" @submit.prevent="submitClaimForm">
        <h1 class="gift-receive-panel__title">礼品接收方式</h1>

        <div class="gift-receive-methods" role="radiogroup" aria-label="礼品接收方式">
          <label class="gift-receive-method">
            <input v-model="activityStore.profileForm.claimType" type="radio" value="shipping" />
            <span>邮寄</span>
          </label>
          <label class="gift-receive-method">
            <input v-model="activityStore.profileForm.claimType" type="radio" value="pickup" />
            <span>现场领取</span>
          </label>
        </div>

        <div class="gift-receive-fields">
          <h2 class="gift-receive-section-title">领取信息</h2>
          <template v-if="isShippingClaim">
            <input v-model="activityStore.profileForm.receiverName" placeholder="请输入姓名" />
            <input v-model="activityStore.profileForm.receiverPhone" inputmode="tel" placeholder="请输入电话" />
            <button
              class="gift-receive-area-trigger"
              type="button"
              :aria-label="selectedAreaLabel || '请选择省、市、区和街道'"
              @click="shouldShowAreaPicker = true"
            >
              <span class="gift-receive-area-trigger__text" :class="{ 'gift-receive-area-trigger__text--placeholder': !selectedAreaLabel }">
                {{ selectedAreaLabel || '请选择省、市、区和街道' }}
              </span>
              <span class="gift-receive-area-trigger__arrow" aria-hidden="true"></span>
            </button>
            <input v-model="detailedAddress" placeholder="请输入详细地址" />
          </template>
          <template v-else-if="isPickupClaim">
            <input v-model="activityStore.profileForm.pickupName" placeholder="请输入姓名" readonly aria-readonly="true" />
            <input v-model="activityStore.profileForm.pickupEmployeeNo" placeholder="请输入员工号" readonly aria-readonly="true" />
            <h2 class="gift-receive-section-title">请选择领取地址</h2>
            <div class="gift-receive-pickup-options" role="radiogroup" aria-label="领取地址">
              <label
                v-for="option in pickupAddressOptions"
                :key="option.value"
                class="gift-receive-pickup-option"
              >
                <input v-model="activityStore.profileForm.pickupAddress" type="radio" :value="option.value" />
                <span>{{ option.label }}</span>
              </label>
            </div>
          </template>
          <p v-else class="gift-receive-empty-tip">请选择邮寄或现场领取后填写信息</p>
          <button
            class="gift-receive-submit"
            type="submit"
            :style="{ backgroundImage: `url(${confirmButtonUrl})` }"
            :disabled="isSubmitting"
            aria-label="确定"
          >
            确定
          </button>
          <p class="gift-receive-deadline">*礼品接收方式填写时间截止到7月10日，<br />请在规定时间内提交信息</p>
          <p class="gift-receive-usage-note">*此信息只作为HPE邮寄礼品使用</p>
        </div>

      </form>

      <Popup v-model:show="shouldShowAreaPicker" round position="bottom">
        <Cascader
          v-model="selectedAreaCode"
          title="请选择省市区"
          :options="chinaAreaOptions"
          :field-names="areaFieldNames"
          @close="shouldShowAreaPicker = false"
          @finish="confirmAreaSelection"
        />
      </Popup>

      <button class="gift-receive-back" type="button" :style="{ backgroundImage: `url(${returnButtonUrl})` }" @click="goBack">
        返回
      </button>
    </section>
  </main>
</template>

<style scoped>
.gift-receive-page {
  --gift-receive-height: var(--stable-viewport-height, 100dvh);

  position: fixed;
  inset: 0;
  display: grid;
  width: var(--stable-viewport-width, 100vw);
  height: var(--gift-receive-height);
  overflow: hidden;
  overscroll-behavior: none;
  background: linear-gradient(180deg, #0074ff 0%, #21adff 58%, #0b75d9 100%);
  background-position: center center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.gift-receive-stage {
  --stage-width: min(var(--stable-viewport-width, 100vw), 941px);

  position: relative;
  width: var(--stage-width);
  height: var(--gift-receive-height);
  margin: 0 auto;
  overflow: hidden;
}

.gift-receive-header {
  position: absolute;
  top: clamp(24px, 4.8vw, 45px);
  left: clamp(24px, 4.6vw, 43px);
  z-index: 2;
}

.gift-receive-header__logo {
  display: block;
  width: clamp(80px, 15vw, 172px);
  user-select: none;
  -webkit-user-drag: none;
}

.gift-receive-title {
  z-index: 2;
  display: block;
  width: min(60%, 520px);
  height: auto;
  padding-top: 9.5%;
  margin: 0 auto clamp(8px, 1.8vh, 18px);
  user-select: none;
  -webkit-user-drag: none;
}

.gift-receive-panel {
  position: relative;
  margin: 2vh auto;
  width: 80%;
  aspect-ratio: 620 / 823;
  box-sizing: border-box;
  padding: 8.7% 8.8% 3.8%;
  color: #071962;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.gift-receive-panel__title {
  margin: 0 0 4.8%;
  color: #071962;
  font-size: clamp(24px, calc(var(--stage-width) * 0.052), 49px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
}

.gift-receive-selected {
  margin: 0 auto clamp(8px, 1.5vh, 16px);
  color: #fff;
  font-size: clamp(14px, calc(var(--stage-width) * 0.028), 26px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
}

.gift-receive-methods {
  width: 100%;
  margin: 0 auto 5.5%;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8%;
}

.gift-receive-method {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: clamp(8px, calc(var(--stage-width) * 0.017), 16px);
  color: #071962;
  font-size: clamp(14px, calc(var(--stage-width) * 0.027), 25px);
  font-weight: 900;
}

.gift-receive-method input {
  width: clamp(18px, calc(var(--stage-width) * 0.038), 36px);
  height: clamp(18px, calc(var(--stage-width) * 0.038), 36px);
  accent-color: #1c57ff;
}

.gift-receive-section-title {
  display: flex;
  align-items: center;
  gap: clamp(8px, calc(var(--stage-width) * 0.018), 17px);
  margin: 1.5% 0 1.8%;
  color: #1a58ff;
  font-size: clamp(13px, calc(var(--stage-width) * 0.026), 25px);
  font-weight: 900;
  line-height: 1;
  text-align: center;
}

.gift-receive-section-title::before,
.gift-receive-section-title::after {
  display: block;
  flex: 1;
  border-top: 3px dotted rgba(55, 125, 255, 0.32);
  content: '';
}

.gift-receive-fields {
  width: 100%;
  margin: 0 auto;
  display: grid;
  gap: clamp(7px, calc(var(--stage-width) * 0.012), 13px);
}

.gift-receive-fields > input,
.gift-receive-area-trigger {
  box-sizing: border-box;
  width: 100%;
  min-height: clamp(40px, calc(var(--stage-width) * 0.075), 70px);
  padding: 0 4.7%;
  color: #071962;
  font-size: clamp(14px, calc(var(--stage-width) * 0.0285), 27px);
  font-weight: 800;
  background: rgba(233, 240, 252, 0.9);
  border: 3px solid rgba(91, 139, 255, 0.5);
  outline: 0;
}

.gift-receive-area-trigger {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: clamp(12px, calc(var(--stage-width) * 0.026), 24px);
  overflow: hidden;
  cursor: pointer;
  text-align: left;
}

.gift-receive-area-trigger__text {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.gift-receive-area-trigger__text--placeholder {
  color: #071962;
  opacity: 0.88;
}

.gift-receive-area-trigger__arrow {
  flex: 0 0 auto;
  width: clamp(14px, calc(var(--stage-width) * 0.03), 28px);
  height: clamp(14px, calc(var(--stage-width) * 0.03), 28px);
  border-top: clamp(4px, calc(var(--stage-width) * 0.006), 6px) solid #1245ff;
  border-right: clamp(4px, calc(var(--stage-width) * 0.006), 6px) solid #1245ff;
  transform: rotate(45deg);
}

.gift-receive-fields > input::placeholder {
  color: #071962;
  opacity: 0.88;
}

.gift-receive-fields > input[readonly] {
  cursor: default;
  background: rgba(221, 230, 248, 0.86);
}

.gift-receive-pickup-options {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(5px, calc(var(--stage-width) * 0.007), 13px) clamp(5px, calc(var(--stage-width) * 0.007), 31px);

}

.gift-receive-pickup-option {
  display: flex;
  align-items: center;
  gap: clamp(3px, calc(var(--stage-width) * 0.005), 17px);
  color: #071962;
  font-size: clamp(12px, calc(var(--stage-width) * 0.020), 27px);
  font-weight: 900;
  line-height: 1.2;
}

.gift-receive-pickup-option input {
  width: clamp(19px, calc(var(--stage-width) * 0.039), 37px);
  min-height: auto;
  height: clamp(19px, calc(var(--stage-width) * 0.039), 37px);
  padding: 0;
  accent-color: #1c57ff;
}

.gift-receive-empty-tip {
  margin: 6% 0;
  color: #0714a8;
  font-size: clamp(14px, calc(var(--stage-width) * 0.028), 26px);
  font-weight: 900;
  line-height: 1.25;
  text-align: center;
}

.gift-receive-submit {
  display: grid;
  place-items: center;
  color: #ffffff;
  font-size: clamp(21px, calc(var(--stage-width) * 0.045), 42px);
  font-weight: 900;
  line-height: 1;
  cursor: pointer;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  padding: 3vw 0;
  background-size: 100% 100%;
  border: 0;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.gift-receive-submit:disabled {
  cursor: progress;
  opacity: 0.75;
}

.gift-receive-notice {
  position: absolute;
  right: 9%;
  left: 9%;
  margin: 0;
  color: #0714a8;
  font-size: clamp(12px, calc(var(--stage-width) * 0.024), 23px);
  font-weight: 900;
  line-height: 1.22;
  text-align: center;
}

.gift-receive-deadline,
.gift-receive-usage-note {
  margin: 0;
  color: #0714a8;
  font-size: clamp(12px, calc(var(--stage-width) * 0.024), 23px);
  font-weight: 900;
  line-height: 1.22;
  text-align: center;
}

.gift-receive-usage-note {
  margin-top: clamp(4px, calc(var(--stage-width) * 0.009), 9px);
  color: #1245ff;
  font-size: clamp(13px, calc(var(--stage-width) * 0.026), 25px);
}

.gift-receive-notice {
  bottom: 5.8%;
  color: #0058ff;
}

.gift-receive-back {
  position: absolute;
  bottom: 2vh;
  left: 20%;
  right: 20%;
  z-index: 2;
  display: grid;
  place-items: center;
  width:60%;
  aspect-ratio: 529 / 96;
  padding: 0 0 0.04em;
  color: #ffffff;
  font-size: clamp(30px, calc(var(--stage-width) * 0.068), 64px);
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

.gift-receive-submit:active,
.gift-receive-back:active {
  transform: translateY(2px) scale(0.99);
}

.gift-receive-submit:hover,
.gift-receive-back:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.gift-receive-submit:focus-visible,
.gift-receive-back:focus-visible,
.gift-receive-area-trigger:focus-visible,
.gift-receive-fields > input:focus-visible {
  outline: 3px solid #ffffff;
  outline-offset: 4px;
}

:deep(.van-popup) {
  color: #071962;
}

</style>
