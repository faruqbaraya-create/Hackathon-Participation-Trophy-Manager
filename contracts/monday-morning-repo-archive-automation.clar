;; Monday Morning Repo Archive Automation
;; Automatically archives hackathon repositories exactly 72 hours after submission deadline

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-archived (err u102))
(define-constant err-too-early (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-already-exists (err u106))

;; 72 hours in blocks (assuming 10 minute block times = 432 blocks)
(define-constant archive-delay u432)

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var total-archived uint u0)

;; Data Maps
(define-map projects
    { project-id: uint }
    {
        project-name: (string-ascii 100),
        repository-url: (string-ascii 200),
        owner: principal,
        submission-block: uint,
        archive-block: uint,
        is-archived: bool,
        is-verified: bool,
        created-at: uint
    }
)

(define-map project-owner-index
    { owner: principal, index: uint }
    { project-id: uint }
)

(define-map owner-project-count
    { owner: principal }
    { count: uint }
)

;; Private Functions

(define-private (is-project-owner (project-id uint) (caller principal))
    (match (map-get? projects { project-id: project-id })
        project (is-eq (get owner project) caller)
        false
    )
)

(define-private (calculate-archive-block (submission-block uint))
    (+ submission-block archive-delay)
)

(define-private (increment-project-counter)
    (let ((current (var-get project-counter)))
        (var-set project-counter (+ current u1))
        current
    )
)

(define-private (increment-owner-count (owner principal))
    (let (
        (current-count (default-to u0 (get count (map-get? owner-project-count { owner: owner }))))
    )
        (map-set owner-project-count
            { owner: owner }
            { count: (+ current-count u1) }
        )
        current-count
    )
)

;; Public Functions

;; Register a new hackathon project
(define-public (register-project (project-name (string-ascii 100)) (repository-url (string-ascii 200)) (submission-block uint))
    (let (
        (new-project-id (+ (var-get project-counter) u1))
        (archive-block (calculate-archive-block submission-block))
        (owner-index (increment-owner-count tx-sender))
    )
        (asserts! (> (len project-name) u0) err-invalid-input)
        (asserts! (> (len repository-url) u0) err-invalid-input)
        (asserts! (> submission-block u0) err-invalid-input)
        
        (map-set projects
            { project-id: new-project-id }
            {
                project-name: project-name,
                repository-url: repository-url,
                owner: tx-sender,
                submission-block: submission-block,
                archive-block: archive-block,
                is-archived: false,
                is-verified: false,
                created-at: stacks-block-height
            }
        )
        
        (map-set project-owner-index
            { owner: tx-sender, index: owner-index }
            { project-id: new-project-id }
        )
        
        (var-set project-counter new-project-id)
        (ok new-project-id)
    )
)

;; Archive a project after 72 hours
(define-public (archive-project (project-id uint))
    (let (
        (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
        (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
        (asserts! (not (get is-archived project)) err-already-archived)
        (asserts! (>= stacks-block-height (get archive-block project)) err-too-early)
        
        (map-set projects
            { project-id: project-id }
            (merge project { is-archived: true })
        )
        
        (var-set total-archived (+ (var-get total-archived) u1))
        (ok true)
    )
)

;; Verify a project (can be called by owner)
(define-public (verify-project (project-id uint))
    (let (
        (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
        (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
        
        (map-set projects
            { project-id: project-id }
            (merge project { is-verified: true })
        )
        
        (ok true)
    )
)

;; Update project repository URL
(define-public (update-repository-url (project-id uint) (new-url (string-ascii 200)))
    (let (
        (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
        (asserts! (is-project-owner project-id tx-sender) err-unauthorized)
        (asserts! (not (get is-archived project)) err-already-archived)
        (asserts! (> (len new-url) u0) err-invalid-input)
        
        (map-set projects
            { project-id: project-id }
            (merge project { repository-url: new-url })
        )
        
        (ok true)
    )
)

;; Read-only Functions

;; Check if project should be archived
(define-read-only (check-archive-status (project-id uint))
    (match (map-get? projects { project-id: project-id })
        project (
            ok {
                should-archive: (>= stacks-block-height (get archive-block project)),
                is-archived: (get is-archived project),
                blocks-remaining: (if (>= stacks-block-height (get archive-block project))
                    u0
                    (- (get archive-block project) stacks-block-height)
                )
            }
        )
        err-not-found
    )
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (ok (map-get? projects { project-id: project-id }))
)

;; Get project by owner and index
(define-read-only (get-project-by-owner (owner principal) (index uint))
    (match (map-get? project-owner-index { owner: owner, index: index })
        entry (get-project (get project-id entry))
        (ok none)
    )
)

;; Get total projects count
(define-read-only (get-total-projects)
    (ok (var-get project-counter))
)

;; Get total archived count
(define-read-only (get-total-archived)
    (ok (var-get total-archived))
)

;; Get owner's project count
(define-read-only (get-owner-project-count (owner principal))
    (ok (default-to u0 (get count (map-get? owner-project-count { owner: owner }))))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    (ok {
        total-projects: (var-get project-counter),
        total-archived: (var-get total-archived),
        archive-delay-blocks: archive-delay
    })
)

;; title: monday-morning-repo-archive-automation
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

