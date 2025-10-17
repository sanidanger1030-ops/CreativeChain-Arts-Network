;; artistic-expression-rewards
;; Token incentives for public art creation, arts education volunteering, 
;; cultural event organizing, and creative community building

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_INSUFFICIENT_BALANCE (err u2))
(define-constant ERR_INVALID_PARAMS (err u3))
(define-constant ERR_ALREADY_CLAIMED (err u4))
(define-constant ERR_NOT_FOUND (err u5))
(define-constant ERR_INVALID_AMOUNT (err u6))
(define-constant ERR_REWARD_EXPIRED (err u7))
(define-constant ERR_CONTRIBUTION_NOT_FOUND (err u8))
(define-constant ERR_INVALID_STATUS (err u9))
(define-constant ERR_ALREADY_EXISTS (err u10))

;; Token Constants
(define-constant TOKEN_NAME "CreativeChain Token")
(define-constant TOKEN_SYMBOL "CCT")
(define-constant TOKEN_DECIMALS u6)
(define-constant TOTAL_SUPPLY u1000000000000) ;; 1 million tokens with 6 decimals

;; Reward Amounts (in micro-tokens)
(define-constant REWARD_PUBLIC_ART u100000000) ;; 100 tokens
(define-constant REWARD_EDUCATION_VOLUNTEER u50000000) ;; 50 tokens
(define-constant REWARD_EVENT_ORGANIZER u75000000) ;; 75 tokens
(define-constant REWARD_COMMUNITY_BUILDER u25000000) ;; 25 tokens
(define-constant REWARD_ARTWORK_CREATION u150000000) ;; 150 tokens
(define-constant REWARD_WORKSHOP_INSTRUCTOR u80000000) ;; 80 tokens
(define-constant REWARD_MENTOR u30000000) ;; 30 tokens

;; Activity Types
(define-constant ACTIVITY_PUBLIC_ART "public-art")
(define-constant ACTIVITY_EDUCATION "education")
(define-constant ACTIVITY_EVENT_ORGANIZING "event-organizing")
(define-constant ACTIVITY_COMMUNITY_BUILDING "community-building")
(define-constant ACTIVITY_ARTWORK_CREATION "artwork-creation")
(define-constant ACTIVITY_WORKSHOP_INSTRUCTION "workshop-instruction")
(define-constant ACTIVITY_MENTORING "mentoring")

;; Data Variables
(define-data-var total-supply uint TOTAL_SUPPLY)
(define-data-var admin principal CONTRACT_OWNER)
(define-data-var contribution-counter uint u0)
(define-data-var reward-pool uint TOTAL_SUPPLY)
(define-data-var total-rewards-distributed uint u0)
(define-data-var active-contributors uint u0)
(define-data-var community-multiplier uint u100) ;; 100% base multiplier

;; Token Balances
(define-map token-balances principal uint)

;; Allowances for token transfers
(define-map token-allowances { owner: principal, spender: principal } uint)

;; Creative Contributions Tracking
(define-map creative-contributions
  { contribution-id: uint }
  {
    contributor: principal,
    activity-type: (string-ascii 50),
    title: (string-ascii 150),
    description: (string-ascii 400),
    location: (string-ascii 100),
    duration-hours: uint,
    impact-score: uint,
    reward-amount: uint,
    status: (string-ascii 20),
    verification-required: bool,
    verified-by: (optional principal),
    submission-date: uint,
    completion-date: uint,
    reward-claimed: bool,
    created-at: uint
  }
)

;; User Reward History
(define-map user-rewards
  { user: principal }
  {
    total-earned: uint,
    total-claimed: uint,
    pending-rewards: uint,
    contributions-count: uint,
    reputation-score: uint,
    level: uint,
    last-activity: uint,
    achievement-badges: uint
  }
)

;; Achievement System
(define-map achievements
  { achievement-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 200),
    criteria: (string-ascii 200),
    reward-amount: uint,
    badge-icon: (string-ascii 100),
    rarity: (string-ascii 20),
    total-holders: uint,
    created-at: uint
  }
)

