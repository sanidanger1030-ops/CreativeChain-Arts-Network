;; public-art-coordinator
;; Manage mural projects, sculpture installations, performance spaces, 
;; and community art initiatives with public engagement tracking

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_PROJECT_NOT_FOUND (err u2))
(define-constant ERR_SPACE_NOT_FOUND (err u3))
(define-constant ERR_INVALID_PARAMS (err u4))
(define-constant ERR_ALREADY_EXISTS (err u5))
(define-constant ERR_INSUFFICIENT_BALANCE (err u6))
(define-constant ERR_INVALID_STATUS (err u7))
(define-constant ERR_PERMISSION_DENIED (err u8))
(define-constant ERR_PROJECT_CLOSED (err u9))
(define-constant ERR_INVALID_VOTE (err u10))

;; Project Status Constants
(define-constant STATUS_PROPOSED "proposed")
(define-constant STATUS_APPROVED "approved")
(define-constant STATUS_IN_PROGRESS "in-progress")
(define-constant STATUS_COMPLETED "completed")
(define-constant STATUS_CANCELLED "cancelled")

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var space-counter uint u0)
(define-data-var initiative-counter uint u0)
(define-data-var permit-counter uint u0)
(define-data-var community-vote-threshold uint u100)
(define-data-var admin principal CONTRACT_OWNER)

;; Public Art Projects
(define-map public-art-projects
  { project-id: uint }
  {
    creator: principal,
    title: (string-ascii 150),
    description: (string-ascii 500),
    project-type: (string-ascii 50),
    location: (string-ascii 200),
    estimated-budget: uint,
    actual-cost: uint,
    start-date: uint,
    completion-date: uint,
    status: (string-ascii 20),
    artist-lead: principal,
    community-votes: uint,
    approval-votes: uint,
    created-at: uint,
    updated-at: uint
  }
)

;; Performance Spaces Registry
(define-map performance-spaces
  { space-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 300),
    location: (string-ascii 200),
    capacity: uint,
    amenities: (string-ascii 300),
    rental-rate: uint,
    available: bool,
    booking-requirements: (string-ascii 200),
    contact-info: (string-ascii 150),
    total-bookings: uint,
    created-at: uint
  }
)

;; Community Art Initiatives
(define-map community-initiatives
  { initiative-id: uint }
  {
    organizer: principal,
    title: (string-ascii 150),
    description: (string-ascii 400),
    goals: (string-ascii 300),
    location: (string-ascii 200),
    budget-required: uint,
    funds-raised: uint,
    participants: uint,
    status: (string-ascii 20),
    start-date: uint,
    end-date: uint,
    impact-metrics: (string-ascii 200),
    created-at: uint
  }
)

;; Project Permits and Approvals
(define-map project-permits
  { permit-id: uint }
  {
    project-id: uint,
    permit-type: (string-ascii 50),
    issued-by: principal,
    status: (string-ascii 20),
    issue-date: uint,
    expiry-date: uint,
    conditions: (string-ascii 300),
    fee-paid: uint
  }
)

;; Public Engagement Tracking
(define-map public-engagement
  { project-id: uint }
  {
    total-views: uint,
    likes: uint,
    comments: uint,
    shares: uint,
    community-rating: uint,
    engagement-score: uint,
    last-updated: uint
  }
)

;; Community Voting on Projects
(define-map community-votes
  { project-id: uint, voter: principal }
  { vote: bool, voting-power: uint, timestamp: uint }
)

