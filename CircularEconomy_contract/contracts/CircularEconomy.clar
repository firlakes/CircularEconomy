
;; title: CircularEconomy
;; version: 1.0.0
;; summary: Synthetic assets smart contract for waste-to-energy and recycling industry exposure
;; description: A decentralized platform for creating and trading synthetic assets
;;              representing waste-to-energy operations and recycling industry metrics

;; traits
;;

;; token definitions
(define-fungible-token ce-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-asset-exists (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-price (err u106))

;; data vars
(define-data-var total-assets uint u0)
(define-data-var platform-fee-rate uint u100) ;; 1% = 100 basis points
(define-data-var treasury-balance uint u0)

;; data maps
;; Synthetic asset definitions
(define-map synthetic-assets
    uint ;; asset-id
    {
        name: (string-ascii 64),
        symbol: (string-ascii 16),
        total-supply: uint,
        current-price: uint, ;; in microSTX
        category: (string-ascii 32), ;; "waste-to-energy" or "recycling"
        performance-multiplier: uint, ;; basis points (10000 = 1x)
        created-at: uint,
        is-active: bool
    }
)

;; User balances for synthetic assets
(define-map asset-balances
    {asset-id: uint, owner: principal}
    uint
)

;; Waste-to-energy facility data
(define-map wte-facilities
    uint ;; facility-id
    {
        name: (string-ascii 64),
        location: (string-ascii 64),
        capacity: uint, ;; in tons per day
        efficiency-rating: uint, ;; percentage (0-10000 basis points)
        energy-output: uint, ;; in MWh
        waste-processed: uint, ;; in tons
        carbon-offset: uint, ;; in kg CO2 equivalent
        operator: principal,
        is-verified: bool
    }
)

;; Recycling center data
(define-map recycling-centers
    uint ;; center-id
    {
        name: (string-ascii 64),
        location: (string-ascii 64),
        materials-processed: uint, ;; in tons
        recovery-rate: uint, ;; percentage (0-10000 basis points)
        environmental-impact: uint, ;; impact score
        operator: principal,
        is-verified: bool
    }
)

;; Performance tracking
(define-map performance-metrics
    {facility-type: (string-ascii 16), facility-id: uint, period: uint}
    {
        efficiency: uint,
        output: uint,
        environmental-benefit: uint,
        recorded-at: uint
    }
)

;; Asset price history
(define-map price-history
    {asset-id: uint, timestamp: uint}
    uint
)

;; User staking data
(define-map user-stakes
    {user: principal, asset-id: uint}
    {
        amount: uint,
        staked-at: uint,
        rewards-claimed: uint
    }
)

;; public functions

;; Initialize the contract (called once by deployer)
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        ;; Mint initial platform tokens to contract owner
        (try! (ft-mint? ce-token u1000000000000 contract-owner)) ;; 1M tokens with 6 decimals
        (ok true)
    )
)

;; Create a new synthetic asset
(define-public (create-synthetic-asset
    (name (string-ascii 64))
    (symbol (string-ascii 16))
    (initial-supply uint)
    (initial-price uint)
    (category (string-ascii 32))
    (performance-multiplier uint))
    (let
        (
            (asset-id (+ (var-get total-assets) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> initial-supply u0) err-invalid-amount)
        (asserts! (> initial-price u0) err-invalid-price)

        ;; Store asset data
        (map-set synthetic-assets asset-id {
            name: name,
            symbol: symbol,
            total-supply: initial-supply,
            current-price: initial-price,
            category: category,
            performance-multiplier: performance-multiplier,
            created-at: block-height,
            is-active: true
        })

        ;; Update total assets counter
        (var-set total-assets asset-id)

        ;; Record initial price
        (map-set price-history
            {asset-id: asset-id, timestamp: block-height}
            initial-price)

        (ok asset-id)
    )
)

;; Purchase synthetic asset tokens
(define-public (buy-synthetic-asset (asset-id uint) (amount uint))
    (let
        (
            (asset-data (unwrap! (map-get? synthetic-assets asset-id) err-not-found))
            (current-price (get current-price asset-data))
            (total-cost (* amount current-price))
            (fee (* total-cost (var-get platform-fee-rate)))
            (net-cost (/ fee u10000))
            (current-balance (default-to u0 (map-get? asset-balances {asset-id: asset-id, owner: tx-sender})))
        )
        (asserts! (get is-active asset-data) err-not-found)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Transfer STX payment
        (try! (stx-transfer? (+ total-cost net-cost) tx-sender contract-owner))

        ;; Update treasury balance
        (var-set treasury-balance (+ (var-get treasury-balance) net-cost))

        ;; Update user balance
        (map-set asset-balances
            {asset-id: asset-id, owner: tx-sender}
            (+ current-balance amount))

        (ok true)
    )
)

;; Sell synthetic asset tokens
(define-public (sell-synthetic-asset (asset-id uint) (amount uint))
    (let
        (
            (asset-data (unwrap! (map-get? synthetic-assets asset-id) err-not-found))
            (current-price (get current-price asset-data))
            (total-value (* amount current-price))
            (fee (* total-value (var-get platform-fee-rate)))
            (net-value (- total-value (/ fee u10000)))
            (current-balance (default-to u0 (map-get? asset-balances {asset-id: asset-id, owner: tx-sender})))
        )
        (asserts! (get is-active asset-data) err-not-found)
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update user balance
        (map-set asset-balances
            {asset-id: asset-id, owner: tx-sender}
            (- current-balance amount))

        ;; Transfer STX to seller
        (try! (as-contract (stx-transfer? net-value tx-sender tx-sender)))

        ;; Update treasury balance
        (var-set treasury-balance (+ (var-get treasury-balance) (/ fee u10000)))

        (ok true)
    )
)

;; Register a waste-to-energy facility
(define-public (register-wte-facility
    (facility-id uint)
    (name (string-ascii 64))
    (location (string-ascii 64))
    (capacity uint)
    (efficiency-rating uint))
    (begin
        (asserts! (is-none (map-get? wte-facilities facility-id)) err-asset-exists)
        (asserts! (<= efficiency-rating u10000) err-invalid-amount)

        (map-set wte-facilities facility-id {
            name: name,
            location: location,
            capacity: capacity,
            efficiency-rating: efficiency-rating,
            energy-output: u0,
            waste-processed: u0,
            carbon-offset: u0,
            operator: tx-sender,
            is-verified: false
        })

        (ok true)
    )
)

;; Register a recycling center
(define-public (register-recycling-center
    (center-id uint)
    (name (string-ascii 64))
    (location (string-ascii 64))
    (recovery-rate uint))
    (begin
        (asserts! (is-none (map-get? recycling-centers center-id)) err-asset-exists)
        (asserts! (<= recovery-rate u10000) err-invalid-amount)

        (map-set recycling-centers center-id {
            name: name,
            location: location,
            materials-processed: u0,
            recovery-rate: recovery-rate,
            environmental-impact: u0,
            operator: tx-sender,
            is-verified: false
        })

        (ok true)
    )
)

;; Update facility performance metrics
(define-public (update-performance-metrics
    (facility-type (string-ascii 16))
    (facility-id uint)
    (efficiency uint)
    (output uint)
    (environmental-benefit uint))
    (begin
        ;; Only contract owner or facility operator can update metrics
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-facility-operator facility-type facility-id tx-sender))
                 err-unauthorized)

        (map-set performance-metrics
            {facility-type: facility-type, facility-id: facility-id, period: block-height}
            {
                efficiency: efficiency,
                output: output,
                environmental-benefit: environmental-benefit,
                recorded-at: block-height
            })

        (ok true)
    )
)

