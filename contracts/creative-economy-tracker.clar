;; creative-economy-tracker
;; Monitor art sales, creative workshops, cultural tourism, and economic impact 
;; of arts activities on community development

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_SALE_NOT_FOUND (err u2))
(define-constant ERR_WORKSHOP_NOT_FOUND (err u3))
(define-constant ERR_INVALID_PARAMS (err u4))
(define-constant ERR_ALREADY_EXISTS (err u5))
(define-constant ERR_INSUFFICIENT_BALANCE (err u6))
(define-constant ERR_INVALID_STATUS (err u7))
(define-constant ERR_BUSINESS_NOT_FOUND (err u8))
(define-constant ERR_REPORT_NOT_FOUND (err u9))
(define-constant ERR_ACCESS_DENIED (err u10))

;; Economic Categories
(define-constant CATEGORY_ART_SALES "art-sales")
(define-constant CATEGORY_WORKSHOPS "workshops")
(define-constant CATEGORY_TOURISM "tourism")
(define-constant CATEGORY_EVENTS "events")
(define-constant CATEGORY_SERVICES "services")

;; Data Variables
(define-data-var sale-counter uint u0)
(define-data-var workshop-counter uint u0)
(define-data-var business-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var tourism-counter uint u0)
(define-data-var admin principal CONTRACT_OWNER)
(define-data-var total-economic-impact uint u0)
(define-data-var quarterly-revenue uint u0)
(define-data-var active-businesses uint u0)

;; Art Sales Tracking
(define-map art-sales
  { sale-id: uint }
  {
    artist: principal,
    buyer: principal,
    artwork-title: (string-ascii 150),
    artwork-type: (string-ascii 50),
    sale-price: uint,
    commission-rate: uint,
    platform-fee: uint,
    net-artist-payment: uint,
    sale-date: uint,
    payment-status: (string-ascii 20),
    delivery-status: (string-ascii 20),
    location: (string-ascii 100),
    created-at: uint
  }
)

;; Creative Workshops
(define-map creative-workshops
  { workshop-id: uint }
  {
    instructor: principal,
    title: (string-ascii 150),
    description: (string-ascii 400),
    category: (string-ascii 50),
    duration-hours: uint,
    max-participants: uint,
    current-participants: uint,
    price-per-person: uint,
    total-revenue: uint,
    materials-cost: uint,
    venue-cost: uint,
    net-profit: uint,
    workshop-date: uint,
    status: (string-ascii 20),
    location: (string-ascii 100),
    created-at: uint
  }
)

;; Creative Businesses Registry
(define-map creative-businesses
  { business-id: uint }
  {
    owner: principal,
    business-name: (string-ascii 150),
    business-type: (string-ascii 50),
    description: (string-ascii 300),
    location: (string-ascii 150),
    employees: uint,
    monthly-revenue: uint,
    quarterly-revenue: uint,
    annual-revenue: uint,
    tax-contribution: uint,
    community-impact-score: uint,
    registration-date: uint,
    last-updated: uint,
    status: (string-ascii 20)
  }
)

;; Cultural Tourism Tracking
(define-map cultural-tourism
  { tourism-id: uint }
  {
    event-organizer: principal,
    event-name: (string-ascii 150),
    event-type: (string-ascii 50),
    location: (string-ascii 150),
    visitor-count: uint,
    local-visitors: uint,
    out_of_town-visitors: uint,
    international-visitors: uint,
    estimated-spending: uint,
    hotel-bookings: uint,
    restaurant-revenue: uint,
    transportation-revenue: uint,
    event-date: uint,
    duration-days: uint,
    economic-impact: uint,
    created-at: uint
  }
)

;; Economic Impact Reports
(define-map economic-reports
  { report-id: uint }
  {
    reporter: principal,
    report-title: (string-ascii 150),
    report-period: (string-ascii 50),
    total-revenue: uint,
    jobs-created: uint,
    jobs-sustained: uint,
    tax-revenue: uint,
    community-investment: uint,
    cultural-events: uint,
    visitor-impact: uint,
    business-growth: uint,
    report-date: uint,
    approved: bool,
    created-at: uint
  }
)

