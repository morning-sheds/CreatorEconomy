
;; title: CreatorEconomy
;; version: 1.0.0
;; summary: Synthetic assets smart contract for tracking influencer platforms and content monetization trends
;; description: This contract enables creation and trading of synthetic assets that track the performance
;;              of influencer platforms, content creators, and monetization trends in the creator economy

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-PLATFORM (err u101))
(define-constant ERR-INVALID-CREATOR (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-ASSET-NOT-FOUND (err u104))
(define-constant ERR-INVALID-PRICE (err u105))
(define-constant ERR-PLATFORM-ALREADY-EXISTS (err u106))
(define-constant ERR-CREATOR-ALREADY-EXISTS (err u107))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var next-platform-id uint u1)
(define-data-var next-creator-id uint u1)
(define-data-var next-asset-id uint u1)
(define-data-var total-trading-volume uint u0)

;; Platform data structure
(define-map platforms
  { platform-id: uint }
  {
    name: (string-ascii 64),
    creator: principal,
    total-creators: uint,
    total-revenue: uint,
    avg-engagement-rate: uint, ;; represented as basis points (e.g., 500 = 5%)
    is-active: bool,
    created-at: uint
  }
)

;; Creator data structure
(define-map creators
  { creator-id: uint }
  {
    name: (string-ascii 64),
    platform-id: uint,
    follower-count: uint,
    engagement-rate: uint, ;; basis points
    monthly-revenue: uint,
    content-category: (string-ascii 32),
    is-verified: bool,
    created-at: uint
  }
)

;; Synthetic asset data structure
(define-map synthetic-assets
  { asset-id: uint }
  {
    name: (string-ascii 64),
    symbol: (string-ascii 16),
    asset-type: (string-ascii 32), ;; "platform", "creator", "category"
    underlying-id: uint, ;; references platform-id or creator-id
    current-price: uint,
    total-supply: uint,
    market-cap: uint,
    created-at: uint
  }
)

;; User asset holdings
(define-map user-holdings
  { user: principal, asset-id: uint }
  { balance: uint }
)

;; Platform registration
(define-public (register-platform (name (string-ascii 64)))
  (let
    (
      (platform-id (var-get next-platform-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? platforms { platform-id: platform-id })) ERR-PLATFORM-ALREADY-EXISTS)

    (map-set platforms
      { platform-id: platform-id }
      {
        name: name,
        creator: tx-sender,
        total-creators: u0,
        total-revenue: u0,
        avg-engagement-rate: u0,
        is-active: true,
        created-at: block-height
      }
    )

    (var-set next-platform-id (+ platform-id u1))
    (ok platform-id)
  )
)

;; Creator registration
(define-public (register-creator
  (name (string-ascii 64))
  (platform-id uint)
  (follower-count uint)
  (engagement-rate uint)
  (monthly-revenue uint)
  (content-category (string-ascii 32))
)
  (let
    (
      (creator-id (var-get next-creator-id))
      (platform (map-get? platforms { platform-id: platform-id }))
    )
    (asserts! (is-some platform) ERR-INVALID-PLATFORM)
    (asserts! (is-none (map-get? creators { creator-id: creator-id })) ERR-CREATOR-ALREADY-EXISTS)

    (map-set creators
      { creator-id: creator-id }
      {
        name: name,
        platform-id: platform-id,
        follower-count: follower-count,
        engagement-rate: engagement-rate,
        monthly-revenue: monthly-revenue,
        content-category: content-category,
        is-verified: false,
        created-at: block-height
      }
    )

    ;; Update platform creator count
    (match platform
      platform-data
      (map-set platforms
        { platform-id: platform-id }
        (merge platform-data { total-creators: (+ (get total-creators platform-data) u1) })
      )
      false
    )

    (var-set next-creator-id (+ creator-id u1))
    (ok creator-id)
  )
)

