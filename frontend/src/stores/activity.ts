import { defineStore } from 'pinia'
import { computed, reactive, shallowRef } from 'vue'

import type { Prize, PrizeClaimFormData } from '@/types/lottery'
import type { RegistrationAuditStatus } from '@/types/registration'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'

interface LoginForm {
  employeeNo: string
  email: string
  nickname: string
}

interface RegistrationForm {
  childrenCount: string
  materialFileName: string
}

interface WorkForm {
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName: string
  promptText: string
  fileName: string
}

interface VoteRecord {
  workId: string
  count: number
}

interface WorkDetailSnapshot {
  id: string
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName?: string
  promptText?: string
  voteCount: number
}

export const useActivityStore = defineStore('activity', () => {
  const loginForm = reactive<LoginForm>({
    employeeNo: '',
    email: '',
    nickname: '',
  })

  const registrationForm = reactive<RegistrationForm>({
    childrenCount: '',
    materialFileName: '',
  })

  const profileForm = reactive<PrizeClaimFormData>({
    claimType: 'shipping',
    receiverName: '',
    receiverPhone: '',
    receiverAddress: '',
  })

  const registrationStatus = shallowRef<RegistrationAuditStatus>('draft')
  const works = shallowRef<WorkItem[]>([])
  const selectedWork = shallowRef<WorkDetailSnapshot | null>(null)
  const votesToday = shallowRef(5)
  const voteRecords = shallowRef<VoteRecord[]>([])
  const prizes = shallowRef<Prize[]>([])
  const playedGame = shallowRef(false)

  const isLoggedIn = computed(() => loginForm.employeeNo.length > 0 && loginForm.email.length > 0)
  const canSubmitMultipleWorks = computed(() => registrationStatus.value === 'approved')
  const hasVoted = computed(() => voteRecords.value.length > 0)
  const canJoinDreamLottery = computed(() => works.value.length > 0 && playedGame.value && hasVoted.value)

  function login(payload: LoginForm) {
    loginForm.employeeNo = payload.employeeNo
    loginForm.email = payload.email
    loginForm.nickname = payload.nickname
  }

  function submitRegistration(payload: RegistrationForm) {
    registrationForm.childrenCount = payload.childrenCount
    registrationForm.materialFileName = payload.materialFileName
    registrationStatus.value = 'submitted'
  }

  function approveRegistrationForDemo() {
    registrationStatus.value = 'approved'
  }

  function submitWork(payload: WorkForm) {
    const nextWork: WorkItem = {
      id: `${Date.now()}`,
      type: payload.type,
      group: payload.group,
      title: payload.title || (payload.type === 'ai' ? 'AI 作品' : '传统作品'),
      description: payload.description,
      employeeNo: loginForm.employeeNo,
      toolName: payload.toolName,
      promptText: payload.promptText,
      auditStatus: 'submitted',
      publishStatus: 'hidden',
      voteCount: 0,
    }

    works.value = [nextWork, ...works.value]
    return nextWork
  }

  function selectWorkForDetail(payload: WorkDetailSnapshot) {
    selectedWork.value = payload
  }

  function vote(workId: string) {
    if (votesToday.value <= 0) {
      return false
    }

    const existing = voteRecords.value.find((item) => item.workId === workId)
    if (existing && existing.count >= 3) {
      return false
    }

    voteRecords.value = [
      ...voteRecords.value.filter((item) => item.workId !== workId),
      { workId, count: (existing?.count ?? 0) + 1 },
    ]
    works.value = works.value.map((item) =>
      item.id === workId ? { ...item, voteCount: item.voteCount + 1 } : item,
    )
    if (selectedWork.value?.id === workId) {
      selectedWork.value = {
        ...selectedWork.value,
        voteCount: selectedWork.value.voteCount + 1,
      }
    }
    votesToday.value -= 1
    return true
  }

  function markGamePlayed() {
    playedGame.value = true
  }

  function drawLottery(kind: 'fragrance' | 'dream') {
    const qualified = kind === 'dream' ? canJoinDreamLottery.value : hasVoted.value
    if (!qualified) {
      return null
    }

    const prize: Prize = {
      id: `${kind}-${Date.now()}`,
      name: kind === 'dream' ? '逐梦乐园奖' : '手有余香奖',
      level: kind === 'dream' ? 'dream' : 'fragrance',
    }
    prizes.value = [prize, ...prizes.value]
    return prize
  }

  function saveProfile(payload: PrizeClaimFormData) {
    profileForm.claimType = payload.claimType
    profileForm.receiverName = payload.receiverName
    profileForm.receiverPhone = payload.receiverPhone
    profileForm.receiverAddress = payload.receiverAddress
  }

  return {
    loginForm,
    registrationForm,
    profileForm,
    registrationStatus,
    works,
    selectedWork,
    votesToday,
    prizes,
    playedGame,
    isLoggedIn,
    canSubmitMultipleWorks,
    hasVoted,
    canJoinDreamLottery,
    login,
    submitRegistration,
    approveRegistrationForDemo,
    submitWork,
    selectWorkForDetail,
    vote,
    markGamePlayed,
    drawLottery,
    saveProfile,
  }
})