;; Space Bookings
(define-map space-bookings
  { space-id: uint, booking-date: uint }
  {
    booked-by: principal,
    event-title: (string-ascii 100),
    duration-hours: uint,
    purpose: (string-ascii 150),
    attendees-expected: uint,
    booking-fee: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Project Timeline and Milestones
(define-map project-milestones
  { project-id: uint, milestone-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    target-date: uint,
    completion-date: uint,
    status: (string-ascii 20),
    budget-allocated: uint,
    actual-cost: uint
  }
)

;; Project Contributors and Roles
(define-map project-contributors
  { project-id: uint, contributor: principal }
  {
    role: (string-ascii 50),
    contribution-type: (string-ascii 100),
    hours-contributed: uint,
    compensation: uint,
    rating: uint,
    joined-date: uint
  }
)

;; Public Functions

;; Create a new public art project proposal
(define-public (propose-public-art-project (title (string-ascii 150)) (description (string-ascii 500))
                                          (project-type (string-ascii 50)) (location (string-ascii 200))
                                          (estimated-budget uint) (start-date uint) (artist-lead principal))
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> estimated-budget u0) ERR_INVALID_PARAMS)
    (asserts! (> start-date current-time) ERR_INVALID_PARAMS)
    
    (map-set public-art-projects
      { project-id: new-project-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        project-type: project-type,
        location: location,
        estimated-budget: estimated-budget,
        actual-cost: u0,
        start-date: start-date,
        completion-date: u0,
        status: STATUS_PROPOSED,
        artist-lead: artist-lead,
        community-votes: u0,
        approval-votes: u0,
        created-at: current-time,
        updated-at: current-time
      }
    )
    
    (map-set public-engagement
      { project-id: new-project-id }
      {
        total-views: u0,
        likes: u0,
        comments: u0,
        shares: u0,
        community-rating: u0,
        engagement-score: u0,
        last-updated: current-time
      }
    )
    
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Community voting on art projects
(define-public (vote-on-project (project-id uint) (support bool))
  (let
    (
      (project-data (unwrap! (map-get? public-art-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time u1000000)
      (voting-power u1) ;; Equal voting power for now
    )
    (asserts! (is-eq (get status project-data) STATUS_PROPOSED) ERR_PROJECT_CLOSED)
    (asserts! (is-none (map-get? community-votes { project-id: project-id, voter: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set community-votes
      { project-id: project-id, voter: tx-sender }
      { vote: support, voting-power: voting-power, timestamp: current-time }
    )
    
    (if support
      (map-set public-art-projects
        { project-id: project-id }
        (merge project-data { approval-votes: (+ (get approval-votes project-data) voting-power) })
      )
      (map-set public-art-projects
        { project-id: project-id }
        (merge project-data { community-votes: (+ (get community-votes project-data) voting-power) })
      )
    )
    (ok true)
  )
)

;; Approve project (admin function)
(define-public (approve-project (project-id uint))
  (let
    (
      (project-data (unwrap! (map-get? public-art-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project-data) STATUS_PROPOSED) ERR_INVALID_STATUS)
    (asserts! (>= (get approval-votes project-data) (var-get community-vote-threshold)) ERR_INVALID_VOTE)
    
    (map-set public-art-projects
      { project-id: project-id }
      (merge project-data {
        status: STATUS_APPROVED,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Start project execution
(define-public (start-project (project-id uint))
  (let
    (
      (project-data (unwrap! (map-get? public-art-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (or (is-eq tx-sender (get artist-lead project-data)) (is-eq tx-sender (var-get admin))) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project-data) STATUS_APPROVED) ERR_INVALID_STATUS)
    
    (map-set public-art-projects
      { project-id: project-id }
      (merge project-data {
        status: STATUS_IN_PROGRESS,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Complete project
(define-public (complete-project (project-id uint) (actual-cost uint))
  (let
    (
      (project-data (unwrap! (map-get? public-art-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (or (is-eq tx-sender (get artist-lead project-data)) (is-eq tx-sender (var-get admin))) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project-data) STATUS_IN_PROGRESS) ERR_INVALID_STATUS)
    
    (map-set public-art-projects
      { project-id: project-id }
      (merge project-data {
        status: STATUS_COMPLETED,
        actual-cost: actual-cost,
        completion-date: current-time,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Register a performance space
(define-public (register-performance-space (name (string-ascii 100)) (description (string-ascii 300))
                                          (location (string-ascii 200)) (capacity uint) (amenities (string-ascii 300))
                                          (rental-rate uint) (booking-requirements (string-ascii 200))
                                          (contact-info (string-ascii 150)))
  (let
    (
      (new-space-id (+ (var-get space-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
    (asserts! (> capacity u0) ERR_INVALID_PARAMS)
    
    (map-set performance-spaces
      { space-id: new-space-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        location: location,
        capacity: capacity,
        amenities: amenities,
        rental-rate: rental-rate,
        available: true,
        booking-requirements: booking-requirements,
        contact-info: contact-info,
        total-bookings: u0,
        created-at: current-time
      }
    )
    
    (var-set space-counter new-space-id)
    (ok new-space-id)
  )
)

;; Book a performance space
(define-public (book-performance-space (space-id uint) (booking-date uint) (event-title (string-ascii 100))
                                      (duration-hours uint) (purpose (string-ascii 150))
                                      (attendees-expected uint) (booking-fee uint))
  (let
    (
      (space-data (unwrap! (map-get? performance-spaces { space-id: space-id }) ERR_SPACE_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (get available space-data) ERR_INVALID_STATUS)
    (asserts! (> booking-date current-time) ERR_INVALID_PARAMS)
    (asserts! (> duration-hours u0) ERR_INVALID_PARAMS)
    (asserts! (is-none (map-get? space-bookings { space-id: space-id, booking-date: booking-date })) ERR_ALREADY_EXISTS)
    
    (map-set space-bookings
      { space-id: space-id, booking-date: booking-date }
      {
        booked-by: tx-sender,
        event-title: event-title,
        duration-hours: duration-hours,
        purpose: purpose,
        attendees-expected: attendees-expected,
        booking-fee: booking-fee,
        status: "confirmed",
        created-at: current-time
      }
    )
    
    (map-set performance-spaces
      { space-id: space-id }
      (merge space-data { total-bookings: (+ (get total-bookings space-data) u1) })
    )
    (ok true)
  )
)

;; Create community art initiative
(define-public (create-community-initiative (title (string-ascii 150)) (description (string-ascii 400))
                                           (goals (string-ascii 300)) (location (string-ascii 200))
                                           (budget-required uint) (start-date uint) (end-date uint))
  (let
    (
      (new-initiative-id (+ (var-get initiative-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> end-date start-date) ERR_INVALID_PARAMS)
    (asserts! (> start-date current-time) ERR_INVALID_PARAMS)
    
    (map-set community-initiatives
      { initiative-id: new-initiative-id }
      {
        organizer: tx-sender,
        title: title,
        description: description,
        goals: goals,
        location: location,
        budget-required: budget-required,
        funds-raised: u0,
        participants: u0,
        status: "active",
        start-date: start-date,
        end-date: end-date,
        impact-metrics: "",
        created-at: current-time
      }
    )
    
    (var-set initiative-counter new-initiative-id)
    (ok new-initiative-id)
  )
)

;; Update engagement metrics
(define-public (update-engagement (project-id uint) (views uint) (likes uint) (comments uint) (shares uint))
  (let
    (
      (project-data (unwrap! (map-get? public-art-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (engagement-data (unwrap! (map-get? public-engagement { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (current-time u1000000)
      (new-engagement-score (+ (+ views likes) (+ comments shares)))
    )
    ;; Anyone can update engagement metrics to reflect real community interaction
    
    (map-set public-engagement
      { project-id: project-id }
      {
        total-views: (+ (get total-views engagement-data) views),
        likes: (+ (get likes engagement-data) likes),
        comments: (+ (get comments engagement-data) comments),
        shares: (+ (get shares engagement-data) shares),
        community-rating: (get community-rating engagement-data),
        engagement-score: (+ (get engagement-score engagement-data) new-engagement-score),
        last-updated: current-time
      }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get public art project details
(define-read-only (get-public-art-project (project-id uint))
  (map-get? public-art-projects { project-id: project-id })
)

;; Get performance space details
(define-read-only (get-performance-space (space-id uint))
  (map-get? performance-spaces { space-id: space-id })
)

;; Get community initiative details
(define-read-only (get-community-initiative (initiative-id uint))
  (map-get? community-initiatives { initiative-id: initiative-id })
)

;; Get project engagement metrics
(define-read-only (get-project-engagement (project-id uint))
  (map-get? public-engagement { project-id: project-id })
)

;; Get community vote
(define-read-only (get-community-vote (project-id uint) (voter principal))
  (map-get? community-votes { project-id: project-id, voter: voter })
)

;; Get space booking
(define-read-only (get-space-booking (space-id uint) (booking-date uint))
  (map-get? space-bookings { space-id: space-id, booking-date: booking-date })
)

;; Get project contributor info
(define-read-only (get-project-contributor (project-id uint) (contributor principal))
  (map-get? project-contributors { project-id: project-id, contributor: contributor })
)

;; Get current counters
(define-read-only (get-counters)
  {
    projects: (var-get project-counter),
    spaces: (var-get space-counter),
    initiatives: (var-get initiative-counter),
    permits: (var-get permit-counter)
  }
)

;; Get admin settings
(define-read-only (get-admin-settings)
  {
    admin: (var-get admin),
    vote-threshold: (var-get community-vote-threshold)
  }
)

