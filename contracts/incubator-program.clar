;; Innovation Grant and Funding Contract
;; Distributes funding for research and development projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-APPLICATION-EXISTS (err u301))
(define-constant ERR-APPLICATION-NOT-FOUND (err u302))
(define-constant ERR-INVALID-STATUS (err u303))
(define-constant ERR-INSUFFICIENT-FUNDS (err u304))
(define-constant ERR-INVALID-INPUT (err u305))
(define-constant ERR-DEADLINE-PASSED (err u306))

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var next-application-id uint u1)
(define-data-var total-applications uint u0)
(define-data-var total-funds-available uint u100000000)
(define-data-var total-funds-allocated uint u0)

;; Data Maps
(define-map grant-applications
  { application-id: uint }
  {
    title: (string-ascii 200),
    description: (string-ascii 1000),
    applicant: principal,
    funding-requested: uint,
    funding-approved: uint,
    funding-disbursed: uint,
    status: (string-ascii 20),
    application-date: uint,
    review-deadline: uint,
    approval-date: (optional uint),
    project-category: (string-ascii 50),
    expected-duration: uint,
    milestones-total: uint,
    milestones-completed: uint
  }
)

(define-map applicant-profiles
  { applicant: principal }
  {
    name: (string-ascii 100),
    organization: (string-ascii 100),
    expertise: (string-ascii 300),
    previous-grants: uint,
    success-rate: uint,
    total-funding-received: uint,
    active-projects: uint
  }
)

(define-map grant-reviewers
  { reviewer: principal }
  {
    name: (string-ascii 100),
    expertise-areas: (string-ascii 300),
    reviews-completed: uint,
    average-review-time: uint,
    active: bool
  }
)

(define-map application-reviews
  { application-id: uint, reviewer: principal }
  {
    technical-score: uint,
    innovation-score: uint,
    feasibility-score: uint,
    impact-score: uint,
    overall-score: uint,
    comments: (string-ascii 500),
    review-date: uint,
    recommendation: (string-ascii 20)
  }
)

(define-map project-milestones
  { application-id: uint, milestone-id: uint }
  {
    description: (string-ascii 300),
    funding-percentage: uint,
    target-date: uint,
    completion-date: (optional uint),
    deliverables: (string-ascii 500),
    status: (string-ascii 20),
    reviewer-approved: bool
  }
)

(define-map funding-disbursements
  { application-id: uint, disbursement-id: uint }
  {
    amount: uint,
    disbursement-date: uint,
    milestone-id: uint,
    transaction-hash: (optional (buff 32)),
    status: (string-ascii 20)
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-admin)
  (is-contract-owner)
)

(define-private (is-authorized-reviewer)
  (match (map-get? grant-reviewers { reviewer: tx-sender })
    reviewer-data (get active reviewer-data)
    false
  )
)

;; Applicant Registration
(define-public (register-applicant
  (name (string-ascii 100))
  (organization (string-ascii 100))
  (expertise (string-ascii 300))
)
  (begin
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len organization) u0) ERR-INVALID-INPUT)

    (map-set applicant-profiles
      { applicant: tx-sender }
      {
        name: name,
        organization: organization,
        expertise: expertise,
        previous-grants: u0,
        success-rate: u100,
        total-funding-received: u0,
        active-projects: u0
      }
    )

    (ok true)
  )
)

;; Submit Grant Application
(define-public (submit-application
  (title (string-ascii 200))
  (description (string-ascii 1000))
  (funding-requested uint)
  (project-category (string-ascii 50))
  (expected-duration uint)
  (milestones-total uint)
)
  (let
    (
      (application-id (var-get next-application-id))
      (applicant-data (unwrap! (map-get? applicant-profiles { applicant: tx-sender }) ERR-NOT-AUTHORIZED))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> funding-requested u0) ERR-INVALID-INPUT)
    (asserts! (< funding-requested u5000000) ERR-INVALID-INPUT)
    (asserts! (> expected-duration u0) ERR-INVALID-INPUT)
    (asserts! (> milestones-total u0) ERR-INVALID-INPUT)
    (asserts! (< milestones-total u10) ERR-INVALID-INPUT)

    (map-set grant-applications
      { application-id: application-id }
      {
        title: title,
        description: description,
        applicant: tx-sender,
        funding-requested: funding-requested,
        funding-approved: u0,
        funding-disbursed: u0,
        status: "submitted",
        application-date: block-height,
        review-deadline: (+ block-height u1440),
        approval-date: none,
        project-category: project-category,
        expected-duration: expected-duration,
        milestones-total: milestones-total,
        milestones-completed: u0
      }
    )

    (var-set next-application-id (+ application-id u1))
    (var-set total-applications (+ (var-get total-applications) u1))

    (ok application-id)
  )
)

