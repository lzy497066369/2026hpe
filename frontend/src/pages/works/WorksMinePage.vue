<script setup lang="ts">
import { computed, onMounted, reactive, shallowRef } from 'vue'
import { useRouter } from 'vue-router'

import bgUrl from '@/assets/image/talent-competition/bg.png'
import logoUrl from '@/assets/image/logo.png'
import returnButtonUrl from '@/assets/image/talent-competition/return-buttom.png'
import { useActivityStore } from '@/stores/activity'
import type { WorkItem } from '@/types/work'
import { goBack as navigateBack } from '@/utils/navigation'

const router = useRouter()
const activityStore = useActivityStore()
const editingId = shallowRef('')
const saving = shallowRef(false)

const editForm = reactive({
  title: '',
  description: '',
  toolName: '',
  promptText: '',
})

const works = computed(() => activityStore.works)
const editingWork = computed(() => works.value.find((item) => item.id === editingId.value) ?? null)

onMounted(() => {
  void activityStore.loadMyWorks()
})

function beginEdit(work: WorkItem) {
  editingId.value = work.id
  editForm.title = work.title
  editForm.description = work.description
  editForm.toolName = work.toolName ?? ''
  editForm.promptText = work.promptText ?? ''
}

async function submitEdit() {
  if (!editingWork.value) {
    return
  }

  saving.value = true
  try {
    await activityStore.updateMyWork({
      workId: editingWork.value.id,
      title: editForm.title,
      description: editForm.description,
      toolName: editForm.toolName,
      promptText: editForm.promptText,
    })
    editingId.value = ''
  } finally {
    saving.value = false
  }
}

function goBack() {
  navigateBack(router)
}
</script>

<template>
  <main class="my-works-page">
    <section class="my-works-stage" :style="{ backgroundImage: `url(${bgUrl})` }">
      <header class="my-works-header">
        <img class="my-works-header__logo" :src="logoUrl" alt="HPE" />
      </header>

      <section class="my-works-panel">
        <h1>我的作品</h1>
        <p v-if="works.length === 0" class="my-works-empty">还没有已提交作品，先去上传一份吧。</p>

        <article v-for="work in works" :key="work.id" class="my-works-card">
          <div class="my-works-card__meta">
            <strong>{{ work.title }}</strong>
            <span>{{ work.type === 'ai' ? 'AI 创作' : '传统创作' }} · {{ work.group === 'children' ? '儿童组' : '员工组' }}</span>
            <span>审核状态：{{ work.auditStatus }}</span>
            <span>票数：{{ work.voteCount }}</span>
          </div>
          <button type="button" class="my-works-card__button" @click="beginEdit(work)">编辑</button>
        </article>

        <form v-if="editingWork" class="my-works-editor" @submit.prevent="submitEdit">
          <h2>编辑作品</h2>
          <input v-model="editForm.title" placeholder="作品标题" required />
          <textarea v-model="editForm.description" placeholder="作品描述" />
          <input v-if="editingWork.type === 'ai'" v-model="editForm.toolName" placeholder="创作工具" />
          <textarea v-if="editingWork.type === 'ai'" v-model="editForm.promptText" placeholder="提示词" />
          <button type="submit" :disabled="saving">{{ saving ? '保存中...' : '保存修改' }}</button>
        </form>
      </section>

      <button class="my-works-return" type="button" @click="goBack">
        <img :src="returnButtonUrl" alt="返回" />
      </button>
    </section>
  </main>
</template>

<style scoped>
.my-works-page {
  display: grid;
  height: 100dvh;
  overflow: hidden;
  background: linear-gradient(180deg, #006bff 0%, #1bb2ff 58%, #68dfff 100%);
}

.my-works-stage {
  --stage-width: min(100vw, 941px);
  position: relative;
  width: var(--stage-width);
  height: 100dvh;
  margin: 0 auto;
  overflow: hidden;
  background-position: center;
  background-repeat: no-repeat;
  background-size: cover;
}

.my-works-header {
  padding: clamp(24px, 4.8vw, 45px) clamp(24px, 4.6vw, 43px) 0;
}

.my-works-header__logo {
  width: clamp(80px, 15vw, 172px);
}

.my-works-panel {
  display: grid;
  gap: 14px;
  width: min(88%, 720px);
  margin: 24px auto 0;
  padding: 20px;
  background: rgba(255, 247, 217, 0.95);
  border: 4px solid #071962;
  border-radius: 20px;
}

.my-works-card {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  align-items: center;
  padding: 14px;
  background: #fff;
  border: 2px solid #071962;
  border-radius: 14px;
}

.my-works-card__meta {
  display: grid;
  gap: 4px;
}

.my-works-card__button,
.my-works-editor button {
  min-height: 42px;
  padding: 0 16px;
  color: #ffffff;
  font-weight: 900;
  cursor: pointer;
  background: #ffd94a;
  border: 2px solid #071962;
  border-radius: 10px;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-works-card__button:hover,
.my-works-editor button:hover,
.my-works-return:hover {
  filter: brightness(1.04) drop-shadow(0 8px 14px rgba(0, 68, 255, 0.2));
}

.my-works-card__button:active,
.my-works-editor button:active,
.my-works-return:active {
  transform: translateY(2px) scale(0.99);
}

.my-works-editor {
  display: grid;
  gap: 10px;
  padding-top: 10px;
}

.my-works-editor input,
.my-works-editor textarea {
  width: 100%;
  box-sizing: border-box;
  padding: 12px;
  border: 2px solid rgba(18, 101, 255, 0.28);
  border-radius: 12px;
}

.my-works-return {
  position: absolute;
  right: 24%;
  bottom: 5%;
  width: 52%;
  padding: 0;
  background: transparent;
  border: 0;
  cursor: pointer;
  transition:
    filter 180ms ease,
    transform 180ms ease;
}

.my-works-return img {
  display: block;
  width: 100%;
}
</style>
