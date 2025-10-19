;; title: carbon-index
;; version: 1.0.0
;; summary: A smart contract for tracking weighted indices of carbon credit types and market performance
;; description: This contract manages different carbon credit types, their weights in an index,
;;              and tracks market performance metrics over time.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-weight (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-invalid-carbon-type (err u105))

;; data vars
;;
(define-data-var total-index-weight uint u0)
(define-data-var last-update-block uint u0)
(define-data-var index-value uint u0)

;; data maps
;;

;; Map to store carbon credit types with their metadata
(define-map carbon-types
  { type-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    weight: uint,  ;; Weight in basis points (100 = 1%)
    current-price: uint,  ;; Price in micro-STX
    total-supply: uint,
    active: bool,
    created-at: uint
  }
)

;; Map to store historical price data
(define-map price-history
  { type-id: uint, block-height: uint }
  { price: uint }
)

;; Map to store index snapshots
(define-map index-snapshots
  { block-height: uint }
  {
    value: uint,
    total-weight: uint,
    timestamp: uint
  }
)

;; Counter for carbon type IDs
(define-data-var next-type-id uint u1)

;; public functions
;;

;; Add a new carbon credit type to the index
(define-public (add-carbon-type (name (string-ascii 50)) (description (string-ascii 200)) (weight uint) (initial-price uint))
  (let
    (
      (type-id (var-get next-type-id))
      (current-weight (var-get total-index-weight))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> weight u0) err-invalid-weight)
    (asserts! (> initial-price u0) err-invalid-price)

    ;; Store the carbon type
    (map-set carbon-types
      { type-id: type-id }
      {
        name: name,
        description: description,
        weight: weight,
        current-price: initial-price,
        total-supply: u0,
        active: true,
        created-at: stacks-block-height
      }
    )

    ;; Record initial price
    (map-set price-history
      { type-id: type-id, block-height: stacks-block-height }
      { price: initial-price }
    )

    ;; Update total weight and type counter
    (var-set total-index-weight (+ current-weight weight))
    (var-set next-type-id (+ type-id u1))

    ;; Update index
    (unwrap-panic (update-index-value))

    (ok type-id)
  )
)

;; Update the price of a carbon credit type
(define-public (update-price (type-id uint) (new-price uint))
  (let
    (
      (carbon-type (unwrap! (map-get? carbon-types { type-id: type-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-price u0) err-invalid-price)
    (asserts! (get active carbon-type) err-invalid-carbon-type)

    ;; Update the carbon type with new price
    (map-set carbon-types
      { type-id: type-id }
      (merge carbon-type { current-price: new-price })
    )

    ;; Record price in history
    (map-set price-history
      { type-id: type-id, block-height: stacks-block-height }
      { price: new-price }
    )

    ;; Update index
    (unwrap-panic (update-index-value))

    (ok true)
  )
)

;; Update the weight of a carbon credit type in the index
(define-public (update-weight (type-id uint) (new-weight uint))
  (let
    (
      (carbon-type (unwrap! (map-get? carbon-types { type-id: type-id }) err-not-found))
      (old-weight (get weight carbon-type))
      (current-total-weight (var-get total-index-weight))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-weight u0) err-invalid-weight)
    (asserts! (get active carbon-type) err-invalid-carbon-type)

    ;; Update the carbon type weight
    (map-set carbon-types
      { type-id: type-id }
      (merge carbon-type { weight: new-weight })
    )

    ;; Update total weight
    (var-set total-index-weight (- (+ current-total-weight new-weight) old-weight))

    ;; Update index
    (unwrap-panic (update-index-value))

    (ok true)
  )
)

;; Deactivate a carbon credit type
(define-public (deactivate-carbon-type (type-id uint))
  (let
    (
      (carbon-type (unwrap! (map-get? carbon-types { type-id: type-id }) err-not-found))
      (type-weight (get weight carbon-type))
      (current-total-weight (var-get total-index-weight))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active carbon-type) err-invalid-carbon-type)

    ;; Deactivate the carbon type
    (map-set carbon-types
      { type-id: type-id }
      (merge carbon-type { active: false })
    )

    ;; Remove weight from total
    (var-set total-index-weight (- current-total-weight type-weight))

    ;; Update index
    (unwrap-panic (update-index-value))

    (ok true)
  )
)

;; Reactivate a carbon credit type
(define-public (reactivate-carbon-type (type-id uint))
  (let
    (
      (carbon-type (unwrap! (map-get? carbon-types { type-id: type-id }) err-not-found))
      (type-weight (get weight carbon-type))
      (current-total-weight (var-get total-index-weight))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get active carbon-type)) err-invalid-carbon-type)

    ;; Reactivate the carbon type
    (map-set carbon-types
      { type-id: type-id }
      (merge carbon-type { active: true })
    )

    ;; Add weight back to total
    (var-set total-index-weight (+ current-total-weight type-weight))

    ;; Update index
    (unwrap-panic (update-index-value))

    (ok true)
  )
)

;; Update total supply for a carbon type
(define-public (update-supply (type-id uint) (new-supply uint))
  (let
    (
      (carbon-type (unwrap! (map-get? carbon-types { type-id: type-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active carbon-type) err-invalid-carbon-type)

    ;; Update the carbon type supply
    (map-set carbon-types
      { type-id: type-id }
      (merge carbon-type { total-supply: new-supply })
    )

    (ok true)
  )
)

;; Calculate and update the index value based on weighted prices
(define-private (update-index-value)
  (let
    (
      (total-weight (var-get total-index-weight))
      (new-index-value (calculate-index-value))
    )
    ;; Update index value and last update block
    (var-set index-value new-index-value)
    (var-set last-update-block stacks-block-height)

    ;; Store snapshot
    (map-set index-snapshots
      { block-height: stacks-block-height }
      {
        value: new-index-value,
        total-weight: total-weight,
        timestamp: stacks-block-height
      }
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get information about a carbon credit type
(define-read-only (get-carbon-type (type-id uint))
  (map-get? carbon-types { type-id: type-id })
)

;; Get the current index value
(define-read-only (get-index-value)
  (ok (var-get index-value))
)

;; Get the total index weight
(define-read-only (get-total-weight)
  (ok (var-get total-index-weight))
)

;; Get the last update block
(define-read-only (get-last-update-block)
  (ok (var-get last-update-block))
)

;; Get historical price for a carbon type at a specific block
(define-read-only (get-price-at-block (type-id uint) (height uint))
  (map-get? price-history { type-id: type-id, block-height: height })
)

;; Get index snapshot at a specific block
(define-read-only (get-index-snapshot (height uint))
  (map-get? index-snapshots { block-height: height })
)

;; Get the next type ID
(define-read-only (get-next-type-id)
  (ok (var-get next-type-id))
)

;; Check if caller is contract owner
(define-read-only (is-contract-owner (caller principal))
  (ok (is-eq caller contract-owner))
)

;; private functions
;;

;; Calculate weighted index value across all active carbon types
;; This is a simplified calculation - in production you might want more sophisticated algorithms
(define-private (calculate-index-value)
  (let
    (
      (total-weight (var-get total-index-weight))
    )
    (if (is-eq total-weight u0)
      u0
      ;; This would need to iterate through all carbon types
      ;; For now, returning a placeholder that would be computed
      ;; In a real implementation, you'd sum (price * weight) for all active types
      u100000000  ;; Placeholder for weighted calculation
    )
  )
)