;; Create synthetic asset
(define-public (create-synthetic-asset
  (name (string-ascii 64))
  (symbol (string-ascii 16))
  (asset-type (string-ascii 32))
  (underlying-id uint)
  (initial-price uint)
  (total-supply uint)
)
  (let
    (
      (asset-id (var-get next-asset-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> initial-price u0) ERR-INVALID-PRICE)

    (map-set synthetic-assets
      { asset-id: asset-id }
      {
        name: name,
        symbol: symbol,
        asset-type: asset-type,
        underlying-id: underlying-id,
        current-price: initial-price,
        total-supply: total-supply,
        market-cap: (* initial-price total-supply),
        created-at: block-height
      }
    )

    (var-set next-asset-id (+ asset-id u1))
    (ok asset-id)
  )
)

;; Update creator metrics
(define-public (update-creator-metrics
  (creator-id uint)
  (new-follower-count uint)
  (new-engagement-rate uint)
  (new-monthly-revenue uint)
)
  (let
    (
      (creator (map-get? creators { creator-id: creator-id }))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some creator) ERR-INVALID-CREATOR)

    (match creator
      creator-data
      (begin
        (map-set creators
          { creator-id: creator-id }
          (merge creator-data {
            follower-count: new-follower-count,
            engagement-rate: new-engagement-rate,
            monthly-revenue: new-monthly-revenue
          })
        )
        (ok true)
      )
      ERR-INVALID-CREATOR
    )
  )
)

;; Update asset price
(define-public (update-asset-price (asset-id uint) (new-price uint))
  (let
    (
      (asset (map-get? synthetic-assets { asset-id: asset-id }))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-price u0) ERR-INVALID-PRICE)
    (asserts! (is-some asset) ERR-ASSET-NOT-FOUND)

    (match asset
      asset-data
      (begin
        (map-set synthetic-assets
          { asset-id: asset-id }
          (merge asset-data {
            current-price: new-price,
            market-cap: (* new-price (get total-supply asset-data))
          })
        )
        (ok true)
      )
      ERR-ASSET-NOT-FOUND
    )
  )
)

;; Buy synthetic asset
(define-public (buy-asset (asset-id uint) (amount uint))
  (let
    (
      (asset (map-get? synthetic-assets { asset-id: asset-id }))
      (current-balance (default-to u0 (get balance (map-get? user-holdings { user: tx-sender, asset-id: asset-id }))))
    )
    (asserts! (is-some asset) ERR-ASSET-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-PRICE)

    (map-set user-holdings
      { user: tx-sender, asset-id: asset-id }
      { balance: (+ current-balance amount) }
    )

    ;; Update trading volume
    (var-set total-trading-volume (+ (var-get total-trading-volume) amount))

    (ok true)
  )
)

;; Sell synthetic asset
(define-public (sell-asset (asset-id uint) (amount uint))
  (let
    (
      (asset (map-get? synthetic-assets { asset-id: asset-id }))
      (current-balance (default-to u0 (get balance (map-get? user-holdings { user: tx-sender, asset-id: asset-id }))))
    )
    (asserts! (is-some asset) ERR-ASSET-NOT-FOUND)
    (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)

    (map-set user-holdings
      { user: tx-sender, asset-id: asset-id }
      { balance: (- current-balance amount) }
    )

    ;; Update trading volume
    (var-set total-trading-volume (+ (var-get total-trading-volume) amount))

    (ok true)
  )
)

;; Read-only functions

;; Get platform info
(define-read-only (get-platform-info (platform-id uint))
  (map-get? platforms { platform-id: platform-id })
)

;; Get creator info
(define-read-only (get-creator-info (creator-id uint))
  (map-get? creators { creator-id: creator-id })
)

;; Get asset info
(define-read-only (get-asset-info (asset-id uint))
  (map-get? synthetic-assets { asset-id: asset-id })
)

;; Get user holdings
(define-read-only (get-user-holdings (user principal) (asset-id uint))
  (default-to u0 (get balance (map-get? user-holdings { user: user, asset-id: asset-id })))
)

;; Get total trading volume
(define-read-only (get-total-trading-volume)
  (var-get total-trading-volume)
)

;; Get platform count
(define-read-only (get-platform-count)
  (- (var-get next-platform-id) u1)
)

;; Get creator count
(define-read-only (get-creator-count)
  (- (var-get next-creator-id) u1)
)

;; Get asset count
(define-read-only (get-asset-count)
  (- (var-get next-asset-id) u1)
)

;; Calculate creator performance score (simplified metric)
(define-read-only (calculate-creator-score (creator-id uint))
  (match (map-get? creators { creator-id: creator-id })
    creator-data
    (let
      (
        (followers (get follower-count creator-data))
        (engagement (get engagement-rate creator-data))
        (revenue (get monthly-revenue creator-data))
      )
      ;; Simple scoring algorithm: weighted sum of normalized metrics
      (some (+
        (/ (* followers u30) u1000000) ;; follower component (max 30 points for 1M followers)
        (/ (* engagement u40) u10000)  ;; engagement component (max 40 points for 100% engagement)
        (/ (* revenue u30) u100000)    ;; revenue component (max 30 points for $100k monthly)
      ))
    )
    none
  )
)
