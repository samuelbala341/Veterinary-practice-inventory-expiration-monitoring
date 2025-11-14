;; Veterinary Practice Inventory Expiration Monitoring System
;; Track medication expiration dates, alert to outdated stock, and reduce waste

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-quantity (err u103))
(define-constant err-insufficient-quantity (err u104))
(define-constant err-invalid-date (err u105))
(define-constant err-already-expired (err u106))
(define-constant err-already-disposed (err u107))
(define-constant err-unauthorized (err u108))

;; Data Variables
(define-data-var item-counter uint u0)
(define-data-var alert-threshold-critical uint u7)   ;; 7 days
(define-data-var alert-threshold-warning uint u14)   ;; 14 days
(define-data-var alert-threshold-info uint u30)      ;; 30 days

;; Data Maps
(define-map inventory-items
  { item-id: uint }
  {
    medication-name: (string-ascii 100),
    batch-number: (string-ascii 50),
    quantity: uint,
    original-quantity: uint,
    expiration-date: uint,
    registration-date: uint,
    status: (string-ascii 20),
    location: (string-ascii 100),
    category: (string-ascii 50),
    registered-by: principal
  }
)

(define-map batch-lookup
  { batch-number: (string-ascii 50) }
  { item-id: uint }
)

(define-map usage-history
  { item-id: uint, usage-index: uint }
  {
    quantity-used: uint,
    usage-date: uint,
    used-by: principal,
    patient-id: (string-ascii 50),
    notes: (string-ascii 200)
  }
)

(define-map usage-counter
  { item-id: uint }
  { count: uint }
)

(define-map disposal-records
  { item-id: uint }
  {
    disposal-date: uint,
    disposal-method: (string-ascii 100),
    disposed-by: principal,
    quantity-disposed: uint,
    witness: (optional principal),
    reason: (string-ascii 200)
  }
)

(define-map authorized-users
  { user: principal }
  { role: (string-ascii 20), active: bool }
)

;; Authorization Check
(define-private (is-authorized (user principal))
  (or
    (is-eq user contract-owner)
    (default-to false (get active (map-get? authorized-users { user: user })))
  )
)

;; Public Functions

;; Register new inventory item
(define-public (register-inventory-item
  (medication-name (string-ascii 100))
  (batch-number (string-ascii 50))
  (quantity uint)
  (expiration-date uint)
  (location (string-ascii 100))
  (category (string-ascii 50)))
  (let
    (
      (new-item-id (+ (var-get item-counter) u1))
      (current-time (unwrap! (get-block-info? time (- block-height u1)) err-invalid-date))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (> expiration-date current-time) err-invalid-date)
    (asserts! (is-none (map-get? batch-lookup { batch-number: batch-number })) err-already-exists)
    
    (map-set inventory-items
      { item-id: new-item-id }
      {
        medication-name: medication-name,
        batch-number: batch-number,
        quantity: quantity,
        original-quantity: quantity,
        expiration-date: expiration-date,
        registration-date: current-time,
        status: "active",
        location: location,
        category: category,
        registered-by: tx-sender
      }
    )
    
    (map-set batch-lookup { batch-number: batch-number } { item-id: new-item-id })
    (map-set usage-counter { item-id: new-item-id } { count: u0 })
    (var-set item-counter new-item-id)
    (ok new-item-id)
  )
)

