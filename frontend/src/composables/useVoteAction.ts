import { shallowRef } from 'vue'

export function useVoteAction() {
  const isVoting = shallowRef(false)

  async function vote(workId: string) {
    isVoting.value = true
    try {
      return workId
    } finally {
      isVoting.value = false
    }
  }

  return {
    isVoting,
    vote,
  }
}