;; Market Trends Analysis
(define-map market-trends
  { trend-id: uint }
  {
    category: (string-ascii 50),
    time-period: (string-ascii 30),
    average-price: uint,
    sales-volume: uint,
    market-growth: uint,
    popular-styles: (string-ascii 200),
    demand-indicators: (string-ascii 200),
    supply-indicators: (string-ascii 200),
    analysis-date: uint,
    analyst: principal
  }
)

;; Workshop Participants
(define-map workshop-participants
  { workshop-id: uint, participant: principal }
  {
    registration-date: uint,
    payment-status: (string-ascii 20),
    attendance-status: (string-ascii 20),
    feedback-score: uint,
    completion-certificate: bool
  }
)

;; Business Revenue Tracking
(define-map monthly-business-revenue
  { business-id: uint, year: uint, month: uint }
  {
    revenue: uint,
    expenses: uint,
    profit: uint,
    employee-costs: uint,
    material-costs: uint,
    marketing-costs: uint,
    updated-at: uint
  }
)

;; Community Economic Metrics
(define-map community-metrics
  { metric-id: uint }
  {
    metric-name: (string-ascii 100),
    metric-value: uint,
    metric-unit: (string-ascii 20),
    measurement-date: uint,
    data-source: (string-ascii 100),
    verified: bool
  }
)

;; Public Functions

;; Record an art sale
(define-public (record-art-sale (artist principal) (buyer principal) (artwork-title (string-ascii 150))
                               (artwork-type (string-ascii 50)) (sale-price uint) (commission-rate uint)
                               (location (string-ascii 100)))
  (let
    (
      (new-sale-id (+ (var-get sale-counter) u1))
      (current-time u1000000)
      (platform-fee (/ (* sale-price u5) u100)) ;; 5% platform fee
      (commission-amount (/ (* sale-price commission-rate) u100))
      (net-payment (- (- sale-price platform-fee) commission-amount))
    )
    (asserts! (> sale-price u0) ERR_INVALID_PARAMS)
    (asserts! (> (len artwork-title) u0) ERR_INVALID_PARAMS)
    (asserts! (<= commission-rate u50) ERR_INVALID_PARAMS)
    
    (map-set art-sales
      { sale-id: new-sale-id }
      {
        artist: artist,
        buyer: buyer,
        artwork-title: artwork-title,
        artwork-type: artwork-type,
        sale-price: sale-price,
        commission-rate: commission-rate,
        platform-fee: platform-fee,
        net-artist-payment: net-payment,
        sale-date: current-time,
        payment-status: "pending",
        delivery-status: "pending",
        location: location,
        created-at: current-time
      }
    )
    
    ;; Update total economic impact
    (var-set total-economic-impact (+ (var-get total-economic-impact) sale-price))
    (var-set sale-counter new-sale-id)
    (ok new-sale-id)
  )
)

