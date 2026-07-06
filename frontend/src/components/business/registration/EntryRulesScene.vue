<script setup lang="ts">
import logoUrl from '@/assets/image/logo.png'
import contactDialogButtonUrl from '@/assets/image/common/buttom-bg.png'
import contactDialogBgUrl from '@/assets/image/common/pop-up-bg.png'
import ruleActionButtonUrl from '@/assets/image/common/buttom-bg-5.png'
import confirmButtonUrl from '@/assets/image/common/buttom-bg-2.png'
import ruleBgUrl from '@/assets/image/common/login_bg.png'
import ruleInfoBgLoggedInUrl from '@/assets/image/rule/rule-info-bg-2.png'
import ruleInfoBgUrl from '@/assets/image/rule/rule-info-bg.png'
import ruleTitleUrl from '@/assets/image/rule/rule-title.png'
import { computed, nextTick, onMounted, shallowRef, useTemplateRef } from 'vue'
import { useRouter } from 'vue-router'

import { useAuthStore } from '@/stores/auth'

interface Props {
  confirmTo?: string
  confirmMode?: 'push' | 'smart-back'
  declareTo?: string
  contentMode?: 'full' | 'lottery'
}

const props = withDefaults(defineProps<Props>(), {
  confirmTo: '/login',
  confirmMode: 'push',
  declareTo: '/registration/more-available?from=rules',
  contentMode: 'full',
})

const router = useRouter()
const authStore = useAuthStore()
const accepted = shallowRef(false)
const hasReadToEnd = shallowRef(false)
const showContactDialog = shallowRef(false)
const rulesContent = useTemplateRef<HTMLDivElement>('rulesContent')
const requiresReadAgreement = computed(() => authStore.isLoggedIn)
const ruleInfoBg = computed(() => (requiresReadAgreement.value ? ruleInfoBgLoggedInUrl : ruleInfoBgUrl))
const isLotteryRulesMode = computed(() => props.contentMode === 'lottery')
const shouldShowReadAgreement = computed(() => requiresReadAgreement.value && !isLotteryRulesMode.value)

onMounted(() => {
  void nextTick(updateRuleScrollProgress)
})

function go(to: string) {
  void router.push(to)
}

function confirmLoggedInRules() {
  if (props.confirmMode !== 'smart-back') {
    go(props.confirmTo)
    return
  }

  const backPath = window.history.state?.back
  if (!backPath || isLoginPath(backPath)) {
    void router.replace('/home')
    return
  }

  router.back()
}

function isLoginPath(path: unknown) {
  return typeof path === 'string' && (path === '/login' || path.startsWith('/login?'))
}

