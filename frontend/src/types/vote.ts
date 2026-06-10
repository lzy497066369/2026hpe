export interface VoteRequest {
  workId: string
}

export interface VoteResult {
  workId: string
  voteCount: number
  remainingVotes: number
}
