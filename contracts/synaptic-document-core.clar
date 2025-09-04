;; synaptic-document-core
;; Enables secure cataloging and controlled access for academic publications in decentralized networks

;; Administrative and Error Management Constants
(define-constant VAULT_OWNER tx-sender)
(define-constant ERR_PERMISSION_DENIED (err u305))
(define-constant ERR_DOCUMENT_TITLE_INVALID (err u303))
(define-constant ERR_DOCUMENT_SIZE_INVALID (err u304))  
(define-constant ERR_USER_NOT_AUTHORIZED (err u300))
(define-constant ERR_MANUSCRIPT_NOT_FOUND (err u301))
(define-constant ERR_MANUSCRIPT_ALREADY_EXISTS (err u302))

;; Global Document Sequence Controller
(define-data-var manuscript-counter uint u0)

;; Core Data Architecture for Research Documents
(define-map research-manuscripts
  { manuscript-uid: uint }
  {
    document-title: (string-ascii 80),
    document-creator: principal,
    document-byte-size: uint,
    registration-height: uint,
    document-summary: (string-ascii 256),
    research-tags: (list 8 (string-ascii 40))
  }
)

;; Access Control Management System
(define-map permission-matrix
  { manuscript-uid: uint, user-principal: principal }
  { read-authorized: bool }
)

;; Document Validation and Existence Verification Functions

(define-private (manuscript-registered-check (manuscript-uid uint))
  (is-some (map-get? research-manuscripts { manuscript-uid: manuscript-uid }))
)

(define-private (validate-research-tag (tag-entry (string-ascii 40)))
  (and 
    (> (len tag-entry) u0)
    (< (len tag-entry) u41)
  )
)

(define-private (validate-tag-collection (tag-list (list 8 (string-ascii 40))))
  (and
    (> (len tag-list) u0)
    (<= (len tag-list) u8)
    (is-eq (len (filter validate-research-tag tag-list)) (len tag-list))
  )
)

(define-private (verify-manuscript-ownership (manuscript-uid uint) (creator-principal principal))
  (match (map-get? research-manuscripts { manuscript-uid: manuscript-uid })
    manuscript-info (is-eq (get document-creator manuscript-info) creator-principal)
    false
  )
)

(define-private (extract-document-size (manuscript-uid uint))
  (default-to u0 
    (get document-byte-size 
      (map-get? research-manuscripts { manuscript-uid: manuscript-uid })
    )
  )
)

;; Primary Research Document Registration Protocol
(define-public (submit-research-document (doc-title (string-ascii 80)) (byte-size uint) (summary-text (string-ascii 256)) (tag-collection (list 8 (string-ascii 40))))
  (let
    (
      (new-manuscript-id (+ (var-get manuscript-counter) u1))
    )
    ;; Comprehensive input validation framework
    (asserts! (> (len doc-title) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len doc-title) u81) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len summary-text) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len summary-text) u257) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (validate-tag-collection tag-collection) ERR_DOCUMENT_TITLE_INVALID)

    ;; Document metadata storage in quantum vault
    (map-insert research-manuscripts
      { manuscript-uid: new-manuscript-id }
      {
        document-title: doc-title,
        document-creator: tx-sender,
        document-byte-size: byte-size,
        registration-height: block-height,
        document-summary: summary-text,
        research-tags: tag-collection
      }
    )

    ;; Author access permission initialization
    (map-insert permission-matrix
      { manuscript-uid: new-manuscript-id, user-principal: tx-sender }
      { read-authorized: true }
    )

    ;; Global counter advancement
    (var-set manuscript-counter new-manuscript-id)
    (ok new-manuscript-id)
  )
)

;; Alternative Document Submission Implementation
(define-public (register-knowledge-artifact (doc-title (string-ascii 80)) (byte-size uint) (summary-text (string-ascii 256)) (tag-collection (list 8 (string-ascii 40))))
  (let
    (
      (artifact-identifier (+ (var-get manuscript-counter) u1))
    )
    ;; Rigorous data validation protocols
    (asserts! (> (len doc-title) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len doc-title) u81) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len summary-text) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len summary-text) u257) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (validate-tag-collection tag-collection) ERR_DOCUMENT_TITLE_INVALID)

    ;; Knowledge artifact storage in distributed ledger
    (map-insert research-manuscripts
      { manuscript-uid: artifact-identifier }
      {
        document-title: doc-title,
        document-creator: tx-sender,
        document-byte-size: byte-size,
        registration-height: block-height,
        document-summary: summary-text,
        research-tags: tag-collection
      }
    )

    ;; Creator access privileges establishment
    (map-insert permission-matrix
      { manuscript-uid: artifact-identifier, user-principal: tx-sender }
      { read-authorized: true }
    )

    ;; Sequential identifier update mechanism
    (var-set manuscript-counter artifact-identifier)
    (ok artifact-identifier)
  )
)

