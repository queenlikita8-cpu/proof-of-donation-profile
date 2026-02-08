;; Proof-of-Donation Social Profile Smart Contract
;; An immutable on-chain philanthropy reputation system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-profile-required (err u106))
(define-constant err-invalid-category (err u107))

;; Data Variables
(define-data-var donation-nonce uint u0)
(define-data-var total-donations-count uint u0)
(define-data-var total-platform-donated uint u0)

;; Data Maps

;; Profile storage mapping principal to profile data
(define-map profiles
  principal
  {
    display-name: (string-ascii 50),
    bio: (string-utf8 280),
    created-at: uint,
    total-donated: uint,
    donation-count: uint,
    reputation-score: uint
  }
)

;; Donation records with unique IDs
(define-map donations
  uint
  {
    donor: principal,
    recipient: principal,
    amount: uint,
    category: (string-ascii 30),
    description: (string-utf8 280),
    timestamp: uint,
    block-height: uint
  }
)

;; Track donations by donor
(define-map donor-donation-ids
  principal
  (list 200 uint)
)

;; Track donations by recipient
(define-map recipient-donation-ids
  principal
  (list 200 uint)
)

;; Category statistics
(define-map category-totals
  (string-ascii 30)
  uint
)

;; Verified charities list
(define-map verified-recipients
  principal
  bool
)

;; Private Functions

;; Calculate reputation score based on donation history
(define-private (calculate-reputation (total-donated uint) (donation-count uint))
  (let
    (
      (base-score (/ total-donated u1000000))
      (frequency-bonus (* donation-count u10))
    )
    (+ base-score frequency-bonus)
  )
)

;; Validate category string
(define-private (is-valid-category (category (string-ascii 30)))
  (or
    (is-eq category "education")
    (is-eq category "healthcare")
    (is-eq category "environment")
    (is-eq category "poverty")
    (is-eq category "disaster-relief")
    (is-eq category "animal-welfare")
    (is-eq category "arts-culture")
    (is-eq category "human-rights")
    (is-eq category "research")
    (is-eq category "community")
    (is-eq category "other")
  )
)

;; Append donation ID to donor list
(define-private (add-to-donor-list (donor principal) (donation-id uint))
  (let
    (
      (current-list (default-to (list) (map-get? donor-donation-ids donor)))
    )
    (map-set donor-donation-ids donor (unwrap-panic (as-max-len? (append current-list donation-id) u200)))
  )
)

;; Append donation ID to recipient list
(define-private (add-to-recipient-list (recipient principal) (donation-id uint))
  (let
    (
      (current-list (default-to (list) (map-get? recipient-donation-ids recipient)))
    )
    (map-set recipient-donation-ids recipient (unwrap-panic (as-max-len? (append current-list donation-id) u200)))
  )
)

;; Update category totals
(define-private (increment-category-total (category (string-ascii 30)) (amount uint))
  (let
    (
      (current-total (default-to u0 (map-get? category-totals category)))
    )
    (map-set category-totals category (+ current-total amount))
  )
)

;; Public Functions

;; Create a new donor profile
(define-public (create-profile (display-name (string-ascii 50)) (bio (string-utf8 280)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? profiles caller)) err-already-exists)
    (asserts! (> (len display-name) u0) err-invalid-input)
    (ok (map-set profiles caller {
      display-name: display-name,
      bio: bio,
      created-at: stacks-block-height,
      total-donated: u0,
      donation-count: u0,
      reputation-score: u0
    }))
  )
)

;; Update existing profile
(define-public (update-profile (display-name (string-ascii 50)) (bio (string-utf8 280)))
  (let
    (
      (caller tx-sender)
      (profile (unwrap! (map-get? profiles caller) err-not-found))
    )
    (asserts! (> (len display-name) u0) err-invalid-input)
    (ok (map-set profiles caller (merge profile {
      display-name: display-name,
      bio: bio
    })))
  )
)

;; Record a new donation
(define-public (record-donation 
  (recipient principal) 
  (amount uint) 
  (category (string-ascii 30)) 
  (description (string-utf8 280))
  )
  (let
    (
      (caller tx-sender)
      (donation-id (var-get donation-nonce))
      (profile (unwrap! (map-get? profiles caller) err-profile-required))
      (new-total (+ (get total-donated profile) amount))
      (new-count (+ (get donation-count profile) u1))
      (new-reputation (calculate-reputation new-total new-count))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-valid-category category) err-invalid-category)
    
    ;; Store donation record
    (map-set donations donation-id {
      donor: caller,
      recipient: recipient,
      amount: amount,
      category: category,
      description: description,
      timestamp: stacks-block-height,
      block-height: stacks-block-height
    })
    
    ;; Update profile statistics
    (map-set profiles caller (merge profile {
      total-donated: new-total,
      donation-count: new-count,
      reputation-score: new-reputation
    }))
    
    ;; Update tracking lists
    (add-to-donor-list caller donation-id)
    (add-to-recipient-list recipient donation-id)
    
    ;; Update category totals
    (increment-category-total category amount)
    
    ;; Update global statistics
    (var-set donation-nonce (+ donation-id u1))
    (var-set total-donations-count (+ (var-get total-donations-count) u1))
    (var-set total-platform-donated (+ (var-get total-platform-donated) amount))
    
    (ok donation-id)
  )
)

;; Verify a recipient as a legitimate charity (owner only)
(define-public (verify-recipient (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set verified-recipients recipient true))
  )
)

;; Remove verification from a recipient (owner only)
(define-public (unverify-recipient (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete verified-recipients recipient))
  )
)

;; Read-only Functions

;; Get profile by principal
(define-read-only (get-profile (user principal))
  (ok (map-get? profiles user))
)

;; Get donation by ID
(define-read-only (get-donation (donation-id uint))
  (ok (map-get? donations donation-id))
)

;; Get all donation IDs for a donor
(define-read-only (get-donor-donations (donor principal))
  (ok (default-to (list) (map-get? donor-donation-ids donor)))
)

;; Get all donation IDs for a recipient
(define-read-only (get-recipient-donations (recipient principal))
  (ok (default-to (list) (map-get? recipient-donation-ids recipient)))
)

;; Check if profile exists
(define-read-only (has-profile (user principal))
  (ok (is-some (map-get? profiles user)))
)

;; Check if recipient is verified
(define-read-only (is-verified-recipient (recipient principal))
  (ok (default-to false (map-get? verified-recipients recipient)))
)

;; Get total donations count
(define-read-only (get-total-donations-count)
  (ok (var-get total-donations-count))
)

;; Get total platform donated amount
(define-read-only (get-total-platform-donated)
  (ok (var-get total-platform-donated))
)

;; Get category total
(define-read-only (get-category-total (category (string-ascii 30)))
  (ok (default-to u0 (map-get? category-totals category)))
)

;; Get current donation nonce
(define-read-only (get-donation-nonce)
  (ok (var-get donation-nonce))
)

;; Get user reputation score
(define-read-only (get-reputation-score (user principal))
  (match (map-get? profiles user)
    profile (ok (get reputation-score profile))
    err-not-found
  )
)

;; Get user total donated
(define-read-only (get-user-total-donated (user principal))
  (match (map-get? profiles user)
    profile (ok (get total-donated profile))
    err-not-found
  )
)

;; Get user donation count
(define-read-only (get-user-donation-count (user principal))
  (match (map-get? profiles user)
    profile (ok (get donation-count profile))
    err-not-found
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: donation-profile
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

