;; title: literary-works
;; version: 1.0.0
;; summary: IP registry smart contract for book and literary work copyright registration and protection
;; description: This contract allows authors to register their literary works, establish copyright ownership,
;;              transfer rights, and prove authenticity of their intellectual property on the Stacks blockchain.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-registered (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
(define-data-var work-id-nonce uint u0)

;; data maps
;; Main registry for literary works
(define-map literary-works
    { work-id: uint }
    {
        title: (string-ascii 256),
        author: principal,
        description: (string-utf8 1024),
        content-hash: (buff 32),  ;; SHA256 hash of the work
        isbn: (optional (string-ascii 17)),  ;; ISBN for published books
        publication-date: (optional uint),
        registration-date: uint,
        work-type: (string-ascii 50),  ;; e.g., "novel", "poem", "article", "screenplay"
        is-active: bool
    }
)

;; Map to track works by author
(define-map author-works
    { author: principal, index: uint }
    { work-id: uint }
)

;; Counter for works per author
(define-map author-work-count
    { author: principal }
    { count: uint }
)

;; Map for content hash to prevent duplicate registrations
(define-map content-hash-registry
    { content-hash: (buff 32) }
    { work-id: uint, registered: bool }
)

;; Co-authors/collaborators
(define-map work-collaborators
    { work-id: uint, collaborator: principal }
    { percentage: uint, approved: bool }  ;; ownership percentage
)

;; Transfer history for provenance tracking
(define-map transfer-history
    { work-id: uint, transfer-id: uint }
    {
        from: principal,
        to: principal,
        transfer-date: uint,
        transfer-type: (string-ascii 50)  ;; e.g., "full-rights", "license", "partial"
    }
)

(define-map work-transfer-count
    { work-id: uint }
    { count: uint }
)

;; public functions

;; Register a new literary work
(define-public (register-work
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (content-hash (buff 32))
    (isbn (optional (string-ascii 17)))
    (publication-date (optional uint))
    (work-type (string-ascii 50)))
    (let
        (
            (new-work-id (+ (var-get work-id-nonce) u1))
            (author tx-sender)
            (current-count (default-to u0 (get count (map-get? author-work-count { author: author }))))
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len work-type) u0) err-invalid-input)

        ;; Check if content hash already exists
        (asserts! (is-none (map-get? content-hash-registry { content-hash: content-hash })) err-already-registered)

        ;; Register the work
        (map-set literary-works
            { work-id: new-work-id }
            {
                title: title,
                author: author,
                description: description,
                content-hash: content-hash,
                isbn: isbn,
                publication-date: publication-date,
                registration-date: block-height,
                work-type: work-type,
                is-active: true
            }
        )

        ;; Register content hash
        (map-set content-hash-registry
            { content-hash: content-hash }
            { work-id: new-work-id, registered: true }
        )

        ;; Add to author's works
        (map-set author-works
            { author: author, index: current-count }
            { work-id: new-work-id }
        )

        ;; Update author work count
        (map-set author-work-count
            { author: author }
            { count: (+ current-count u1) }
        )

        ;; Increment global nonce
        (var-set work-id-nonce new-work-id)

        (ok new-work-id)
    )
)

;; Transfer ownership of a literary work
(define-public (transfer-work (work-id uint) (new-owner principal) (transfer-type (string-ascii 50)))
    (let
        (
            (work (unwrap! (map-get? literary-works { work-id: work-id }) err-not-found))
            (current-transfer-count (default-to u0 (get count (map-get? work-transfer-count { work-id: work-id }))))
        )
        ;; Only current author can transfer
        (asserts! (is-eq tx-sender (get author work)) err-unauthorized)
        (asserts! (get is-active work) err-transfer-failed)

        ;; Record transfer in history
        (map-set transfer-history
            { work-id: work-id, transfer-id: current-transfer-count }
            {
                from: tx-sender,
                to: new-owner,
                transfer-date: block-height,
                transfer-type: transfer-type
            }
        )

        ;; Update transfer count
        (map-set work-transfer-count
            { work-id: work-id }
            { count: (+ current-transfer-count u1) }
        )

        ;; Update work ownership
        (map-set literary-works
            { work-id: work-id }
            (merge work { author: new-owner })
        )

        (ok true)
    )
)