;; Document Metadata Modification System
(define-public (modify-manuscript-properties (manuscript-uid uint) (updated-title (string-ascii 80)) (updated-size uint) (updated-summary (string-ascii 256)) (updated-tags (list 8 (string-ascii 40))))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Manuscript existence verification
    (asserts! (manuscript-registered-check manuscript-uid) ERR_MANUSCRIPT_NOT_FOUND)
    ;; Creator authorization validation
    (asserts! (is-eq (get document-creator manuscript-info) tx-sender) ERR_PERMISSION_DENIED)

    ;; Updated metadata validation suite
    (asserts! (> (len updated-title) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len updated-title) u81) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (> updated-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< updated-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len updated-summary) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len updated-summary) u257) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (validate-tag-collection updated-tags) ERR_DOCUMENT_TITLE_INVALID)

    ;; Metadata update execution with immutable field preservation
    (map-set research-manuscripts
      { manuscript-uid: manuscript-uid }
      (merge manuscript-info { 
        document-title: updated-title, 
        document-byte-size: updated-size, 
        document-summary: updated-summary, 
        research-tags: updated-tags 
      })
    )
    (ok true)
  )
)

;; Manuscript Removal Protocol
(define-public (remove-research-manuscript (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Manuscript existence confirmation
    (asserts! (manuscript-registered-check manuscript-uid) ERR_MANUSCRIPT_NOT_FOUND)
    ;; Creator authorization enforcement
    (asserts! (is-eq (get document-creator manuscript-info) tx-sender) ERR_PERMISSION_DENIED)

    ;; Manuscript deletion from knowledge vault
    (map-delete research-manuscripts { manuscript-uid: manuscript-uid })
    (ok true)
  )
)

;; User Interface Data Generation Functions

;; Comprehensive manuscript display creation
(define-public (build-manuscript-interface (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Interface data structure construction
    (ok {
      interface-header: "Research Manuscript Portal",
      document-title: (get document-title manuscript-info),
      document-creator: (get document-creator manuscript-info),
      document-summary: (get document-summary manuscript-info),
      research-tags: (get research-tags manuscript-info)
    })
  )
)

;; Manuscript visualization data assembly
(define-public (construct-manuscript-display (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Display data compilation
    (ok {
      title: (get document-title manuscript-info),
      creator: (get document-creator manuscript-info),
      size: (get document-byte-size manuscript-info),
      summary: (get document-summary manuscript-info),
      tags: (get research-tags manuscript-info)
    })
  )
)

;; Optimized Data Retrieval Functions

;; Essential manuscript data extraction
(define-public (fetch-manuscript-essentials (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Core information extraction for performance optimization
    (ok {
      document-title: (get document-title manuscript-info),
      document-creator: (get document-creator manuscript-info),
      document-byte-size: (get document-byte-size manuscript-info)
    })
  )
)

;; Minimal manuscript identification retrieval
(define-public (fetch-manuscript-identity (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    ;; Streamlined identification data for maximum computational efficiency
    (ok {
      document-title: (get document-title manuscript-info),
      document-creator: (get document-creator manuscript-info)
    })
  )
)

;; Summary-specific retrieval function
(define-public (extract-manuscript-summary (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    (ok (get document-summary manuscript-info))
  )
)

;; Submission Data Validation Framework
(define-public (verify-submission-parameters (doc-title (string-ascii 80)) (byte-size uint) (summary-text (string-ascii 256)) (tag-collection (list 8 (string-ascii 40))))
  (begin
    ;; Document title validation checks
    (asserts! (> (len doc-title) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len doc-title) u81) ERR_DOCUMENT_TITLE_INVALID)

    ;; Document size constraint validation
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)

    ;; Summary text length validation
    (asserts! (> (len summary-text) u0) ERR_DOCUMENT_TITLE_INVALID)
    (asserts! (< (len summary-text) u257) ERR_DOCUMENT_TITLE_INVALID)

    ;; Research tag collection validation
    (asserts! (validate-tag-collection tag-collection) ERR_DOCUMENT_TITLE_INVALID)

    ;; Validation suite completion confirmation
    (ok true)
  )
)

;; Additional utility functions for enhanced functionality

;; Document creator verification utility
(define-public (verify-document-creator (manuscript-uid uint) (potential-creator principal))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    (ok (is-eq (get document-creator manuscript-info) potential-creator))
  )
)

;; Manuscript registration block height retrieval
(define-public (get-registration-block (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    (ok (get registration-height manuscript-info))
  )
)

;; Research tag extraction for analysis
(define-public (extract-research-tags (manuscript-uid uint))
  (let
    (
      (manuscript-info (unwrap! (map-get? research-manuscripts { manuscript-uid: manuscript-uid }) ERR_MANUSCRIPT_NOT_FOUND))
    )
    (ok (get research-tags manuscript-info))
  )
)

