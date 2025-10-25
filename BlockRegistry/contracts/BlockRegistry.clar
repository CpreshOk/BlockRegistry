;; BlockRegistry - Record Management and Verification Smart Contract
;; A decentralized record tracking system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-administrator tx-sender)
(define-constant err-administrator-only (err u100))
(define-constant err-record-not-found (err u101))
(define-constant err-access-forbidden (err u102))
(define-constant err-record-exists (err u103))
(define-constant err-invalid-stage (err u104))

;; Data Variables
(define-data-var record-sequence uint u0)

;; Record Stage Options
(define-constant STAGE-SUBMITTED u0)
(define-constant STAGE-APPROVED u1)
(define-constant STAGE-DELEGATED u2)
(define-constant STAGE-COMPLETED u3)

;; Data Maps
(define-map record-store
    { record-id: uint }
    {
        record-content: (string-ascii 100),
        submitter: principal,
        active-manager: principal,
        stage: uint,
        submitted-at: uint,
        updated-at: uint,
        source-node: (string-ascii 100),
        destination-node: (string-ascii 100)
    }
)

(define-map action-log
    { record-id: uint, action-id: uint }
    {
        performer: principal,
        stage: uint,
        node: (string-ascii 100),
        timestamp: uint,
        note: (string-ascii 256)
    }
)

(define-map action-tracker
    { record-id: uint }
    { action-count: uint }
)

(define-map certified-collaborators
    { collaborator: principal, submitter: principal }
    { certified: bool }
)

;; Read-only functions
(define-read-only (retrieve-record (record-id uint))
    (map-get? record-store { record-id: record-id })
)

(define-read-only (retrieve-action (record-id uint) (action-id uint))
    (map-get? action-log { record-id: record-id, action-id: action-id })
)

(define-read-only (retrieve-action-count (record-id uint))
    (default-to { action-count: u0 } (map-get? action-tracker { record-id: record-id }))
)

(define-read-only (verify-collaborator-certification (collaborator principal) (submitter principal))
    (default-to false (get certified (map-get? certified-collaborators { collaborator: collaborator, submitter: submitter })))
)

;; Private functions
(define-private (record-action (record-id uint))
    (let
        (
            (current-actions (get action-count (retrieve-action-count record-id)))
            (new-action-count (+ current-actions u1))
        )
        (map-set action-tracker
            { record-id: record-id }
            { action-count: new-action-count }
        )
        new-action-count
    )
)

;; Public functions
(define-public (submit-record (record-content (string-ascii 100)) (source-node (string-ascii 100)) (destination-node (string-ascii 100)))
    (let
        (
            (record-id (var-get record-sequence))
            (block-time stacks-block-height)
        )
        ;; Create record entry
        (map-set record-store
            { record-id: record-id }
            {
                record-content: record-content,
                submitter: tx-sender,
                active-manager: tx-sender,
                stage: STAGE-SUBMITTED,
                submitted-at: block-time,
                updated-at: block-time,
                source-node: source-node,
                destination-node: destination-node
            }
        )
        ;; Initialize action tracker
        (map-set action-tracker
            { record-id: record-id }
            { action-count: u0 }
        )
        ;; Record initial action
        (map-set action-log
            { record-id: record-id, action-id: u0 }
            {
                performer: tx-sender,
                stage: STAGE-SUBMITTED,
                node: source-node,
                timestamp: block-time,
                note: "Record submitted and logged"
            }
        )
        ;; Record action
        (record-action record-id)
        ;; Increment record sequence
        (var-set record-sequence (+ record-id u1))
        (ok record-id)
    )
)

(define-public (advance-record-stage (record-id uint) (next-stage uint) (node (string-ascii 100)) (note (string-ascii 256)))
    (let
        (
            (record-data (unwrap! (retrieve-record record-id) err-record-not-found))
            (following-action (get action-count (retrieve-action-count record-id)))
            (block-time stacks-block-height)
        )
        ;; Check if caller is active manager or certified collaborator
        (asserts! (or 
            (is-eq tx-sender (get active-manager record-data))
            (verify-collaborator-certification tx-sender (get submitter record-data))
        ) err-access-forbidden)
        
        ;; Validate stage
        (asserts! (<= next-stage STAGE-COMPLETED) err-invalid-stage)
        
        ;; Update record
        (map-set record-store
            { record-id: record-id }
            (merge record-data {
                stage: next-stage,
                updated-at: block-time
            })
        )
        
        ;; Add action log entry
        (map-set action-log
            { record-id: record-id, action-id: following-action }
            {
                performer: tx-sender,
                stage: next-stage,
                node: node,
                timestamp: block-time,
                note: note
            }
        )
        
        ;; Record action
        (record-action record-id)
        (ok true)
    )
)

(define-public (delegate-record (record-id uint) (new-manager principal) (node (string-ascii 100)) (note (string-ascii 256)))
    (let
        (
            (record-data (unwrap! (retrieve-record record-id) err-record-not-found))
            (following-action (get action-count (retrieve-action-count record-id)))
            (block-time stacks-block-height)
        )
        ;; Check if caller is active manager or certified collaborator
        (asserts! (or 
            (is-eq tx-sender (get active-manager record-data))
            (verify-collaborator-certification tx-sender (get submitter record-data))
        ) err-access-forbidden)
        
        ;; Update record manager
        (map-set record-store
            { record-id: record-id }
            (merge record-data {
                active-manager: new-manager,
                updated-at: block-time,
                stage: STAGE-DELEGATED
            })
        )
        
        ;; Add action log entry
        (map-set action-log
            { record-id: record-id, action-id: following-action }
            {
                performer: new-manager,
                stage: STAGE-DELEGATED,
                node: node,
                timestamp: block-time,
                note: note
            }
        )
        
        ;; Record action
        (record-action record-id)
        (ok true)
    )
)

(define-public (certify-collaborator (collaborator principal))
    (begin
        (map-set certified-collaborators
            { collaborator: collaborator, submitter: tx-sender }
            { certified: true }
        )
        (ok true)
    )
)

(define-public (decertify-collaborator (collaborator principal))
    (begin
        (map-set certified-collaborators
            { collaborator: collaborator, submitter: tx-sender }
            { certified: false }
        )
        (ok true)
    )
)