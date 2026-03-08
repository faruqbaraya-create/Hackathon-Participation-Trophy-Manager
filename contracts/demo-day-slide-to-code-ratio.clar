;; Demo Day Slide to Code Ratio
;; Measures how much of your presentation was vaporware vs. actual functionality

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-submitted (err u204))
(define-constant err-divide-by-zero (err u205))

;; Scaling factor for percentage calculations (100 = 1%)
(define-constant scaling-factor u10000)

;; Data Variables
(define-data-var analysis-counter uint u0)
(define-data-var total-lines-of-code uint u0)
(define-data-var total-slides uint u0)
(define-data-var total-working-features uint u0)
(define-data-var total-promised-features uint u0)

;; Data Maps
(define-map project-analyses
    { analysis-id: uint }
    {
        project-name: (string-ascii 100),
        submitter: principal,
        lines-of-code: uint,
        number-of-slides: uint,
        working-features: uint,
        promised-features: uint,
        code-to-slide-ratio: uint,
        vaporware-score: uint,
        submitted-at: uint,
        is-verified: bool
    }
)

(define-map project-name-to-id
    { project-name: (string-ascii 100) }
    { analysis-id: uint }
)

(define-map submitter-analyses
    { submitter: principal, index: uint }
    { analysis-id: uint }
)

(define-map submitter-count
    { submitter: principal }
    { count: uint }
)

;; Private Functions

(define-private (calculate-code-to-slide-ratio (lines-of-code uint) (number-of-slides uint))
    (if (is-eq number-of-slides u0)
        u0
        (/ (* lines-of-code scaling-factor) number-of-slides)
    )
)

(define-private (calculate-vaporware-score (working-features uint) (promised-features uint))
    (if (is-eq promised-features u0)
        u0
        (let (
            (delivered-percentage (/ (* working-features scaling-factor) promised-features))
        )
            ;; Vaporware score is inverse of delivery (higher = more vaporware)
            (- scaling-factor delivered-percentage)
        )
    )
)

(define-private (increment-submitter-count (submitter principal))
    (let (
        (current-count (default-to u0 (get count (map-get? submitter-count { submitter: submitter }))))
    )
        (map-set submitter-count
            { submitter: submitter }
            { count: (+ current-count u1) }
        )
        current-count
    )
)

(define-private (is-analysis-submitter (analysis-id uint) (caller principal))
    (match (map-get? project-analyses { analysis-id: analysis-id })
        analysis (is-eq (get submitter analysis) caller)
        false
    )
)

;; Public Functions

;; Submit a new project analysis
(define-public (submit-project-analysis 
    (project-name (string-ascii 100)) 
    (lines-of-code uint) 
    (number-of-slides uint) 
    (working-features uint) 
    (promised-features uint)
)
    (let (
        (new-analysis-id (+ (var-get analysis-counter) u1))
        (code-to-slide (calculate-code-to-slide-ratio lines-of-code number-of-slides))
        (vaporware (calculate-vaporware-score working-features promised-features))
        (submitter-index (increment-submitter-count tx-sender))
    )
        ;; Validation
        (asserts! (> (len project-name) u0) err-invalid-input)
        (asserts! (> lines-of-code u0) err-invalid-input)
        (asserts! (> promised-features u0) err-invalid-input)
        (asserts! (<= working-features promised-features) err-invalid-input)
        
        ;; Check if project name already exists
        (asserts! (is-none (map-get? project-name-to-id { project-name: project-name })) err-already-submitted)
        
        ;; Store analysis
        (map-set project-analyses
            { analysis-id: new-analysis-id }
            {
                project-name: project-name,
                submitter: tx-sender,
                lines-of-code: lines-of-code,
                number-of-slides: number-of-slides,
                working-features: working-features,
                promised-features: promised-features,
                code-to-slide-ratio: code-to-slide,
                vaporware-score: vaporware,
                submitted-at: stacks-block-height,
                is-verified: false
            }
        )
        
        ;; Store project name mapping
        (map-set project-name-to-id
            { project-name: project-name }
            { analysis-id: new-analysis-id }
        )
        
        ;; Store submitter mapping
        (map-set submitter-analyses
            { submitter: tx-sender, index: submitter-index }
            { analysis-id: new-analysis-id }
        )
        
        ;; Update global statistics
        (var-set analysis-counter new-analysis-id)
        (var-set total-lines-of-code (+ (var-get total-lines-of-code) lines-of-code))
        (var-set total-slides (+ (var-get total-slides) number-of-slides))
        (var-set total-working-features (+ (var-get total-working-features) working-features))
        (var-set total-promised-features (+ (var-get total-promised-features) promised-features))
        
        (ok new-analysis-id)
    )
)

