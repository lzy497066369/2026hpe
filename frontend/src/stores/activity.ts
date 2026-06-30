import { defineStore } from 'pinia'
import { computed, reactive, shallowRef } from 'vue'

import type { GameRecord, GameRecordPayload } from '@/types/game'
import type { LotteryQualification, Prize, PrizeClaimFormData, PrizeClaimRecord } from '@/types/lottery'
import type { RegistrationAuditStatus, RegistrationProfile, SubmitRegistrationPayload } from '@/types/registration'
import type { UploadedFileRecord } from '@/types/upload'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { submitGameRecord } from '@/services/modules/game'
import { drawLottery as drawLotteryRequest, getLotteryQualification, getMyPrizes, submitPrizeClaim } from '@/services/modules/lottery'
import { getProfileSummary, updateProfile } from '@/services/modules/profile'
import { getRegistrationProfile, getRegistrationStatus, submitRegistrationProfile } from '@/services/modules/registration'
import { submitVote } from '@/services/modules/votes'
import { getMyWorks, getWorkDetail, getWorks, submitWork as submitWorkRequest, updateWork as updateWorkRequest } from '@/services/modules/works'
import type { ProfileSummary } from '@/types/profile'

interface LoginForm {
  employeeNo: string
  email: string
  nickname: string
}

interface RegistrationForm {
  childrenCount: string
  materialFileName: string
  materialFile: UploadedFileRecord | null
  materialFiles: UploadedFileRecord[]
}

interface WorkForm {
  type: WorkType
  group: WorkGroup
  title: string
  description: string
  toolName: string
  promptText: string
  uploadedFile: UploadedFileRecord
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
  employeeNo?: string
  authorName?: string
  toolName?: string
  promptText?: string
  voteCount: number
  coverUrl?: string
  contentUrl?: string
}

interface SubmitRegistrationForm {
  applicationType?: SubmitRegistrationPayload['applicationType']
  employeeNo?: string
  email?: string
  childrenCount: string
  materialFileName: string
  materialFile: UploadedFileRecord | null
  materialFiles: UploadedFileRecord[]
}

interface MyWorkEditorPayload {
  workId: string
  title?: string
  description?: string
  toolName?: string
  promptText?: string
}

type GameSubmitStatus = 'idle' | 'submitting' | 'success' | 'failed'

const LATEST_GAME_RECORD_STORAGE_KEY = 'hpe_latest_game_record'
const GAME_RECORDS_STORAGE_KEY = 'hpe_game_records'
const PENDING_GAME_PAYLOAD_STORAGE_KEY = 'hpe_pending_game_payload'

