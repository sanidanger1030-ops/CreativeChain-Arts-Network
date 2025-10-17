;; artist-collective-registry
;; Track local artists, creative spaces, collaboration projects, and exhibition opportunities
;; with portfolio and skill documentation

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_ARTIST_NOT_FOUND (err u2))
(define-constant ERR_SPACE_NOT_FOUND (err u3))
(define-constant ERR_PROJECT_NOT_FOUND (err u4))
(define-constant ERR_INVALID_PARAMS (err u5))
(define-constant ERR_ALREADY_EXISTS (err u6))
(define-constant ERR_INSUFFICIENT_BALANCE (err u7))
(define-constant ERR_INVALID_SKILL_LEVEL (err u8))

;; Data Variables
(define-data-var artist-counter uint u0)
(define-data-var space-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var exhibition-counter uint u0)
(define-data-var collaboration-counter uint u0)

;; Artist Profile Structure
(define-map artists
  { artist-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    bio: (string-ascii 500),
    location: (string-ascii 100),
    contact-info: (string-ascii 200),
    portfolio-url: (string-ascii 200),
    created-at: uint,
    updated-at: uint,
    verification-status: bool,
    total-projects: uint,
    reputation-score: uint
  }
)

;; Artist Skills Mapping
(define-map artist-skills
  { artist-id: uint, skill: (string-ascii 50) }
  { level: uint, verified: bool }
)

;; Creative Spaces Registry
(define-map creative-spaces
  { space-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 300),
    location: (string-ascii 150),
    capacity: uint,
    hourly-rate: uint,
    available: bool,
    amenities: (string-ascii 200),
    contact-info: (string-ascii 150),
    created-at: uint
  }
)

;; Collaboration Projects
(define-map collaboration-projects
  { project-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 400),
    required-skills: (string-ascii 200),
    budget: uint,
    status: (string-ascii 20),
    start-date: uint,
    end-date: uint,
    max-collaborators: uint,
    current-collaborators: uint,
    created-at: uint
  }
)

;; Project Collaborators
(define-map project-collaborators
  { project-id: uint, artist-id: uint }
  { role: (string-ascii 50), joined-at: uint, contribution-score: uint }
)