;; Verify an analysis (by submitter)
(define-public (verify-analysis (analysis-id uint))
    (let (
        (analysis (unwrap! (map-get? project-analyses { analysis-id: analysis-id }) err-not-found))
    )
        (asserts! (is-analysis-submitter analysis-id tx-sender) err-unauthorized)
        
        (map-set project-analyses
            { analysis-id: analysis-id }
            (merge analysis { is-verified: true })
        )
        
        (ok true)
    )
)

;; Update working features count (can increase as you fix bugs post-demo)
(define-public (update-working-features (analysis-id uint) (new-working-features uint))
    (let (
        (analysis (unwrap! (map-get? project-analyses { analysis-id: analysis-id }) err-not-found))
        (promised (get promised-features analysis))
        (old-working (get working-features analysis))
    )
        (asserts! (is-analysis-submitter analysis-id tx-sender) err-unauthorized)
        (asserts! (<= new-working-features promised) err-invalid-input)
        
        ;; Recalculate vaporware score
        (let (
            (new-vaporware (calculate-vaporware-score new-working-features promised))
        )
            (map-set project-analyses
                { analysis-id: analysis-id }
                (merge analysis 
                    { 
                        working-features: new-working-features,
                        vaporware-score: new-vaporware
                    }
                )
            )
            
            ;; Update global statistics
            (var-set total-working-features 
                (+ (- (var-get total-working-features) old-working) new-working-features)
            )
            
            (ok true)
        )
    )
)

;; Read-only Functions

;; Get project statistics
(define-read-only (get-project-stats (analysis-id uint))
    (ok (map-get? project-analyses { analysis-id: analysis-id }))
)

;; Get project by name
(define-read-only (get-project-by-name (project-name (string-ascii 100)))
    (match (map-get? project-name-to-id { project-name: project-name })
        entry (get-project-stats (get analysis-id entry))
        (ok none)
    )
)

;; Get analysis by submitter and index
(define-read-only (get-submitter-analysis (submitter principal) (index uint))
    (match (map-get? submitter-analyses { submitter: submitter, index: index })
        entry (get-project-stats (get analysis-id entry))
        (ok none)
    )
)

;; Calculate vaporware score for a project
(define-read-only (calculate-vaporware-score-public (analysis-id uint))
    (match (map-get? project-analyses { analysis-id: analysis-id })
        analysis (ok (get vaporware-score analysis))
        err-not-found
    )
)

;; Get global statistics
(define-read-only (get-global-stats)
    (let (
        (total-analyses (var-get analysis-counter))
        (total-code (var-get total-lines-of-code))
        (total-slide-count (var-get total-slides))
        (avg-code-per-slide (if (is-eq total-slide-count u0)
            u0
            (/ total-code total-slide-count)
        ))
        (global-delivery-rate (if (is-eq (var-get total-promised-features) u0)
            u0
            (/ (* (var-get total-working-features) scaling-factor) (var-get total-promised-features))
        ))
    )
        (ok {
            total-analyses: total-analyses,
            total-lines-of-code: total-code,
            total-slides: total-slide-count,
            total-working-features: (var-get total-working-features),
            total-promised-features: (var-get total-promised-features),
            average-code-per-slide: avg-code-per-slide,
            global-delivery-rate: global-delivery-rate
        })
    )
)

;; Get submitter's analysis count
(define-read-only (get-submitter-count-public (submitter principal))
    (ok (default-to u0 (get count (map-get? submitter-count { submitter: submitter }))))
)

;; Get total analyses count
(define-read-only (get-total-analyses)
    (ok (var-get analysis-counter))
)

;; Calculate effectiveness rating (0-100)
(define-read-only (get-effectiveness-rating (analysis-id uint))
    (match (map-get? project-analyses { analysis-id: analysis-id })
        analysis (
            let (
                (delivery-percentage (if (is-eq (get promised-features analysis) u0)
                    u0
                    (/ (* (get working-features analysis) u100) (get promised-features analysis))
                ))
            )
                (ok delivery-percentage)
        )
        err-not-found
    )
)

;; title: demo-day-slide-to-code-ratio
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