;; Record medication usage
(define-public (record-usage
  (item-id uint)
  (quantity-used uint)
  (patient-id (string-ascii 50))
  (notes (string-ascii 200)))
  (let
    (
      (item (unwrap! (map-get? inventory-items { item-id: item-id }) err-not-found))
      (current-time (unwrap! (get-block-info? time (- block-height u1)) err-invalid-date))
      (usage-count (default-to u0 (get count (map-get? usage-counter { item-id: item-id }))))
      (new-usage-index (+ usage-count u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (> quantity-used u0) err-invalid-quantity)
    (asserts! (>= (get quantity item) quantity-used) err-insufficient-quantity)
    (asserts! (is-eq (get status item) "active") err-already-expired)
    
    (map-set inventory-items
      { item-id: item-id }
      (merge item { quantity: (- (get quantity item) quantity-used) })
    )
    
    (map-set usage-history
      { item-id: item-id, usage-index: new-usage-index }
      {
        quantity-used: quantity-used,
        usage-date: current-time,
        used-by: tx-sender,
        patient-id: patient-id,
        notes: notes
      }
    )
    
    (map-set usage-counter { item-id: item-id } { count: new-usage-index })
    (ok true)
  )
)

;; Mark item as expired
(define-public (mark-expired (item-id uint))
  (let
    (
      (item (unwrap! (map-get? inventory-items { item-id: item-id }) err-not-found))
      (current-time (unwrap! (get-block-info? time (- block-height u1)) err-invalid-date))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (<= (get expiration-date item) current-time) err-invalid-date)
    (asserts! (is-eq (get status item) "active") err-already-expired)
    
    (map-set inventory-items
      { item-id: item-id }
      (merge item { status: "expired" })
    )
    (ok true)
  )
)

;; Document disposal of expired medication
(define-public (document-disposal
  (item-id uint)
  (disposal-method (string-ascii 100))
  (witness (optional principal))
  (reason (string-ascii 200)))
  (let
    (
      (item (unwrap! (map-get? inventory-items { item-id: item-id }) err-not-found))
      (current-time (unwrap! (get-block-info? time (- block-height u1)) err-invalid-date))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status item) "expired") err-invalid-date)
    (asserts! (is-none (map-get? disposal-records { item-id: item-id })) err-already-disposed)
    
    (map-set disposal-records
      { item-id: item-id }
      {
        disposal-date: current-time,
        disposal-method: disposal-method,
        disposed-by: tx-sender,
        quantity-disposed: (get quantity item),
        witness: witness,
        reason: reason
      }
    )
    
    (map-set inventory-items
      { item-id: item-id }
      (merge item { status: "disposed" })
    )
    (ok true)
  )
)

;; Add authorized user
(define-public (add-authorized-user (user principal) (role (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-users { user: user } { role: role, active: true }))
  )
)

;; Remove authorized user
(define-public (remove-authorized-user (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-users { user: user } { role: "", active: false }))
  )
)

;; Update alert thresholds
(define-public (update-alert-thresholds (critical uint) (warning uint) (info uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set alert-threshold-critical critical)
    (var-set alert-threshold-warning warning)
    (var-set alert-threshold-info info)
    (ok true)
  )
)

;; Read-only Functions

;; Get inventory item details
(define-read-only (get-inventory-item (item-id uint))
  (map-get? inventory-items { item-id: item-id })
)

;; Get item by batch number
(define-read-only (get-item-by-batch (batch-number (string-ascii 50)))
  (match (map-get? batch-lookup { batch-number: batch-number })
    lookup (map-get? inventory-items { item-id: (get item-id lookup) })
    none
  )
)

;; Get usage history
(define-read-only (get-usage-record (item-id uint) (usage-index uint))
  (map-get? usage-history { item-id: item-id, usage-index: usage-index })
)

;; Get disposal record
(define-read-only (get-disposal-record (item-id uint))
  (map-get? disposal-records { item-id: item-id })
)

;; Get total item count
(define-read-only (get-total-items)
  (ok (var-get item-counter))
)

;; Get alert thresholds
(define-read-only (get-alert-thresholds)
  (ok {
    critical: (var-get alert-threshold-critical),
    warning: (var-get alert-threshold-warning),
    info: (var-get alert-threshold-info)
  })
)

;; Check if user is authorized
(define-read-only (check-authorization (user principal))
  (ok (is-authorized user))
)

;; Get user role
(define-read-only (get-user-role (user principal))
  (map-get? authorized-users { user: user })
)


;; title: inventory-expiration-monitor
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