;; Add a collaborator to a work
(define-public (add-collaborator (work-id uint) (collaborator principal) (percentage uint))
    (let
        (
            (work (unwrap! (map-get? literary-works { work-id: work-id }) err-not-found))
        )
        ;; Only author can add collaborators
        (asserts! (is-eq tx-sender (get author work)) err-unauthorized)
        (asserts! (<= percentage u100) err-invalid-input)

        (map-set work-collaborators
            { work-id: work-id, collaborator: collaborator }
            { percentage: percentage, approved: false }
        )

        (ok true)
    )
)

;; Collaborator approves their participation
(define-public (approve-collaboration (work-id uint))
    (let
        (
            (collaboration (unwrap! (map-get? work-collaborators { work-id: work-id, collaborator: tx-sender }) err-not-found))
        )
        (map-set work-collaborators
            { work-id: work-id, collaborator: tx-sender }
            (merge collaboration { approved: true })
        )

        (ok true)
    )
)

;; Update work details (author only)
(define-public (update-work-description (work-id uint) (new-description (string-utf8 1024)))
    (let
        (
            (work (unwrap! (map-get? literary-works { work-id: work-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get author work)) err-unauthorized)

        (map-set literary-works
            { work-id: work-id }
            (merge work { description: new-description })
        )

        (ok true)
    )
)

;; Deactivate a work (soft delete)
(define-public (deactivate-work (work-id uint))
    (let
        (
            (work (unwrap! (map-get? literary-works { work-id: work-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get author work)) err-unauthorized)

        (map-set literary-works
            { work-id: work-id }
            (merge work { is-active: false })
        )

        (ok true)
    )
)

;; read only functions

;; Get work details by ID
(define-read-only (get-work (work-id uint))
    (ok (map-get? literary-works { work-id: work-id }))
)

;; Get work by content hash (for verification)
(define-read-only (get-work-by-hash (content-hash (buff 32)))
    (match (map-get? content-hash-registry { content-hash: content-hash })
        hash-entry (get-work (get work-id hash-entry))
        (ok none)
    )
)

;; Get author's work count
(define-read-only (get-author-work-count (author principal))
    (ok (default-to u0 (get count (map-get? author-work-count { author: author }))))
)

;; Get specific work ID for an author by index
(define-read-only (get-author-work-by-index (author principal) (index uint))
    (ok (map-get? author-works { author: author, index: index }))
)

;; Verify if content hash is already registered
(define-read-only (is-content-registered (content-hash (buff 32)))
    (ok (is-some (map-get? content-hash-registry { content-hash: content-hash })))
)

;; Get collaborator information
(define-read-only (get-collaborator (work-id uint) (collaborator principal))
    (ok (map-get? work-collaborators { work-id: work-id, collaborator: collaborator }))
)

;; Get transfer history
(define-read-only (get-transfer (work-id uint) (transfer-id uint))
    (ok (map-get? transfer-history { work-id: work-id, transfer-id: transfer-id }))
)

;; Get total number of transfers for a work
(define-read-only (get-transfer-count (work-id uint))
    (ok (default-to u0 (get count (map-get? work-transfer-count { work-id: work-id }))))
)

;; Get current work ID nonce
(define-read-only (get-current-work-id)
    (ok (var-get work-id-nonce))
)

;; Verify ownership
(define-read-only (verify-ownership (work-id uint) (claimed-owner principal))
    (match (map-get? literary-works { work-id: work-id })
        work (ok (is-eq (get author work) claimed-owner))
        (ok false)
    )
)