;; Register Reviewer
(define-public (register-reviewer
  (reviewer principal)
  (name (string-ascii 100))
  (expertise-areas (string-ascii 300))
)
  (begin
    (asserts! (is-authorized-admin) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)

    (map-set grant-reviewers
      { reviewer: reviewer }
      {
        name: name,
        expertise-areas: expertise-areas,
        reviews-completed: u0,
        average-review-time: u0,
        active: true
      }
    )

    (ok true)
  )
)

;; Submit Review
(define-public (submit-review
  (application-id uint)
  (technical-score uint)
  (innovation-score uint)
  (feasibility-score uint)
  (impact-score uint)
  (comments (string-ascii 500))
  (recommendation (string-ascii 20))
)
  (let
    (
      (application-data (unwrap! (map-get? grant-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
      (reviewer-data (unwrap! (map-get? grant-reviewers { reviewer: tx-sender }) ERR-NOT-AUTHORIZED))
      (overall-score (/ (+ technical-score innovation-score feasibility-score impact-score) u4))
    )
    (asserts! (get active reviewer-data) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application-data) "submitted") ERR-INVALID-STATUS)
    (asserts! (< block-height (get review-deadline application-data)) ERR-DEADLINE-PASSED)
    (asserts! (<= technical-score u10) ERR-INVALID-INPUT)
    (asserts! (<= innovation-score u10) ERR-INVALID-INPUT)
    (asserts! (<= feasibility-score u10) ERR-INVALID-INPUT)
    (asserts! (<= impact-score u10) ERR-INVALID-INPUT)

    (map-set application-reviews
      { application-id: application-id, reviewer: tx-sender }
      {
        technical-score: technical-score,
        innovation-score: innovation-score,
        feasibility-score: feasibility-score,
        impact-score: impact-score,
        overall-score: overall-score,
        comments: comments,
        review-date: block-height,
        recommendation: recommendation
      }
    )

    (map-set grant-reviewers
      { reviewer: tx-sender }
      (merge reviewer-data {
        reviews-completed: (+ (get reviews-completed reviewer-data) u1)
      })
    )

    (ok true)
  )
)

;; Approve Grant Application
(define-public (approve-application (application-id uint) (approved-amount uint))
  (let
    (
      (application-data (unwrap! (map-get? grant-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
      (applicant-data (unwrap! (map-get? applicant-profiles { applicant: (get applicant application-data) }) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (is-authorized-admin) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application-data) "submitted") ERR-INVALID-STATUS)
    (asserts! (<= approved-amount (get funding-requested application-data)) ERR-INVALID-INPUT)
    (asserts! (<= (+ (var-get total-funds-allocated) approved-amount) (var-get total-funds-available)) ERR-INSUFFICIENT-FUNDS)

    (map-set grant-applications
      { application-id: application-id }
      (merge application-data {
        status: "approved",
        funding-approved: approved-amount,
        approval-date: (some block-height)
      })
    )

    (map-set applicant-profiles
      { applicant: (get applicant application-data) }
      (merge applicant-data {
        previous-grants: (+ (get previous-grants applicant-data) u1),
        active-projects: (+ (get active-projects applicant-data) u1)
      })
    )

    (var-set total-funds-allocated (+ (var-get total-funds-allocated) approved-amount))

    (ok true)
  )
)

;; Create Project Milestone
(define-public (create-milestone
  (application-id uint)
  (milestone-id uint)
  (description (string-ascii 300))
  (funding-percentage uint)
  (target-date uint)
  (deliverables (string-ascii 500))
)
  (let
    (
      (application-data (unwrap! (map-get? grant-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (or (is-authorized-admin) (is-eq tx-sender (get applicant application-data))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application-data) "approved") ERR-INVALID-STATUS)
    (asserts! (> target-date block-height) ERR-INVALID-INPUT)
    (asserts! (<= funding-percentage u100) ERR-INVALID-INPUT)

    (map-set project-milestones
      { application-id: application-id, milestone-id: milestone-id }
      {
        description: description,
        funding-percentage: funding-percentage,
        target-date: target-date,
        completion-date: none,
        deliverables: deliverables,
        status: "active",
        reviewer-approved: false
      }
    )

    (ok true)
  )
)

;; Complete Milestone
(define-public (complete-milestone (application-id uint) (milestone-id uint))
  (let
    (
      (application-data (unwrap! (map-get? grant-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
      (milestone-data (unwrap! (map-get? project-milestones { application-id: application-id, milestone-id: milestone-id }) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get applicant application-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status milestone-data) "active") ERR-INVALID-STATUS)

    (map-set project-milestones
      { application-id: application-id, milestone-id: milestone-id }
      (merge milestone-data {
        status: "completed",
        completion-date: (some block-height)
      })
    )

    (ok true)
  )
)

;; Approve Milestone and Disburse Funds
(define-public (approve-milestone-and-disburse (application-id uint) (milestone-id uint) (disbursement-id uint))
  (let
    (
      (application-data (unwrap! (map-get? grant-applications { application-id: application-id }) ERR-APPLICATION-NOT-FOUND))
      (milestone-data (unwrap! (map-get? project-milestones { application-id: application-id, milestone-id: milestone-id }) ERR-APPLICATION-NOT-FOUND))
      (disbursement-amount (/ (* (get funding-approved application-data) (get funding-percentage milestone-data)) u100))
    )
    (asserts! (is-authorized-admin) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status milestone-data) "completed") ERR-INVALID-STATUS)
    (asserts! (not (get reviewer-approved milestone-data)) ERR-INVALID-STATUS)

    (map-set project-milestones
      { application-id: application-id, milestone-id: milestone-id }
      (merge milestone-data { reviewer-approved: true })
    )

    (map-set funding-disbursements
      { application-id: application-id, disbursement-id: disbursement-id }
      {
        amount: disbursement-amount,
        disbursement-date: block-height,
        milestone-id: milestone-id,
        transaction-hash: none,
        status: "processed"
      }
    )

    (map-set grant-applications
      { application-id: application-id }
      (merge application-data {
        funding-disbursed: (+ (get funding-disbursed application-data) disbursement-amount),
        milestones-completed: (+ (get milestones-completed application-data) u1)
      })
    )

    (ok disbursement-amount)
  )
)

;; Read-only Functions
(define-read-only (get-application (application-id uint))
  (map-get? grant-applications { application-id: application-id })
)

(define-read-only (get-applicant-profile (applicant principal))
  (map-get? applicant-profiles { applicant: applicant })
)

(define-read-only (get-reviewer (reviewer principal))
  (map-get? grant-reviewers { reviewer: reviewer })
)

(define-read-only (get-review (application-id uint) (reviewer principal))
  (map-get? application-reviews { application-id: application-id, reviewer: reviewer })
)

(define-read-only (get-milestone (application-id uint) (milestone-id uint))
  (map-get? project-milestones { application-id: application-id, milestone-id: milestone-id })
)

(define-read-only (get-disbursement (application-id uint) (disbursement-id uint))
  (map-get? funding-disbursements { application-id: application-id, disbursement-id: disbursement-id })
)

(define-read-only (get-funding-stats)
  {
    total-available: (var-get total-funds-available),
    total-allocated: (var-get total-funds-allocated),
    remaining: (- (var-get total-funds-available) (var-get total-funds-allocated)),
    total-applications: (var-get total-applications)
  }
)

;; Admin Functions
(define-public (add-funds (amount uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set total-funds-available (+ (var-get total-funds-available) amount))
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)