function confirmRules() {
  if (!requiresReadAgreement.value) {
    go('/login')
    return
  }

  if (shouldShowReadAgreement.value && (!hasReadToEnd.value || !accepted.value)) {
    return
  }

  confirmLoggedInRules()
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
            <article class="entry-rules-card__rules-text" aria-label="活动规则完整内容">
              <section v-if="!isLotteryRulesMode" class="entry-rules-card__section">
                <h2>一、活动主题</h2>
                <p class="entry-rules-card__theme">《像素筑梦，随心绘趣》</p>
                <p><strong>内容规范：</strong>作品需积极健康，符合公序良俗及HPE企业文化，拒绝低俗、暴力或敏感题材。</p>
                <p>
                  <strong>主题诠释：</strong>以【像素风】【研学】【科技】【未来】为核心，利用传统方式和科技手段，构建自己想象中的未来世界。创作内容需和 HPE 品牌 Logo、品牌文化或品牌颜色有关。
                </p>
              </section>

              <section class="entry-rules-card__section">
                <h2>{{ isLotteryRulesMode ? '一' : '二' }}、活动时间</h2>
                <p v-if="!isLotteryRulesMode"><strong>1. 上传作品、投票、游戏挑战时间：</strong><span>6月26日9:00-7月9日17:00</span></p>
                <p><strong>{{ isLotteryRulesMode ? '1' : '2' }}. 抽奖时间：</strong>【手有余香奖】和【逐梦乐园奖】将于<span>7月10日9:00开启</span>；</p>
                <p>
                  <strong>{{ isLotteryRulesMode ? '2' : '3' }}. 抽奖结果公布时间：</strong>【手有余香奖】和【逐梦乐园奖】中奖结果将在<span>7月10日17:00</span>在页面内公示。
                </p>
              </section>

              <section v-if="isLotteryRulesMode" class="entry-rules-card__section">
                <h2>二、抽奖资格</h2>
                <p><strong>1. 手有余香奖：</strong>为他人投票即可获得参与资格，投票次数越多，中奖率越高</p>
                <p><strong>2. 逐梦乐园奖：</strong>同时参加才艺大赛、线上小游戏，并为他人投票可获得参与资格</p>
              </section>

              <section v-if="!isLotteryRulesMode" class="entry-rules-card__section">
                <h2>三、报名条件</h2>
                <p>1. HPE中国在职的正式员工及实习生；</p>
                <p>2. 本次报名以员工号和邮箱为校验条件；</p>
                <p>3. 参赛者需要以家庭为单位参与报名，一个员工号只能绑定一名员工或一名子女，多子女家庭需提交证明材料申请多个名额。</p>
              </section>

              <section v-if="!isLotteryRulesMode" class="entry-rules-card__section">
                <h2>四、才艺大赛</h2>
                <p><strong>1. 传统赛道：</strong>传统纸质手绘、书法或数字绘画软件的原创作品，格式支持 JPG/JPEG/PNG，文件≤20MB；</p>
                <p>
                  <strong>2. AI赛道：</strong>使用AIGC工具，通过提示词生成的艺术作品，包括但不限于图片、视频、音频，格式支持 JPG/JPEG/PNG/MP3/MP4，文件≤20MB，推荐但不限于以下工具：豆包、腾讯元宝、即梦、可灵、小云雀、哩布哩布；
                </p>
                <p>
                  <strong>3. 提交作品：</strong>本次才艺大赛共分为四个赛道，分别是儿童组传统创作、儿童组AI创作、员工组传统创作、员工组AI创作，每个账号只可在一个赛道上传一幅作品；
                </p>
                <p><strong>4. 投票规则：</strong>每位参赛者每天登录可获得5票，且最多一天给一副作品投3票；</p>
                <p>
                  <strong>5. 获奖规则：</strong>各赛道前15名将获得【才艺大赛奖】奖品一份，已上传作品但未获得【才艺大赛奖】且在游戏挑战中未获奖的参与者将获得【阳光普照奖】一份。
                </p>
              </section>

              <section v-if="!isLotteryRulesMode" class="entry-rules-card__section">
                <h2>五、游戏挑战</h2>
                <p>
                  <strong>1. 游戏玩法：</strong>控制小人在未来城市的街头奔跑，左右移动拾取道具，躲避障碍；奔跑的距离越长，得分越多，奔跑的速度会越来越快；拾到道具可完成加速、无敌、加分等奖励；碰到障碍三次则游戏结束。具体玩法可看游戏页面的【游戏规则】。
                </p>
                <p><strong>2. 获奖规则：</strong>活动结束后排行榜前10的可获得【线上小游戏奖】一份。</p>
              </section>

              <section v-if="!isLotteryRulesMode" class="entry-rules-card__section">
                <h2>六、个人中心</h2>
                <p>
                  <strong>1. </strong>个人中心包括【我的作品】、【抽奖中心】、【我的奖品】，【我的作品】可以查看自己的作品投票情况，调整作品信息；【抽奖中心】可以抽取手有余香奖和逐梦乐园奖；【我的奖品】可以查看自己的获奖情况；
                </p>
                <p><strong>2. 阳光普照奖：</strong>同时参加才艺大赛和线上小游戏，且两项活动均未获奖的参赛者，可领取阳光普照奖一份；</p>
                <p>
                  <strong>3. 手有余香奖：</strong>为他人投票即可获得参与资格，投票次数越多，中奖率越高，<span>7月10日9:00</span>参与抽奖，抽中自动获得；
                </p>
                <p>
                  <strong>4. 逐梦乐园奖：</strong>同时参加才艺大赛、线上小游戏，并为他人投票可获得参与资格，<span>7月10日9:00</span>参与抽奖，抽中自动获得，奖品兑奖有效期至<span>2027年7月31日</span>；
                </p>
                <p>
                  <strong>5. 奖品领取：</strong>员工需在个人中心页、选择奖品领取方式并填写相应的信息，信息提交日期截止<span>7月10日17:00</span>。
                </p>
                <p>本活动最终解释权归HPE项目组所有，如有疑问请咨询（hpechina.employeecommunications@hpe.com），工作人员将尽快为您答复。</p>
              </section>
            </article>
          </div>

          <label
            v-if="shouldShowReadAgreement"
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

        <div v-if="authStore.isLoggedIn && !isLotteryRulesMode" class="entry-rules-card__actions">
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
  width: clamp(80px, 15vw, 172px);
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
  padding-right: clamp(24px, 10vw, 150px);
  padding-left: clamp(24px, 10vw, 150px);
  transform: translateY(clamp(-22px, -2.2dvh, -10px));
}