export const useActivityStore = defineStore('activity', () => {
  const loginForm = reactive<LoginForm>({
    employeeNo: '',
    email: '',
    nickname: '',
  })

  const registrationForm = reactive<RegistrationForm>({
    childrenCount: '',
    materialFileName: '',
    materialFile: null,
    materialFiles: [],
  })

  const profileForm = reactive<PrizeClaimFormData>({
    claimType: 'shipping',
    receiverName: '',
    receiverPhone: '',
    receiverAddress: '',
    pickupName: '',
    pickupPhone: '',
    pickupEmployeeNo: '',
    pickupRemark: '',
  })

  const registrationStatus = shallowRef<RegistrationAuditStatus>('draft')
  const registrationProfile = shallowRef<RegistrationProfile | null>(null)
  const profileSummary = shallowRef<ProfileSummary | null>(null)
  const works = shallowRef<WorkItem[]>([])
  const selectedWork = shallowRef<WorkDetailSnapshot | null>(null)
  const votesToday = shallowRef(5)
  const voteRecords = shallowRef<VoteRecord[]>([])
  const prizes = shallowRef<Prize[]>([])
  const prizeRecords = shallowRef<PrizeClaimRecord[]>([])
  const lotteryQualification = shallowRef<LotteryQualification | null>(null)
  const playedGame = shallowRef(readStorageItem<GameRecord | null>(LATEST_GAME_RECORD_STORAGE_KEY, null) !== null)
  const latestGameRecord = shallowRef<GameRecord | null>(readStorageItem<GameRecord | null>(LATEST_GAME_RECORD_STORAGE_KEY, null))
  const gameRecords = shallowRef<GameRecord[]>(readStorageItem<GameRecord[]>(GAME_RECORDS_STORAGE_KEY, []))
  const pendingGamePayload = shallowRef<GameRecordPayload | null>(
    readStorageItem<GameRecordPayload | null>(PENDING_GAME_PAYLOAD_STORAGE_KEY, null),
  )
  const gameSubmitStatus = shallowRef<GameSubmitStatus>(pendingGamePayload.value ? 'failed' : 'idle')
  const isBootstrapping = shallowRef(false)
  const bootstrapFailed = shallowRef(false)

  const isLoggedIn = computed(() => loginForm.employeeNo.trim().length > 0 && loginForm.email.trim().length > 0)
  const canSubmitMultipleWorks = computed(() => registrationStatus.value === 'approved')
  const hasVoted = computed(() => voteRecords.value.length > 0)
  const canJoinDreamLottery = computed(() => lotteryQualification.value?.qualified ?? false)
  const remainingLotteryChances = computed(() => {
    const qualification = lotteryQualification.value
    if (!qualification) {
      return 0
    }

    return Math.max(qualification.chanceCount - qualification.usedCount, 0)
  })
  const rankedGameRecords = computed(() => rankGameRecords(gameRecords.value))

  function login(payload: LoginForm) {
    loginForm.employeeNo = payload.employeeNo
    loginForm.email = payload.email
    loginForm.nickname = payload.nickname
  }

  async function bootstrap() {
    if (isBootstrapping.value) {
      return
    }

    isBootstrapping.value = true
    bootstrapFailed.value = false

    try {
      await Promise.all([
        loadRegistrationProfile(),
        loadWorks(),
        loadProfileSummary(),
        loadLotteryQualification(),
        loadMyPrizes(),
      ])
    } catch {
      bootstrapFailed.value = true
    } finally {
      isBootstrapping.value = false
    }
  }

  async function loadRegistrationProfile() {
    const response = await getRegistrationProfile()
    registrationProfile.value = response.data
    registrationStatus.value = response.data.auditStatus
    loginForm.employeeNo = response.data.employeeNo || loginForm.employeeNo
    loginForm.email = response.data.email || loginForm.email
    return response.data
  }

  async function loadRegistrationStatus() {
    const response = await getRegistrationStatus()
    registrationStatus.value = response.data.auditStatus

    if (registrationProfile.value) {
      registrationProfile.value = {
        ...registrationProfile.value,
        auditStatus: response.data.auditStatus,
        auditRemark: response.data.auditRemark ?? undefined,
        submittedAt: response.data.submittedAt ?? undefined,
        reviewedAt: response.data.reviewedAt ?? undefined,
      }
    }

    return response.data
  }

  async function submitRegistration(payload: SubmitRegistrationForm) {
    const materialFiles = payload.materialFiles.length
      ? payload.materialFiles
      : payload.materialFile
        ? [payload.materialFile]
        : []

    registrationForm.childrenCount = payload.childrenCount
    registrationForm.materialFileName =
      materialFiles.map((item) => item.name).join('、') || payload.materialFileName
    registrationForm.materialFile = materialFiles[0] ?? null
    registrationForm.materialFiles = materialFiles

    loginForm.employeeNo = payload.employeeNo?.trim() || loginForm.employeeNo
    loginForm.email = payload.email?.trim() || loginForm.email

    const submitPayload: SubmitRegistrationPayload = {
      applicationType: payload.applicationType,
      employeeNo: loginForm.employeeNo,
      email: loginForm.email,
      materialFileId: materialFiles[0]?.id,
      materialFileIds: materialFiles.map((item) => item.id),
    }

    const response = await submitRegistrationProfile(submitPayload)

    registrationProfile.value = response.data
    registrationStatus.value = response.data.auditStatus
    return response.data
  }

  async function loadWorks(query?: { page?: number; pageSize?: number; group?: WorkGroup; type?: WorkType; keyword?: string; append?: boolean }) {
    const { append, ...requestQuery } = query ?? {}
    const response = await getWorks(requestQuery)
    if (append) {
      const existingIds = new Set(works.value.map((item) => item.id))
      works.value = [
        ...works.value,
        ...response.data.items.filter((item) => !existingIds.has(item.id)),
      ]
      return response.data
    }

    works.value = response.data.items
    return response.data
  }

  async function loadMyWorks(query?: { page?: number; pageSize?: number }) {
    const response = await getMyWorks(query)
    works.value = response.data.items
    return response.data
  }

  async function submitWork(payload: WorkForm) {
    const response = await submitWorkRequest({
      type: payload.type,
      group: payload.group,
      title: payload.title || (payload.type === 'ai' ? '智能创作作品' : '传统作品'),
      description: payload.description,
      contentFileId: payload.uploadedFile.id,
      toolName: payload.toolName,
      promptText: payload.promptText,
    })

    works.value = [response.data, ...works.value]
    return response.data
  }

  async function updateMyWork(payload: MyWorkEditorPayload) {
    const response = await updateWorkRequest(payload.workId, {
      title: payload.title,
      description: payload.description,
      toolName: payload.toolName,
      promptText: payload.promptText,
    })

    works.value = works.value.map((item) => (item.id === response.data.id ? response.data : item))

    if (selectedWork.value?.id === response.data.id) {
      selectedWork.value = {
        id: response.data.id,
        type: response.data.type,
        group: response.data.group,
        title: response.data.title,
        description: response.data.description,
        employeeNo: response.data.employeeNo,
        authorName: response.data.authorName,
        toolName: response.data.toolName,
        promptText: response.data.promptText,
        voteCount: response.data.voteCount,
        coverUrl: response.data.coverUrl,
        contentUrl: response.data.contentUrl,
      }
    }

    return response.data
  }

  function selectWorkForDetail(payload: WorkDetailSnapshot) {
    selectedWork.value = payload
  }

  async function loadWorkDetail(workId: string) {
    const response = await getWorkDetail(workId)
    const work = response.data
    selectedWork.value = {
      id: work.id,
      type: work.type,
      group: work.group,
      title: work.title,
      description: work.description,
      employeeNo: work.employeeNo,
      authorName: work.authorName,
      toolName: work.toolName,
      promptText: work.promptText,
      voteCount: work.voteCount,
      coverUrl: work.coverUrl,
      contentUrl: work.contentUrl,
    }
    return work
  }

  async function vote(workId: string) {
    const response = await submitVote({ workId })
    const existing = voteRecords.value.find((item) => item.workId === workId)
    voteRecords.value = [
      ...voteRecords.value.filter((item) => item.workId !== workId),
      { workId, count: (existing?.count ?? 0) + 1 },
    ]
    works.value = works.value.map((item) =>
      item.id === workId ? { ...item, voteCount: response.data.voteCount } : item,
    )
    if (selectedWork.value?.id === workId) {
      selectedWork.value = {
        ...selectedWork.value,
        voteCount: response.data.voteCount,
      }
    }
    votesToday.value = response.data.remainingVotes
    return response.data
  }

  function markGamePlayed() {
    playedGame.value = true
  }

  function persistGameState() {
    writeStorageItem(LATEST_GAME_RECORD_STORAGE_KEY, latestGameRecord.value)
    writeStorageItem(GAME_RECORDS_STORAGE_KEY, gameRecords.value)
    persistPendingGamePayload()
  }

  function persistPendingGamePayload() {
    writeStorageItem(PENDING_GAME_PAYLOAD_STORAGE_KEY, pendingGamePayload.value)
  }

  function completeGameRound(payload: GameRecordPayload) {
    playedGame.value = true
    gameSubmitStatus.value = 'idle'
    pendingGamePayload.value = payload

    const localRecord: GameRecord = {
      id: `local-${Date.now()}`,
      distance: payload.distance,
      score: payload.score,
      duration: payload.duration,
      rank: 1,
      playedAt: new Date().toISOString(),
    }

    gameRecords.value = rankGameRecords([localRecord, ...gameRecords.value])
    latestGameRecord.value = gameRecords.value.find((item) => item.id === localRecord.id) ?? localRecord
    persistGameState()

    return latestGameRecord.value
  }

  function setGameSubmitStatus(status: GameSubmitStatus) {
    gameSubmitStatus.value = status
  }

  function syncLatestGameRecord(record: GameRecord) {
    const fallbackDuration = latestGameRecord.value?.duration
    const previousRecordId = latestGameRecord.value?.id
    const syncedRecord: GameRecord = {
      ...record,
      duration: record.duration ?? fallbackDuration,
    }

    latestGameRecord.value = syncedRecord
    gameRecords.value = rankGameRecords([
      syncedRecord,
      ...gameRecords.value.filter((item) => item.id !== previousRecordId && item.id !== syncedRecord.id),
    ])
    pendingGamePayload.value = null
    persistGameState()
  }

  async function syncGameRecord(payload: GameRecordPayload) {
    pendingGamePayload.value = payload
    persistPendingGamePayload()
    setGameSubmitStatus('submitting')

    try {
      const response = await submitGameRecord(payload)
      syncLatestGameRecord({
        ...response.data,
        distance: payload.distance,
        score: payload.score,
        duration: payload.duration,
      })
      setGameSubmitStatus('success')
      persistGameState()
      return response.data
    } catch (error) {
      setGameSubmitStatus('failed')
      persistPendingGamePayload()
      throw error
    }
  }

  async function loadLotteryQualification() {
    const response = await getLotteryQualification()
    lotteryQualification.value = response.data
    return response.data
  }

  async function drawLottery(kind: 'fragrance' | 'dream') {
    const response = await drawLotteryRequest()
    if (response.data.prize) {
      prizes.value = [response.data.prize, ...prizes.value]
    }
    await loadLotteryQualification()
    return response.data
  }

  async function loadMyPrizes() {
    const response = await getMyPrizes()
    prizeRecords.value = response.data
    prizes.value = response.data
      .map((item) => item.prize)
      .filter((item): item is Prize => item !== null && item !== undefined)
    return response.data
  }

  async function loadProfileSummary() {
    const response = await getProfileSummary()
    profileSummary.value = response.data
    registrationStatus.value = response.data.registrationStatus
    return response.data
  }

  async function saveProfile(payload: PrizeClaimFormData) {
    profileForm.claimType = payload.claimType
    profileForm.receiverName = payload.receiverName
    profileForm.receiverPhone = payload.receiverPhone
    profileForm.receiverAddress = payload.receiverAddress
    profileForm.pickupName = payload.pickupName
    profileForm.pickupPhone = payload.pickupPhone
    profileForm.pickupEmployeeNo = payload.pickupEmployeeNo
    profileForm.pickupRemark = payload.pickupRemark

    const response = await updateProfile({
      name:
        (payload.claimType === 'shipping' ? payload.receiverName : payload.pickupName) ||
        profileSummary.value?.name,
      phone:
        (payload.claimType === 'shipping' ? payload.receiverPhone : payload.pickupPhone) ||
        profileSummary.value?.phone,
      address:
        (payload.claimType === 'shipping' ? payload.receiverAddress : profileSummary.value?.address) ||
        profileSummary.value?.address,
    })
    profileSummary.value = response.data
    registrationStatus.value = response.data.registrationStatus
    return response.data
  }

  async function submitPrizeClaimByRecordId(recordId: string, payload: PrizeClaimFormData) {
    profileForm.claimType = payload.claimType
    profileForm.receiverName = payload.receiverName
    profileForm.receiverPhone = payload.receiverPhone
    profileForm.receiverAddress = payload.receiverAddress
    profileForm.pickupName = payload.pickupName
    profileForm.pickupPhone = payload.pickupPhone
    profileForm.pickupEmployeeNo = payload.pickupEmployeeNo
    profileForm.pickupRemark = payload.pickupRemark

    const response = await submitPrizeClaim(recordId, payload)
    await updateProfile({
      name: profileSummary.value?.name,
      phone: payload.claimType === 'shipping' ? payload.receiverPhone : payload.pickupPhone,
      address: payload.claimType === 'shipping' ? payload.receiverAddress : profileSummary.value?.address,
    })
    await loadMyPrizes()
    return response.data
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
    prizeRecords,
    registrationProfile,
    profileSummary,
    lotteryQualification,
    playedGame,
    latestGameRecord,
    gameRecords,
    pendingGamePayload,
    gameSubmitStatus,
    isBootstrapping,
    bootstrapFailed,
    isLoggedIn,
    canSubmitMultipleWorks,
    hasVoted,
    canJoinDreamLottery,
    remainingLotteryChances,
    rankedGameRecords,
    bootstrap,
    loadRegistrationProfile,
    loadRegistrationStatus,
    login,
    submitRegistration,
    loadWorks,
    loadMyWorks,
    submitWork,
    updateMyWork,
    selectWorkForDetail,
    loadWorkDetail,
    vote,
    markGamePlayed,
    completeGameRound,
    setGameSubmitStatus,
    syncLatestGameRecord,
    syncGameRecord,
    loadLotteryQualification,
    drawLottery,
    loadMyPrizes,
    loadProfileSummary,
    saveProfile,
    submitPrizeClaimByRecordId,
  }
})

function readStorageItem<T>(key: string, fallback: T): T {
  if (typeof window === 'undefined') {
    return fallback
  }

  const raw = window.localStorage.getItem(key)
  if (!raw) {
    return fallback
  }

  try {
    return JSON.parse(raw) as T
  } catch {
    window.localStorage.removeItem(key)
    return fallback
  }
}

function writeStorageItem(key: string, value: unknown) {
  if (typeof window === 'undefined') {
    return
  }

  if (value === null) {
    window.localStorage.removeItem(key)
    return
  }

  window.localStorage.setItem(key, JSON.stringify(value))
}

function rankGameRecords(records: GameRecord[]) {
  return [...records]
    .sort((a, b) => b.score - a.score || b.distance - a.distance)
    .map((record, index) => ({
      ...record,
      rank: index + 1,
    }))
}
