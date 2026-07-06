import { defineStore } from 'pinia'
import { computed, reactive, shallowRef } from 'vue'

import type { GameRecord, GameRecordPayload } from '@/types/game'
import type { LotteryQualification, Prize, PrizeClaimFormData, PrizeClaimRecord } from '@/types/lottery'
import type { RegistrationAuditStatus, RegistrationProfile, SubmitRegistrationPayload } from '@/types/registration'
import type { UploadedFileRecord } from '@/types/upload'
import type { WorkGroup, WorkItem, WorkType } from '@/types/work'
import { limitOptionalWorkText, limitWorkText, WORK_FIELD_LIMITS } from '@/constants/workFormLimits'
import { submitGameRecord } from '@/services/modules/game'
import { drawLottery as drawLotteryRequest, getLotteryQualification, getMyPrizes, submitPrizeClaim } from '@/services/modules/lottery'
import { getProfileSummary, updateProfile } from '@/services/modules/profile'
import { getRegistrationProfile, getRegistrationStatus, submitRegistrationProfile } from '@/services/modules/registration'
import { submitVote } from '@/services/modules/votes'
import { getMyWorks, getWorkDetail, getWorks, submitWork as submitWorkRequest, updateWork as updateWorkRequest } from '@/services/modules/works'
import type { ProfileSummary } from '@/types/profile'
import { toLotterySourceType, type LotteryKind } from '@/pages/lottery/lotteryHomeState'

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
  serial?: number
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
  coverMimeType?: string
  contentUrl?: string
  contentMimeType?: string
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
const CURRENT_GAME_RECORD_STORAGE_KEY = 'hpe_current_game_record'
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

  const profileForm = reactive<PrizeClaimFormData>(createDefaultPrizeClaimForm())

  function createDefaultPrizeClaimForm(): PrizeClaimFormData {
    return {
      claimType: 'pickup',
      receiverName: '',
      receiverPhone: '',
      receiverAddress: '',
      pickupName: '',
      pickupPhone: '',
      pickupEmployeeNo: '',
      pickupAddress: '',
      pickupRemark: '',
    }
  }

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
  const lotteryQualifications = reactive<Record<LotteryKind, LotteryQualification | null>>({
    fragrance: null,
    dream: null,
  })
  const playedGame = shallowRef(readStorageItem<GameRecord | null>(LATEST_GAME_RECORD_STORAGE_KEY, null) !== null)
  const latestGameRecord = shallowRef<GameRecord | null>(readStorageItem<GameRecord | null>(LATEST_GAME_RECORD_STORAGE_KEY, null))
  const currentGameRecord = shallowRef<GameRecord | null>(readStorageItem<GameRecord | null>(CURRENT_GAME_RECORD_STORAGE_KEY, null))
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
  const canJoinDreamLottery = computed(() => {
    const qualification = lotteryQualifications.dream
    if (!qualification?.qualified) {
      return false
    }

    return Math.max(qualification.chanceCount - qualification.usedCount, 0) > 0
  })
  const remainingLotteryChances = computed(() => {
    const qualification = lotteryQualifications.fragrance
    if (!qualification?.qualified) {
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
        loadLotteryQualifications(),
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

  async function loadRegistrationStatus(query?: { applicationType?: SubmitRegistrationPayload['applicationType'] }) {
    const response = await getRegistrationStatus(query)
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
      title: payload.title || (payload.type === 'ai' ? 'AI 创作作品' : '传统作品'),
      description: limitWorkText(payload.description, WORK_FIELD_LIMITS.description),
      contentFileId: payload.uploadedFile.id,
      toolName: limitWorkText(payload.toolName, WORK_FIELD_LIMITS.toolName),
      promptText: limitWorkText(payload.promptText, WORK_FIELD_LIMITS.promptText),
    })

    works.value = [response.data, ...works.value]
    return response.data
  }

  async function updateMyWork(payload: MyWorkEditorPayload) {
    const response = await updateWorkRequest(payload.workId, {
      title: payload.title,
      description: limitOptionalWorkText(payload.description, WORK_FIELD_LIMITS.description),
      toolName: limitOptionalWorkText(payload.toolName, WORK_FIELD_LIMITS.toolName),
      promptText: limitOptionalWorkText(payload.promptText, WORK_FIELD_LIMITS.promptText),
    })

    works.value = works.value.map((item) => (item.id === response.data.id ? response.data : item))

    if (selectedWork.value?.id === response.data.id) {
      selectedWork.value = {
        id: response.data.id,
        serial: response.data.serial,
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
        coverMimeType: response.data.coverMimeType,
        contentUrl: response.data.contentUrl,
        contentMimeType: response.data.contentMimeType,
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
    const selectedSource = selectedWork.value?.id === work.id ? selectedWork.value : null
    const listSource = works.value.find((item) => item.id === work.id)
    selectedWork.value = {
      id: work.id,
      serial: work.serial ?? selectedSource?.serial ?? listSource?.serial,
      type: work.type,
      group: work.group,
      title: work.title,
      description: work.description,
      employeeNo: work.employeeNo,
      authorName: work.authorName,
      toolName: work.toolName,
      promptText: work.promptText,
      voteCount: work.voteCount,
      coverUrl: selectedSource?.coverUrl ?? listSource?.coverUrl ?? work.coverUrl,
      coverMimeType: selectedSource?.coverMimeType ?? listSource?.coverMimeType ?? work.coverMimeType,
      contentUrl: selectedSource?.contentUrl ?? listSource?.contentUrl ?? work.contentUrl,
      contentMimeType: selectedSource?.contentMimeType ?? listSource?.contentMimeType ?? work.contentMimeType,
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
    writeStorageItem(CURRENT_GAME_RECORD_STORAGE_KEY, currentGameRecord.value)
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
    currentGameRecord.value = localRecord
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
      syncLatestGameRecord(response.data)
      setGameSubmitStatus('success')
      persistGameState()
      return response.data
    } catch (error) {
      setGameSubmitStatus('failed')
      persistPendingGamePayload()
      throw error
    }
  }

  async function loadLotteryQualification(kind?: LotteryKind) {
    if (!kind) {
      const response = await getLotteryQualification()
      lotteryQualification.value = response.data
      return response.data
    }

    const response = await getLotteryQualification(toLotterySourceType(kind))
    lotteryQualifications[kind] = response.data
    lotteryQualification.value = kind === 'fragrance' ? response.data : lotteryQualifications.fragrance
    return response.data
  }

  async function loadLotteryQualifications() {
    const [fragrance, dream] = await Promise.all([
      loadLotteryQualification('fragrance'),
      loadLotteryQualification('dream'),
    ])

    return {
      fragrance,
      dream,
    }
  }

  async function drawLottery(kind: LotteryKind) {
    const response = await drawLotteryRequest(toLotterySourceType(kind))
    if (response.data.prize) {
      prizes.value = [response.data.prize, ...prizes.value]
    }
    await loadLotteryQualifications()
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
    const normalizedPayload = normalizePrizeClaimPayload(payload)
    assignProfileClaimForm(normalizedPayload)

    const response = await updateProfile({
      phone:
        (normalizedPayload.claimType === 'shipping' ? normalizedPayload.receiverPhone : normalizedPayload.pickupPhone) ||
        profileSummary.value?.phone,
      address:
        (normalizedPayload.claimType === 'shipping' ? normalizedPayload.receiverAddress : profileSummary.value?.address) ||
        profileSummary.value?.address,
      claimType: normalizedPayload.claimType,
      receiverName: normalizedPayload.receiverName,
      receiverPhone: normalizedPayload.receiverPhone,
      receiverAddress: normalizedPayload.receiverAddress,
      pickupName: normalizedPayload.pickupName,
      pickupPhone: normalizedPayload.pickupPhone,
      pickupEmployeeNo: normalizedPayload.pickupEmployeeNo,
      pickupAddress: normalizedPayload.pickupAddress,
      pickupRemark: normalizedPayload.pickupRemark,
    })
    profileSummary.value = response.data
    registrationStatus.value = response.data.registrationStatus
    return response.data
  }

  async function submitPrizeClaimByRecordId(recordId: string, payload: PrizeClaimFormData) {
    const normalizedPayload = normalizePrizeClaimPayload(payload)
    assignProfileClaimForm(normalizedPayload)

    const response = await submitPrizeClaim(recordId, normalizedPayload)
    await updateProfile({
      phone: normalizedPayload.claimType === 'shipping' ? normalizedPayload.receiverPhone : normalizedPayload.pickupPhone,
      address: normalizedPayload.claimType === 'shipping' ? normalizedPayload.receiverAddress : profileSummary.value?.address,
      claimType: normalizedPayload.claimType,
      receiverName: normalizedPayload.receiverName,
      receiverPhone: normalizedPayload.receiverPhone,
      receiverAddress: normalizedPayload.receiverAddress,
      pickupName: normalizedPayload.pickupName,
      pickupPhone: normalizedPayload.pickupPhone,
      pickupEmployeeNo: normalizedPayload.pickupEmployeeNo,
      pickupAddress: normalizedPayload.pickupAddress,
      pickupRemark: normalizedPayload.pickupRemark,
    })
    await loadMyPrizes()
    return response.data
  }

  function normalizePrizeClaimPayload(payload: PrizeClaimFormData): PrizeClaimFormData {
    if (payload.claimType !== 'pickup') {
      return payload
    }

    return {
      ...payload,
      receiverName: payload.receiverName || payload.pickupName || '',
      receiverPhone: payload.receiverPhone || payload.pickupPhone || '',
      pickupName: payload.pickupName || payload.receiverName,
      pickupPhone: payload.pickupPhone || payload.receiverPhone,
      pickupAddress: payload.pickupAddress || '',
    }
  }

  function assignProfileClaimForm(payload: PrizeClaimFormData) {
    profileForm.claimType = payload.claimType
    profileForm.receiverName = payload.receiverName
    profileForm.receiverPhone = payload.receiverPhone
    profileForm.receiverAddress = payload.receiverAddress
    profileForm.pickupName = payload.pickupName
    profileForm.pickupPhone = payload.pickupPhone
    profileForm.pickupEmployeeNo = payload.pickupEmployeeNo
    profileForm.pickupAddress = payload.pickupAddress
    profileForm.pickupRemark = payload.pickupRemark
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
    lotteryQualifications,
    playedGame,
    latestGameRecord,
    currentGameRecord,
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
    loadLotteryQualifications,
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