;; Exhibition Opportunities
(define-map exhibitions
  { exhibition-id: uint }
  {
    organizer: principal,
    title: (string-ascii 100),
    description: (string-ascii 300),
    venue: (string-ascii 150),
    start-date: uint,
    end-date: uint,
    application-deadline: uint,
    max-participants: uint,
    current-participants: uint,
    entry-fee: uint,
    prize-pool: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Exhibition Applications
(define-map exhibition-applications
  { exhibition-id: uint, artist-id: uint }
  { application-date: uint, status: (string-ascii 20), artwork-description: (string-ascii 300) }
)

;; Artist Lookup by Principal
(define-map artist-by-principal principal uint)

;; Space Availability Schedule
(define-map space-bookings
  { space-id: uint, date: uint }
  { booked-by: principal, duration-hours: uint, purpose: (string-ascii 100) }
)

;; Public Functions

;; Register a new artist profile
(define-public (register-artist (name (string-ascii 100)) (bio (string-ascii 500)) 
                               (location (string-ascii 100)) (contact-info (string-ascii 200))
                               (portfolio-url (string-ascii 200)))
  (let
    (
      (new-artist-id (+ (var-get artist-counter) u1))
      (current-time u1000000)
    )
    (asserts! (is-none (map-get? artist-by-principal tx-sender)) ERR_ALREADY_EXISTS)
    (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
    
    (map-set artists
      { artist-id: new-artist-id }
      {
        owner: tx-sender,
        name: name,
        bio: bio,
        location: location,
        contact-info: contact-info,
        portfolio-url: portfolio-url,
        created-at: current-time,
        updated-at: current-time,
        verification-status: false,
        total-projects: u0,
        reputation-score: u50
      }
    )
    
    (map-set artist-by-principal tx-sender new-artist-id)
    (var-set artist-counter new-artist-id)
    (ok new-artist-id)
  )
)

;; Update artist profile
(define-public (update-artist-profile (artist-id uint) (name (string-ascii 100)) 
                                     (bio (string-ascii 500)) (location (string-ascii 100))
                                     (contact-info (string-ascii 200)) (portfolio-url (string-ascii 200)))
  (let
    (
      (artist-data (unwrap! (map-get? artists { artist-id: artist-id }) ERR_ARTIST_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (is-eq tx-sender (get owner artist-data)) ERR_UNAUTHORIZED)
    (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
    
    (map-set artists
      { artist-id: artist-id }
      (merge artist-data {
        name: name,
        bio: bio,
        location: location,
        contact-info: contact-info,
        portfolio-url: portfolio-url,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Add or update artist skill
(define-public (add-artist-skill (artist-id uint) (skill (string-ascii 50)) (level uint))
  (let
    (
      (artist-data (unwrap! (map-get? artists { artist-id: artist-id }) ERR_ARTIST_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get owner artist-data)) ERR_UNAUTHORIZED)
    (asserts! (and (>= level u1) (<= level u10)) ERR_INVALID_SKILL_LEVEL)
    (asserts! (> (len skill) u0) ERR_INVALID_PARAMS)
    
    (map-set artist-skills
      { artist-id: artist-id, skill: skill }
      { level: level, verified: false }
    )
    (ok true)
  )
)

;; Register a creative space
(define-public (register-creative-space (name (string-ascii 100)) (description (string-ascii 300))
                                       (location (string-ascii 150)) (capacity uint) (hourly-rate uint)
                                       (amenities (string-ascii 200)) (contact-info (string-ascii 150)))
  (let
    (
      (new-space-id (+ (var-get space-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
    (asserts! (> capacity u0) ERR_INVALID_PARAMS)
    
    (map-set creative-spaces
      { space-id: new-space-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        location: location,
        capacity: capacity,
        hourly-rate: hourly-rate,
        available: true,
        amenities: amenities,
        contact-info: contact-info,
        created-at: current-time
      }
    )
    
    (var-set space-counter new-space-id)
    (ok new-space-id)
  )
)

;; Create a collaboration project
(define-public (create-collaboration-project (title (string-ascii 100)) (description (string-ascii 400))
                                           (required-skills (string-ascii 200)) (budget uint)
                                           (start-date uint) (end-date uint) (max-collaborators uint))
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> max-collaborators u0) ERR_INVALID_PARAMS)
    (asserts! (> end-date start-date) ERR_INVALID_PARAMS)
    
    (map-set collaboration-projects
      { project-id: new-project-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        required-skills: required-skills,
        budget: budget,
        status: "open",
        start-date: start-date,
        end-date: end-date,
        max-collaborators: max-collaborators,
        current-collaborators: u0,
        created-at: current-time
      }
    )
    
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Join a collaboration project
(define-public (join-collaboration-project (project-id uint) (artist-id uint) (role (string-ascii 50)))
  (let
    (
      (project-data (unwrap! (map-get? collaboration-projects { project-id: project-id }) ERR_PROJECT_NOT_FOUND))
      (artist-data (unwrap! (map-get? artists { artist-id: artist-id }) ERR_ARTIST_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (is-eq tx-sender (get owner artist-data)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status project-data) "open") ERR_INVALID_PARAMS)
    (asserts! (< (get current-collaborators project-data) (get max-collaborators project-data)) ERR_INVALID_PARAMS)
    (asserts! (is-none (map-get? project-collaborators { project-id: project-id, artist-id: artist-id })) ERR_ALREADY_EXISTS)
    
    (map-set project-collaborators
      { project-id: project-id, artist-id: artist-id }
      { role: role, joined-at: current-time, contribution-score: u0 }
    )
    
    (map-set collaboration-projects
      { project-id: project-id }
      (merge project-data { current-collaborators: (+ (get current-collaborators project-data) u1) })
    )
    (ok true)
  )
)

;; Create an exhibition opportunity
(define-public (create-exhibition (title (string-ascii 100)) (description (string-ascii 300))
                                 (venue (string-ascii 150)) (start-date uint) (end-date uint)
                                 (application-deadline uint) (max-participants uint)
                                 (entry-fee uint) (prize-pool uint))
  (let
    (
      (new-exhibition-id (+ (var-get exhibition-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> end-date start-date) ERR_INVALID_PARAMS)
    (asserts! (> application-deadline current-time) ERR_INVALID_PARAMS)
    (asserts! (> max-participants u0) ERR_INVALID_PARAMS)
    
    (map-set exhibitions
      { exhibition-id: new-exhibition-id }
      {
        organizer: tx-sender,
        title: title,
        description: description,
        venue: venue,
        start-date: start-date,
        end-date: end-date,
        application-deadline: application-deadline,
        max-participants: max-participants,
        current-participants: u0,
        entry-fee: entry-fee,
        prize-pool: prize-pool,
        status: "open",
        created-at: current-time
      }
    )
    
    (var-set exhibition-counter new-exhibition-id)
    (ok new-exhibition-id)
  )
)

;; Apply to an exhibition
(define-public (apply-to-exhibition (exhibition-id uint) (artist-id uint) (artwork-description (string-ascii 300)))
  (let
    (
      (exhibition-data (unwrap! (map-get? exhibitions { exhibition-id: exhibition-id }) ERR_PROJECT_NOT_FOUND))
      (artist-data (unwrap! (map-get? artists { artist-id: artist-id }) ERR_ARTIST_NOT_FOUND))
      (current-time u1000000)
    )
    (asserts! (is-eq tx-sender (get owner artist-data)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status exhibition-data) "open") ERR_INVALID_PARAMS)
    (asserts! (< current-time (get application-deadline exhibition-data)) ERR_INVALID_PARAMS)
    (asserts! (< (get current-participants exhibition-data) (get max-participants exhibition-data)) ERR_INVALID_PARAMS)
    (asserts! (is-none (map-get? exhibition-applications { exhibition-id: exhibition-id, artist-id: artist-id })) ERR_ALREADY_EXISTS)
    
    (map-set exhibition-applications
      { exhibition-id: exhibition-id, artist-id: artist-id }
      { application-date: current-time, status: "pending", artwork-description: artwork-description }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get artist profile by ID
(define-read-only (get-artist (artist-id uint))
  (map-get? artists { artist-id: artist-id })
)

;; Get artist ID by principal
(define-read-only (get-artist-by-principal (artist-principal principal))
  (map-get? artist-by-principal artist-principal)
)

;; Get artist skill
(define-read-only (get-artist-skill (artist-id uint) (skill (string-ascii 50)))
  (map-get? artist-skills { artist-id: artist-id, skill: skill })
)

;; Get creative space details
(define-read-only (get-creative-space (space-id uint))
  (map-get? creative-spaces { space-id: space-id })
)

;; Get collaboration project details
(define-read-only (get-collaboration-project (project-id uint))
  (map-get? collaboration-projects { project-id: project-id })
)

;; Get project collaborator info
(define-read-only (get-project-collaborator (project-id uint) (artist-id uint))
  (map-get? project-collaborators { project-id: project-id, artist-id: artist-id })
)

;; Get exhibition details
(define-read-only (get-exhibition (exhibition-id uint))
  (map-get? exhibitions { exhibition-id: exhibition-id })
)

;; Get exhibition application
(define-read-only (get-exhibition-application (exhibition-id uint) (artist-id uint))
  (map-get? exhibition-applications { exhibition-id: exhibition-id, artist-id: artist-id })
)

;; Get current counters
(define-read-only (get-counters)
  {
    artists: (var-get artist-counter),
    spaces: (var-get space-counter),
    projects: (var-get project-counter),
    exhibitions: (var-get exhibition-counter),
    collaborations: (var-get collaboration-counter)
  }
)

