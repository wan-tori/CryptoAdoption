
;; title: CryptoAdoption
;; version: 1.0.0
;; summary: A synthetic assets smart contract tracking cryptocurrency mainstream adoption and institutional investment
;; description: This contract tracks adoption metrics, institutional investments, and provides synthetic asset functionality

;; traits
;;

;; token definitions
;; SIP-010 fungible token trait for synthetic adoption tokens
(define-fungible-token adoption-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_METRIC_NOT_FOUND (err u103))
(define-constant ERR_UNAUTHORIZED (err u104))
(define-constant ERR_INVALID_METRIC (err u105))

;; Maximum supply of adoption tokens (100 million)
(define-constant MAX_SUPPLY u100000000000000)

;; data vars
(define-data-var total-supply uint u0)
(define-data-var contract-active bool true)
(define-data-var oracle-address (optional principal) none)

;; data maps
;; Track adoption metrics by type and timestamp
(define-map adoption-metrics
  { metric-type: (string-ascii 50), timestamp: uint }
  { value: uint, reporter: principal, verified: bool }
)

;; Track institutional investments
(define-map institutional-investments
  { institution: (string-ascii 100), investment-id: uint }
  { amount: uint, asset: (string-ascii 20), timestamp: uint, verified: bool }
)

;; Track user adoption token balances
(define-map token-balances principal uint)

;; Track authorized metric reporters
(define-map authorized-reporters principal bool)

;; Track metric history for analysis
(define-map metric-history
  { metric-type: (string-ascii 50), index: uint }
  { value: uint, timestamp: uint, block-height: uint }
)

;; Counter for investment IDs
(define-data-var next-investment-id uint u1)

;; Counter for metric history indices
(define-map metric-indices (string-ascii 50) uint)

;; public functions

;; Initialize the contract with the deployer as owner and oracle
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set oracle-address (some CONTRACT_OWNER))
    (map-set authorized-reporters CONTRACT_OWNER true)
    (ok true)
  )
)

;; Set oracle address (only owner)
(define-public (set-oracle (new-oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set oracle-address (some new-oracle))
    (ok true)
  )
)

;; Add authorized reporter (only owner)
(define-public (add-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (map-set authorized-reporters reporter true)
    (ok true)
  )
)

;; Remove authorized reporter (only owner)
(define-public (remove-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (map-delete authorized-reporters reporter)
    (ok true)
  )
)