;; Create a creative workshop
(define-public (create-creative-workshop (title (string-ascii 150)) (description (string-ascii 400))
                                        (category (string-ascii 50)) (duration-hours uint) (max-participants uint)
                                        (price-per-person uint) (materials-cost uint) (venue-cost uint)
                                        (workshop-date uint) (location (string-ascii 100)))
  (let
    (
      (new-workshop-id (+ (var-get workshop-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len title) u0) ERR_INVALID_PARAMS)
    (asserts! (> max-participants u0) ERR_INVALID_PARAMS)
    (asserts! (> workshop-date current-time) ERR_INVALID_PARAMS)
    
    (map-set creative-workshops
      { workshop-id: new-workshop-id }
      {
        instructor: tx-sender,
        title: title,
        description: description,
        category: category,
        duration-hours: duration-hours,
        max-participants: max-participants,
        current-participants: u0,
        price-per-person: price-per-person,
        total-revenue: u0,
        materials-cost: materials-cost,
        venue-cost: venue-cost,
        net-profit: u0,
        workshop-date: workshop-date,
        status: "scheduled",
        location: location,
        created-at: current-time
      }
    )
    
    (var-set workshop-counter new-workshop-id)
    (ok new-workshop-id)
  )
)

;; Register for a workshop
(define-public (register-for-workshop (workshop-id uint))
  (let
    (
      (workshop-data (unwrap! (map-get? creative-workshops { workshop-id: workshop-id }) ERR_WORKSHOP_NOT_FOUND))
      (current-time u1000000)
      (new-participant-count (+ (get current-participants workshop-data) u1))
      (new-revenue (+ (get total-revenue workshop-data) (get price-per-person workshop-data)))
      (new-profit (- (- new-revenue (get materials-cost workshop-data)) (get venue-cost workshop-data)))
    )
    (asserts! (< (get current-participants workshop-data) (get max-participants workshop-data)) ERR_INVALID_PARAMS)
    (asserts! (is-eq (get status workshop-data) "scheduled") ERR_INVALID_STATUS)
    (asserts! (is-none (map-get? workshop-participants { workshop-id: workshop-id, participant: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set workshop-participants
      { workshop-id: workshop-id, participant: tx-sender }
      {
        registration-date: current-time,
        payment-status: "pending",
        attendance-status: "registered",
        feedback-score: u0,
        completion-certificate: false
      }
    )
    
    (map-set creative-workshops
      { workshop-id: workshop-id }
      (merge workshop-data {
        current-participants: new-participant-count,
        total-revenue: new-revenue,
        net-profit: new-profit
      })
    )
    
    ;; Update total economic impact
    (var-set total-economic-impact (+ (var-get total-economic-impact) (get price-per-person workshop-data)))
    (ok true)
  )
)

;; Register a creative business
(define-public (register-creative-business (business-name (string-ascii 150)) (business-type (string-ascii 50))
                                          (description (string-ascii 300)) (location (string-ascii 150))
                                          (employees uint) (monthly-revenue uint))
  (let
    (
      (new-business-id (+ (var-get business-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len business-name) u0) ERR_INVALID_PARAMS)
    (asserts! (> (len business-type) u0) ERR_INVALID_PARAMS)
    
    (map-set creative-businesses
      { business-id: new-business-id }
      {
        owner: tx-sender,
        business-name: business-name,
        business-type: business-type,
        description: description,
        location: location,
        employees: employees,
        monthly-revenue: monthly-revenue,
        quarterly-revenue: (* monthly-revenue u3),
        annual-revenue: (* monthly-revenue u12),
        tax-contribution: (/ (* monthly-revenue u12 u15) u100), ;; 15% tax rate
        community-impact-score: u50,
        registration-date: current-time,
        last-updated: current-time,
        status: "active"
      }
    )
    
    ;; Update counters
    (var-set business-counter new-business-id)
    (var-set active-businesses (+ (var-get active-businesses) u1))
    (var-set total-economic-impact (+ (var-get total-economic-impact) (* monthly-revenue u12)))
    (ok new-business-id)
  )
)

;; Record cultural tourism event
(define-public (record-cultural-tourism (event-name (string-ascii 150)) (event-type (string-ascii 50))
                                       (location (string-ascii 150)) (visitor-count uint) (local-visitors uint)
                                       (out_of_town-visitors uint) (international-visitors uint)
                                       (estimated-spending uint) (duration-days uint))
  (let
    (
      (new-tourism-id (+ (var-get tourism-counter) u1))
      (current-time u1000000)
      (hotel-revenue (/ (* estimated-spending u30) u100))
      (restaurant-revenue (/ (* estimated-spending u25) u100))
      (transport-revenue (/ (* estimated-spending u15) u100))
      (economic-impact-amount estimated-spending)
    )
    (asserts! (> (len event-name) u0) ERR_INVALID_PARAMS)
    (asserts! (> visitor-count u0) ERR_INVALID_PARAMS)
    (asserts! (is-eq visitor-count (+ (+ local-visitors out_of_town-visitors) international-visitors)) ERR_INVALID_PARAMS)
    
    (map-set cultural-tourism
      { tourism-id: new-tourism-id }
      {
        event-organizer: tx-sender,
        event-name: event-name,
        event-type: event-type,
        location: location,
        visitor-count: visitor-count,
        local-visitors: local-visitors,
        out_of_town-visitors: out_of_town-visitors,
        international-visitors: international-visitors,
        estimated-spending: estimated-spending,
        hotel-bookings: (/ out_of_town-visitors u3), ;; Estimate 1/3 need hotels
        restaurant-revenue: restaurant-revenue,
        transportation-revenue: transport-revenue,
        event-date: current-time,
        duration-days: duration-days,
        economic-impact: economic-impact-amount,
        created-at: current-time
      }
    )
    
    ;; Update total economic impact
    (var-set tourism-counter new-tourism-id)
    (var-set total-economic-impact (+ (var-get total-economic-impact) estimated-spending))
    (ok new-tourism-id)
  )
)

;; Generate economic impact report
(define-public (generate-economic-report (report-title (string-ascii 150)) (report-period (string-ascii 50))
                                        (total-revenue uint) (jobs-created uint) (jobs-sustained uint)
                                        (tax-revenue uint) (community-investment uint) (cultural-events uint)
                                        (visitor-impact uint) (business-growth uint))
  (let
    (
      (new-report-id (+ (var-get report-counter) u1))
      (current-time u1000000)
    )
    (asserts! (> (len report-title) u0) ERR_INVALID_PARAMS)
    
    (map-set economic-reports
      { report-id: new-report-id }
      {
        reporter: tx-sender,
        report-title: report-title,
        report-period: report-period,
        total-revenue: total-revenue,
        jobs-created: jobs-created,
        jobs-sustained: jobs-sustained,
        tax-revenue: tax-revenue,
        community-investment: community-investment,
        cultural-events: cultural-events,
        visitor-impact: visitor-impact,
        business-growth: business-growth,
        report-date: current-time,
        approved: false,
        created-at: current-time
      }
    )
    
    (var-set report-counter new-report-id)
    (ok new-report-id)
  )
)

;; Update business monthly revenue
(define-public (update-business-revenue (business-id uint) (year uint) (month uint) (revenue uint) 
                                       (expenses uint) (employee-costs uint) (material-costs uint) (marketing-costs uint))
  (let
    (
      (business-data (unwrap! (map-get? creative-businesses { business-id: business-id }) ERR_BUSINESS_NOT_FOUND))
      (current-time u1000000)
      (profit (- revenue expenses))
    )
    (asserts! (is-eq tx-sender (get owner business-data)) ERR_UNAUTHORIZED)
    (asserts! (and (>= month u1) (<= month u12)) ERR_INVALID_PARAMS)
    (asserts! (>= year u2023) ERR_INVALID_PARAMS)
    
    (map-set monthly-business-revenue
      { business-id: business-id, year: year, month: month }
      {
        revenue: revenue,
        expenses: expenses,
        profit: profit,
        employee-costs: employee-costs,
        material-costs: material-costs,
        marketing-costs: marketing-costs,
        updated-at: current-time
      }
    )
    
    ;; Update business quarterly revenue if applicable
    (var-set quarterly-revenue (+ (var-get quarterly-revenue) revenue))
    (ok true)
  )
)

;; Read-Only Functions

;; Get art sale details
(define-read-only (get-art-sale (sale-id uint))
  (map-get? art-sales { sale-id: sale-id })
)

;; Get creative workshop details
(define-read-only (get-creative-workshop (workshop-id uint))
  (map-get? creative-workshops { workshop-id: workshop-id })
)

;; Get creative business details
(define-read-only (get-creative-business (business-id uint))
  (map-get? creative-businesses { business-id: business-id })
)

;; Get cultural tourism event
(define-read-only (get-cultural-tourism (tourism-id uint))
  (map-get? cultural-tourism { tourism-id: tourism-id })
)

;; Get economic report
(define-read-only (get-economic-report (report-id uint))
  (map-get? economic-reports { report-id: report-id })
)

;; Get workshop participant info
(define-read-only (get-workshop-participant (workshop-id uint) (participant principal))
  (map-get? workshop-participants { workshop-id: workshop-id, participant: participant })
)

;; Get business monthly revenue
(define-read-only (get-business-monthly-revenue (business-id uint) (year uint) (month uint))
  (map-get? monthly-business-revenue { business-id: business-id, year: year, month: month })
)

;; Get overall economic metrics
(define-read-only (get-economic-overview)
  {
    total-impact: (var-get total-economic-impact),
    quarterly-revenue: (var-get quarterly-revenue),
    active-businesses: (var-get active-businesses),
    total-sales: (var-get sale-counter),
    total-workshops: (var-get workshop-counter),
    tourism-events: (var-get tourism-counter)
  }
)

;; Get current counters
(define-read-only (get-counters)
  {
    sales: (var-get sale-counter),
    workshops: (var-get workshop-counter),
    businesses: (var-get business-counter),
    reports: (var-get report-counter),
    tourism: (var-get tourism-counter)
  }
)

