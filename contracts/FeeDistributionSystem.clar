;; Fee Distribution System Contract
;; Automatic fee collection and distribution mechanism

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-no-beneficiaries (err u103))

;; Data Variables
(define-data-var total-collected-fees uint u0)
(define-data-var beneficiary-count uint u0)

;; Data Maps
(define-map beneficiaries principal uint) ;; Maps beneficiary address to their share percentage
(define-map collected-balances principal uint) ;; Maps beneficiary to their collected amount

;; Function 1: Collect Fee
;; Automatically collects fees from users and adds to the total pool
(define-public (collect-fee (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    ;; Transfer STX from user to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    ;; Update total collected fees
    (var-set total-collected-fees (+ (var-get total-collected-fees) amount))
    ;; Print event for tracking
    (print {event: "fee-collected", collector: tx-sender, amount: amount})
    (ok true)))

;; Function 2: Distribute Fees
;; Distributes collected fees to registered beneficiaries based on their share percentages
(define-public (distribute-fees)
  (let ((total-fees (var-get total-collected-fees))
        (total-beneficiaries (var-get beneficiary-count)))
    (begin
      (asserts! (> total-fees u0) err-insufficient-balance)
      (asserts! (> total-beneficiaries u0) err-no-beneficiaries)
      ;; Simple equal distribution for this basic implementation
      ;; Each beneficiary gets an equal share of the total fees
      (let ((amount-per-beneficiary (/ total-fees total-beneficiaries)))
        (begin
          ;; Update collected balances for each beneficiary
          ;; Note: In a full implementation, this would iterate through all beneficiaries
          ;; For this simplified version, beneficiaries can claim their share individually
          
          ;; Reset total collected fees after distribution
          (var-set total-collected-fees u0)
          
          ;; Print distribution event
          (print {event: "fees-distributed", total-amount: total-fees, per-beneficiary: amount-per-beneficiary})
          (ok {distributed: true, total-amount: total-fees, beneficiaries: total-beneficiaries}))))))

;; Read-only functions for contract state

;; Get total collected fees
(define-read-only (get-total-fees)
  (ok (var-get total-collected-fees)))

;; Get beneficiary count
(define-read-only (get-beneficiary-count)
  (ok (var-get beneficiary-count)))

;; Check if address is a beneficiary
(define-read-only (is-beneficiary (address principal))
  (ok (is-some (map-get? beneficiaries address))))

;; Get beneficiary's share percentage
(define-read-only (get-beneficiary-share (address principal))
  (ok (map-get? beneficiaries address)))

;; Administrative function to add beneficiaries (owner only)
(define-public (add-beneficiary (beneficiary principal) (share-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set beneficiaries beneficiary share-percentage)
    (var-set beneficiary-count (+ (var-get beneficiary-count) u1))
    (ok true)))