;; User Achievements
(define-map user-achievements
  { user: principal, achievement-id: uint }
  { earned-date: uint, claimed: bool }
)

;; Community Events and Rewards
(define-map community-events
  { event-id: uint }
  {
    organizer: principal,
    event-name: (string-ascii 150),
    event-type: (string-ascii 50),
    start-date: uint,
    end-date: uint,
    participant-count: uint,
    total-rewards: uint,
    reward-per-participant: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Event Participation
(define-map event-participants
  { event-id: uint, participant: principal }
  {
    participation-type: (string-ascii 50),
    contribution-score: uint,
    reward-earned: uint,
    feedback-given: bool,
    joined-date: uint
  }
)

;; Seasonal Reward Campaigns
(define-map reward-campaigns
  { campaign-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    start-date: uint,
    end-date: uint,
    total-budget: uint,
    rewards-distributed: uint,
    activity-focus: (string-ascii 50),
    bonus-multiplier: uint,
    participants: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Staking and Yield
(define-map token-stakes
  { staker: principal }
  {
    staked-amount: uint,
    stake-start: uint,
    last-claim: uint,
    total-earned: uint,
    lock-period: uint
  }
)

;; Governance Proposals
(define-map governance-proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 150),
    description: (string-ascii 400),
    proposal-type: (string-ascii 50),
    voting-start: uint,
    voting-end: uint,
    yes-votes: uint,
    no-votes: uint,
    total-votes: uint,
    status: (string-ascii 20),
    execution-date: uint,
    created-at: uint
  }
)

;; Governance Votes
(define-map governance-votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voting-power: uint, timestamp: uint }
)

;; Public Functions

;; Initialize token balances for admin
(define-private (initialize-contract)
  (begin
    (map-set token-balances CONTRACT_OWNER TOTAL_SUPPLY)
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (let
    (
      (sender-balance (default-to u0 (map-get? token-balances sender)))
    )
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (or (is-eq tx-sender sender) (is-eq tx-sender (var-get admin))) ERR_UNAUTHORIZED)
    
    (map-set token-balances sender (- sender-balance amount))
    (map-set token-balances recipient (+ (default-to u0 (map-get? token-balances recipient)) amount))
    (ok true)
  )
)

;; Submit a creative contribution for reward
(define-public (submit-contribution (activity-type (string-ascii 50)) (title (string-ascii 150))
                                   (description (string-ascii 400)) (location (string-ascii 100))
                                   (duration-hours uint) (impact-score uint))
  (let
    (
      (new-contribution-id (+ (var-get contribution-counter) u1))
      (current-time u1000000)
      (reward-amount (calculate-reward-amount activity-type impact-score duration-hours))
      (needs-verification (needs-verification-check activity-type reward-amount))
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> duration-hours u0) ERR_INVALID_PARAMS)
    (asserts! (and (>= impact-score u1) (<= impact-score u10)) ERR_INVALID_PARAMS)
    
    (map-set creative-contributions
      { contribution-id: new-contribution-id }
      {
        contributor: tx-sender,
        activity-type: activity-type,
        title: title,
        description: description,
        location: location,
        duration-hours: duration-hours,
        impact-score: impact-score,
        reward-amount: reward-amount,
        status: (if needs-verification "pending" "approved"),
        verification-required: needs-verification,
        verified-by: none,
        submission-date: current-time,
        completion-date: u0,
        reward-claimed: false,
        created-at: current-time
      }
    )
    
    ;; Update user rewards info
    (let
      (
        (user-data (default-to
          { total-earned: u0, total-claimed: u0, pending-rewards: u0, contributions-count: u0,
            reputation-score: u50, level: u1, last-activity: current-time, achievement-badges: u0 }
          (map-get? user-rewards { user: tx-sender })
        ))
      )
      (map-set user-rewards
        { user: tx-sender }
        (merge user-data {
          pending-rewards: (+ (get pending-rewards user-data) reward-amount),
          contributions-count: (+ (get contributions-count user-data) u1),
          last-activity: current-time
        })
      )
    )
    
    (var-set contribution-counter new-contribution-id)
    (if (not needs-verification)
      (begin
        (try! (claim-contribution-reward new-contribution-id))
        (ok new-contribution-id)
      )
      (ok new-contribution-id)
    )
  )
)