;; Report adoption metric (only authorized reporters)
(define-public (report-adoption-metric (metric-type (string-ascii 50)) (value uint))
  (let (
    (current-block block-height)
    (current-time (default-to u0 (get-block-info? time current-block)))
    (current-index (default-to u0 (map-get? metric-indices metric-type)))
  )
    (asserts! (default-to false (map-get? authorized-reporters tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (> value u0) ERR_INVALID_METRIC)

    ;; Store the metric
    (map-set adoption-metrics
      { metric-type: metric-type, timestamp: current-time }
      { value: value, reporter: tx-sender, verified: false }
    )

    ;; Store in history
    (map-set metric-history
      { metric-type: metric-type, index: current-index }
      { value: value, timestamp: current-time, block-height: current-block }
    )

    ;; Increment index for this metric type
    (map-set metric-indices metric-type (+ current-index u1))

    (ok true)
  )
)

;; Report institutional investment (only authorized reporters)
(define-public (report-institutional-investment
  (institution (string-ascii 100))
  (amount uint)
  (asset (string-ascii 20))
)
  (let (
    (investment-id (var-get next-investment-id))
    (current-block block-height)
    (current-time (default-to u0 (get-block-info? time current-block)))
  )
    (asserts! (default-to false (map-get? authorized-reporters tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)

    (map-set institutional-investments
      { institution: institution, investment-id: investment-id }
      { amount: amount, asset: asset, timestamp: current-time, verified: false }
    )

    (var-set next-investment-id (+ investment-id u1))
    (ok investment-id)
  )
)

;; Verify metric (only oracle)
(define-public (verify-metric (metric-type (string-ascii 50)) (timestamp uint))
  (let (
    (metric-data (unwrap! (map-get? adoption-metrics { metric-type: metric-type, timestamp: timestamp }) ERR_METRIC_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (unwrap! (var-get oracle-address) ERR_UNAUTHORIZED)) ERR_UNAUTHORIZED)

    (map-set adoption-metrics
      { metric-type: metric-type, timestamp: timestamp }
      (merge metric-data { verified: true })
    )
    (ok true)
  )
)

;; Verify institutional investment (only oracle)
(define-public (verify-investment (institution (string-ascii 100)) (investment-id uint))
  (let (
    (investment-data (unwrap! (map-get? institutional-investments { institution: institution, investment-id: investment-id }) ERR_METRIC_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (unwrap! (var-get oracle-address) ERR_UNAUTHORIZED)) ERR_UNAUTHORIZED)

    (map-set institutional-investments
      { institution: institution, investment-id: investment-id }
      (merge investment-data { verified: true })
    )
    (ok true)
  )
)

;; Mint adoption tokens based on verified metrics (only oracle)
(define-public (mint-adoption-tokens (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender (unwrap! (var-get oracle-address) ERR_UNAUTHORIZED)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (<= (+ (var-get total-supply) amount) MAX_SUPPLY) ERR_INVALID_AMOUNT)

    (try! (ft-mint? adoption-token amount recipient))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)
  )
)

;; Transfer adoption tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
    (try! (ft-transfer? adoption-token amount sender recipient))
    (ok true)
  )
)

;; Emergency pause (only owner)
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set contract-active false)
    (ok true)
  )
)

;; Emergency unpause (only owner)
(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set contract-active true)
    (ok true)
  )
)

;; read only functions

;; Get adoption metric
(define-read-only (get-adoption-metric (metric-type (string-ascii 50)) (timestamp uint))
  (map-get? adoption-metrics { metric-type: metric-type, timestamp: timestamp })
)

;; Get institutional investment
(define-read-only (get-institutional-investment (institution (string-ascii 100)) (investment-id uint))
  (map-get? institutional-investments { institution: institution, investment-id: investment-id })
)

;; Get adoption token balance
(define-read-only (get-balance (account principal))
  (ft-get-balance adoption-token account)
)

;; Get total supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Get contract status
(define-read-only (is-contract-active)
  (var-get contract-active)
)

;; Get oracle address
(define-read-only (get-oracle-address)
  (var-get oracle-address)
)

;; Check if address is authorized reporter
(define-read-only (is-authorized-reporter (address principal))
  (default-to false (map-get? authorized-reporters address))
)

;; Get metric history entry
(define-read-only (get-metric-history (metric-type (string-ascii 50)) (index uint))
  (map-get? metric-history { metric-type: metric-type, index: index })
)

;; Get current metric index for a type
(define-read-only (get-metric-index (metric-type (string-ascii 50)))
  (default-to u0 (map-get? metric-indices metric-type))
)

;; Get next investment ID
(define-read-only (get-next-investment-id)
  (var-get next-investment-id)
)

;; Token name for SIP-010 compliance
(define-read-only (get-name)
  (ok "CryptoAdoption Token")
)

;; Token symbol for SIP-010 compliance
(define-read-only (get-symbol)
  (ok "ADOPT")
)

;; Token decimals for SIP-010 compliance
(define-read-only (get-decimals)
  (ok u6)
)

;; Get token URI (placeholder)
(define-read-only (get-token-uri)
  (ok (some "https://cryptoadoption.io/token-metadata"))
)

;; private functions

;; Helper function to validate metric types
(define-private (is-valid-metric-type (metric-type (string-ascii 50)))
  (or
    (is-eq metric-type "daily-active-users")
    (or
      (is-eq metric-type "institutional-adoption")
      (or
        (is-eq metric-type "merchant-acceptance")
        (is-eq metric-type "regulatory-clarity")
      )
    )
  )
)