.entry-rules-card__title {
  position: relative;
  z-index: 2;
  width: min(calc(var(--stage-width) * 0.4), 413px);
  aspect-ratio: 413 / 162;
  margin-bottom: clamp(-48px, -5vw, -26px);
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.entry-rules-card--logged-in .entry-rules-card__title {
  width: min(calc(var(--stage-width) * 0.4), 413px);
  margin-bottom: clamp(-51px, -11vw, -26px);
}

.entry-rules-card__popup {
  position: relative;
  z-index: 1;
  width: 100%;
  aspect-ratio: 649 / 860;
  margin-top: clamp(6px, 1vw, 14px);
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
}

.entry-rules-card--logged-in .entry-rules-card__popup {
  width: 100%;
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
  font-size: clamp(17px, calc(var(--stage-width) * 0.032), 31px);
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

.entry-rules-card__rules-text {
  display: grid;
  gap: clamp(11px, calc(var(--stage-width) * 0.021), 20px);
  padding: 0 1.2% clamp(12px, 2vw, 20px) 0;
  color: #000000;
  font-size: clamp(16px, calc(var(--stage-width) * 0.032), 30px);
  font-weight: 500;
  line-height: 1.28;
  letter-spacing: 0;
  overflow-wrap: anywhere;
  white-space: normal;
}

.entry-rules-card__section {
  display: grid;
  gap: clamp(3px, calc(var(--stage-width) * 0.007), 7px);
}

.entry-rules-card__section h2 {
  margin: 0;
  color: #006fff;
  font-size: 1.08em;
  font-weight: 900;
  line-height: 1.16;
}

.entry-rules-card__section p {
  margin: 0;
  min-width: 0;
  overflow-wrap: anywhere;
  white-space: normal;
}

.entry-rules-card__section strong {
  font-weight: 900;
  white-space: normal;
}

.entry-rules-card__section span {
  color: #006fff;
  white-space: normal;
}

.entry-rules-card__theme {
  font-weight: 900;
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
  width: min(calc(var(--stage-width) * 0.7), 659px);
  aspect-ratio: 680 / 120;
  margin-top: clamp(18px, 3.4vw, 32px);
  padding: 0;
  color: #ffffff;
  cursor: pointer;
  font-size: clamp(25px, calc(var(--stage-width) * 0.05), 48px);
  font-weight: 900;
  line-height: 1;
  background-color: transparent;
  background-position: center;
  background-repeat: no-repeat;
  background-size: 100% 100%;
  border: 0;
}

.entry-rules-card--logged-in .entry-rules-card__confirm {
  width: min(calc(var(--stage-width) * 0.7), 659px);
  margin-top: clamp(10px, 2.4vw, 22px);
}

.entry-rules-card__actions {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: clamp(14px, 3vw, 30px);
  width: min(calc(var(--stage-width) * 0.8), 570px);
  margin-top: clamp(14px, 2.8vw, 26px);
}

.entry-rules-card__minor-button {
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
  width: min(calc(var(--stage-width) * 0.7), 659px);
  aspect-ratio: 649 / 653;
  padding: 15.5% 10%;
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
  font-size: clamp(19px, calc(var(--stage-width) * 0.037), 34px);
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: 0;
}

.contact-dialog__email {
  max-width: 100%;
  margin: 0;
  color: #064cff;
  font-size: clamp(17px, calc(var(--stage-width) * 0.0345), 32px);
  font-weight: 900;
  line-height: 1.12;
  letter-spacing: 0;
  overflow-wrap: anywhere;
}

.contact-dialog__button {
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

.contact-dialog__button:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.contact-dialog__button:active {
  transform: translateX(-50%) translateY(2px) scale(0.99);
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