;; Verify and approve a contribution (admin function)
(define-public (verify-contribution (contribution-id uint) (approved bool))
  (let
    (
      (contribution-data (unwrap! (map-get? creative-contributions { contribution-id: contribution-id }) ERR_CONTRIBUTION_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (asserts! (get verification-required contribution-data) ERR_INVALID_PARAMS)
    (asserts! (is-eq (get status contribution-data) "pending") ERR_INVALID_STATUS)
    
    (map-set creative-contributions
      { contribution-id: contribution-id }
      (merge contribution-data {
        status: (if approved "approved" "rejected"),
        verified-by: (some tx-sender),
        completion-date: current-time
      })
    )
    
    (if approved
      (claim-contribution-reward contribution-id)
      ;; If rejected, remove from pending rewards
      (let
        (
          (contributor (get contributor contribution-data))
          (user-data (unwrap! (map-get? user-rewards { user: contributor }) ERR_NOT_FOUND))
        )
        (map-set user-rewards
          { user: contributor }
          (merge user-data {
            pending-rewards: (- (get pending-rewards user-data) (get reward-amount contribution-data))
          })
        )
        (ok true)
      )
    )
  )
)

;; Claim reward for approved contribution
(define-public (claim-contribution-reward (contribution-id uint))
  (let
    (
      (contribution-data (unwrap! (map-get? creative-contributions { contribution-id: contribution-id }) ERR_CONTRIBUTION_NOT_FOUND))
      (contributor (get contributor contribution-data))
      (reward-amount (get reward-amount contribution-data))
    )
    (asserts! (is-eq (get status contribution-data) "approved") ERR_INVALID_STATUS)
    (asserts! (not (get reward-claimed contribution-data)) ERR_ALREADY_CLAIMED)
    (asserts! (<= reward-amount (var-get reward-pool)) ERR_INSUFFICIENT_BALANCE)
    
    ;; Transfer tokens to contributor
    (try! (transfer reward-amount (var-get admin) contributor))
    
    ;; Update contribution status
    (map-set creative-contributions
      { contribution-id: contribution-id }
      (merge contribution-data { reward-claimed: true })
    )
    
    ;; Update user rewards
    (let
      (
        (user-data (unwrap! (map-get? user-rewards { user: contributor }) ERR_NOT_FOUND))
      )
      (map-set user-rewards
        { user: contributor }
        (merge user-data {
          total-earned: (+ (get total-earned user-data) reward-amount),
          total-claimed: (+ (get total-claimed user-data) reward-amount),
          pending-rewards: (- (get pending-rewards user-data) reward-amount),
          reputation-score: (+ (get reputation-score user-data) (get impact-score contribution-data)),
          level: (calculate-user-level (+ (get total-earned user-data) reward-amount))
        })
      )
    )
    
    ;; Update global counters
    (var-set reward-pool (- (var-get reward-pool) reward-amount))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))
    (ok true)
  )
)

;; Stake tokens for additional rewards
(define-public (stake-tokens (amount uint) (lock-period uint))
  (let
    (
      (user-balance (default-to u0 (map-get? token-balances tx-sender)))
      (current-time u1000000)
    )
    (asserts! (>= user-balance amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (or (is-eq lock-period u30) (is-eq lock-period u90) (is-eq lock-period u180)) ERR_INVALID_PARAMS)
    
    ;; Transfer tokens to staking
    (map-set token-balances tx-sender (- user-balance amount))
    
    ;; Create or update stake
    (map-set token-stakes
      { staker: tx-sender }
      {
        staked-amount: amount,
        stake-start: current-time,
        last-claim: current-time,
        total-earned: u0,
        lock-period: lock-period
      }
    )
    (ok true)
  )
)

;; Create a community event
(define-public (create-community-event (event-name (string-ascii 150)) (event-type (string-ascii 50))
                                      (start-date uint) (end-date uint) (total-rewards uint))
  (let
    (
      (event-id u1) ;; Simple counter for events
      (current-time u1000000)
    )
    (asserts! (> (len event-name) u0) ERR_INVALID_PARAMS)
    (asserts! (> end-date start-date) ERR_INVALID_PARAMS)
    (asserts! (> total-rewards u0) ERR_INVALID_PARAMS)
    (asserts! (> start-date current-time) ERR_INVALID_PARAMS)
    
    (map-set community-events
      { event-id: event-id }
      {
        organizer: tx-sender,
        event-name: event-name,
        event-type: event-type,
        start-date: start-date,
        end-date: end-date,
        participant-count: u0,
        total-rewards: total-rewards,
        reward-per-participant: u0,
        status: "scheduled",
        created-at: current-time
      }
    )
    (ok event-id)
  )
)

;; Private Helper Functions

;; Calculate reward amount based on activity and impact
(define-private (calculate-reward-amount (activity-type (string-ascii 50)) (impact-score uint) (duration-hours uint))
  (let
    (
      (base-reward (if (is-eq activity-type ACTIVITY_PUBLIC_ART)
                      REWARD_PUBLIC_ART
                      (if (is-eq activity-type ACTIVITY_EDUCATION)
                          REWARD_EDUCATION_VOLUNTEER
                          (if (is-eq activity-type ACTIVITY_EVENT_ORGANIZING)
                              REWARD_EVENT_ORGANIZER
                              (if (is-eq activity-type ACTIVITY_COMMUNITY_BUILDING)
                                  REWARD_COMMUNITY_BUILDER
                                  (if (is-eq activity-type ACTIVITY_ARTWORK_CREATION)
                                      REWARD_ARTWORK_CREATION
                                      (if (is-eq activity-type ACTIVITY_WORKSHOP_INSTRUCTION)
                                          REWARD_WORKSHOP_INSTRUCTOR
                                          REWARD_MENTOR)))))))
      (impact-multiplier (/ (* impact-score u100) u10)) ;; Scale impact score
      (duration-bonus (if (> duration-hours u8) u110 u100)) ;; 10% bonus for 8+ hours
      (community-bonus (var-get community-multiplier))
    )
    (/ (* (* (* base-reward impact-multiplier) duration-bonus) community-bonus) u1000000)
  )
)

;; Check if contribution needs verification
(define-private (needs-verification-check (activity-type (string-ascii 50)) (reward-amount uint))
  (or
    (is-eq activity-type ACTIVITY_PUBLIC_ART)
    (is-eq activity-type ACTIVITY_ARTWORK_CREATION)
    (> reward-amount u100000000) ;; Large rewards need verification
  )
)

;; Calculate user level based on total earned
(define-private (calculate-user-level (total-earned uint))
  (if (< total-earned u100000000)
      u1
      (if (< total-earned u500000000)
          u2
          (if (< total-earned u1000000000)
              u3
              (if (< total-earned u5000000000)
                  u4
                  u5))))
)

;; Read-Only Functions

;; Get token balance
(define-read-only (get-balance (account principal))
  (default-to u0 (map-get? token-balances account))
)

;; Get user rewards info
(define-read-only (get-user-rewards (user principal))
  (map-get? user-rewards { user: user })
)

;; Get contribution details
(define-read-only (get-contribution (contribution-id uint))
  (map-get? creative-contributions { contribution-id: contribution-id })
)

;; Get community event
(define-read-only (get-community-event (event-id uint))
  (map-get? community-events { event-id: event-id })
)

;; Get staking info
(define-read-only (get-stake-info (staker principal))
  (map-get? token-stakes { staker: staker })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-supply: (var-get total-supply),
    reward-pool: (var-get reward-pool),
    rewards-distributed: (var-get total-rewards-distributed),
    active-contributors: (var-get active-contributors),
    total-contributions: (var-get contribution-counter)
  }
)

;; Get token info
(define-read-only (get-token-info)
  {
    name: TOKEN_NAME,
    symbol: TOKEN_SYMBOL,
    decimals: TOKEN_DECIMALS,
    total-supply: TOTAL_SUPPLY
  }
)

;; Initialize contract on deployment
;; (initialize-contract)