;; Stake synthetic assets for rewards
(define-public (stake-assets (asset-id uint) (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? asset-balances {asset-id: asset-id, owner: tx-sender})))
            (current-stake (default-to {amount: u0, staked-at: u0, rewards-claimed: u0}
                           (map-get? user-stakes {user: tx-sender, asset-id: asset-id})))
        )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update balances
        (map-set asset-balances
            {asset-id: asset-id, owner: tx-sender}
            (- current-balance amount))

        ;; Update stake
        (map-set user-stakes
            {user: tx-sender, asset-id: asset-id}
            {
                amount: (+ (get amount current-stake) amount),
                staked-at: block-height,
                rewards-claimed: (get rewards-claimed current-stake)
            })

        (ok true)
    )
)

;; Update asset price (only contract owner)
(define-public (update-asset-price (asset-id uint) (new-price uint))
    (let
        (
            (asset-data (unwrap! (map-get? synthetic-assets asset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-price u0) err-invalid-price)

        ;; Update asset price
        (map-set synthetic-assets asset-id
            (merge asset-data {current-price: new-price}))

        ;; Record price history
        (map-set price-history
            {asset-id: asset-id, timestamp: block-height}
            new-price)

        (ok true)
    )
)

;; read only functions

;; Get synthetic asset data
(define-read-only (get-synthetic-asset (asset-id uint))
    (map-get? synthetic-assets asset-id)
)

;; Get user's asset balance
(define-read-only (get-asset-balance (asset-id uint) (user principal))
    (default-to u0 (map-get? asset-balances {asset-id: asset-id, owner: user}))
)

;; Get WTE facility data
(define-read-only (get-wte-facility (facility-id uint))
    (map-get? wte-facilities facility-id)
)

;; Get recycling center data
(define-read-only (get-recycling-center (center-id uint))
    (map-get? recycling-centers center-id)
)

;; Get performance metrics
(define-read-only (get-performance-metrics (facility-type (string-ascii 16)) (facility-id uint) (period uint))
    (map-get? performance-metrics {facility-type: facility-type, facility-id: facility-id, period: period})
)

;; Get asset price at specific time
(define-read-only (get-price-history (asset-id uint) (timestamp uint))
    (map-get? price-history {asset-id: asset-id, timestamp: timestamp})
)

;; Get user stake information
(define-read-only (get-user-stake (user principal) (asset-id uint))
    (map-get? user-stakes {user: user, asset-id: asset-id})
)

;; Get total number of assets
(define-read-only (get-total-assets)
    (var-get total-assets)
)

;; Get platform fee rate
(define-read-only (get-platform-fee-rate)
    (var-get platform-fee-rate)
)

;; Get treasury balance
(define-read-only (get-treasury-balance)
    (var-get treasury-balance)
)

;; Get CE token balance
(define-read-only (get-ce-token-balance (user principal))
    (ft-get-balance ce-token user)
)

;; private functions

;; Check if user is facility operator
(define-private (is-facility-operator (facility-type (string-ascii 16)) (facility-id uint) (user principal))
    (if (is-eq facility-type "wte")
        (match (map-get? wte-facilities facility-id)
            facility-data (is-eq (get operator facility-data) user)
            false)
        (if (is-eq facility-type "recycling")
            (match (map-get? recycling-centers facility-id)
                center-data (is-eq (get operator center-data) user)
                false)
            false)))

;; Calculate rewards for staked assets (placeholder implementation)
(define-private (calculate-rewards (asset-id uint) (stake-amount uint) (blocks-staked uint))
    ;; Simple reward calculation: 5% APY approximation
    ;; This would be more sophisticated in a production environment
    (/ (* stake-amount blocks-staked u5) u100)
)
