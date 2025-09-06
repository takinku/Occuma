;; Occuma Smart Contract
;; A contract for creating, managing, and casting spells on Stacks

;; Constants
(define-constant archmage tx-sender)
(define-constant err-archmage-only (err u300))
(define-constant err-spell-lost (err u301))
(define-constant err-forbidden (err u302))
(define-constant err-spell-duplicated (err u303))
(define-constant err-spell-consumed (err u304))
(define-constant err-invalid-incantation-time (err u305))
(define-constant err-spell-dormant (err u306))

;; Data Variables
(define-data-var grimoire-index uint u0)
(define-data-var academy-sealed bool false)

;; Data Maps
(define-map spell-book 
  uint 
  {
    enchanter: principal,
    incantation: (string-ascii 100),
    ritual-notes: (string-ascii 500),
    activation-block: uint,
    mana-cost: uint,
    consumed: bool,
    caster: (optional principal),
    inscribed-at: uint
  }
)

(define-map mage-chronicles principal uint)

;; Private Functions
(define-private (is-archmage)
  (is-eq tx-sender archmage)
)

(define-private (is-spell-enchanter (spell-id uint))
  (match (map-get? spell-book spell-id)
    spell-data (is-eq tx-sender (get enchanter spell-data))
    false
  )
)

(define-private (advance-grimoire-index)
  (let ((current-index (var-get grimoire-index)))
    (var-set grimoire-index (+ current-index u1))
    (+ current-index u1)
  )
)

(define-private (chronicle-mage-activity (wizard principal))
  (let ((current-chronicles (default-to u0 (map-get? mage-chronicles wizard))))
    (map-set mage-chronicles wizard (+ current-chronicles u1))
  )
)

;; Public Functions

;; Inscribe a new spell
(define-public (inscribe-spell (incantation (string-ascii 100)) (ritual-notes (string-ascii 500)) (activation-block uint) (mana-cost uint))
  (let (
    (spell-id (advance-grimoire-index))
    (current-block stacks-block-height)
  )
    (asserts! (not (var-get academy-sealed)) (err u777))
    (asserts! (> activation-block current-block) err-invalid-incantation-time)
    (asserts! (> mana-cost u0) (err u307))
    
    (map-set spell-book spell-id
      {
        enchanter: tx-sender,
        incantation: incantation,
        ritual-notes: ritual-notes,
        activation-block: activation-block,
        mana-cost: mana-cost,
        consumed: false,
        caster: none,
        inscribed-at: current-block
      }
    )
    
    (chronicle-mage-activity tx-sender)
    (ok spell-id)
  )
)

;; Cast a spell when conditions are met
(define-public (cast-spell (spell-id uint))
  (let (
    (spell-data (unwrap! (map-get? spell-book spell-id) err-spell-lost))
    (current-block stacks-block-height)
  )
    (asserts! (not (var-get academy-sealed)) (err u777))
    (asserts! (not (get consumed spell-data)) err-spell-consumed)
    (asserts! (>= current-block (get activation-block spell-data)) err-spell-dormant)
    
    (map-set spell-book spell-id
      (merge spell-data
        {
          consumed: true,
          caster: (some tx-sender)
        }
      )
    )
    
    ;; Transfer mana reward to the caster
    (try! (stx-transfer? (get mana-cost spell-data) (get enchanter spell-data) tx-sender))
    
    (ok true)
  )
)

;; Revise spell (only by enchanter, before consumption)
(define-public (revise-spell (spell-id uint) (new-incantation (string-ascii 100)) (new-notes (string-ascii 500)))
  (let (
    (spell-data (unwrap! (map-get? spell-book spell-id) err-spell-lost))
  )
    (asserts! (not (var-get academy-sealed)) (err u777))
    (asserts! (is-spell-enchanter spell-id) err-forbidden)
    (asserts! (not (get consumed spell-data)) err-spell-consumed)
    
    (map-set spell-book spell-id
      (merge spell-data
        {
          incantation: new-incantation,
          ritual-notes: new-notes
        }
      )
    )
    
    (ok true)
  )
)

;; Banish spell (only by enchanter, before consumption)
(define-public (banish-spell (spell-id uint))
  (let (
    (spell-data (unwrap! (map-get? spell-book spell-id) err-spell-lost))
  )
    (asserts! (not (var-get academy-sealed)) (err u777))
    (asserts! (is-spell-enchanter spell-id) err-forbidden)
    (asserts! (not (get consumed spell-data)) err-spell-consumed)
    
    (map-delete spell-book spell-id)
    (ok true)
  )
)

;; Seal academy (archmage only)
(define-public (seal-academy)
  (begin
    (asserts! (is-archmage) err-archmage-only)
    (var-set academy-sealed true)
    (ok true)
  )
)

;; Unseal academy (archmage only)
(define-public (unseal-academy)
  (begin
    (asserts! (is-archmage) err-archmage-only)
    (var-set academy-sealed false)
    (ok true)
  )
)

;; Read-only Functions

;; Get spell details
(define-read-only (get-spell-details (spell-id uint))
  (map-get? spell-book spell-id)
)

;; Get current grimoire index
(define-read-only (get-grimoire-index)
  (var-get grimoire-index)
)

;; Get mage chronicles
(define-read-only (get-mage-chronicles (wizard principal))
  (default-to u0 (map-get? mage-chronicles wizard))
)

;; Check if academy is sealed
(define-read-only (is-academy-sealed)
  (var-get academy-sealed)
)

;; Check if spell is ready to cast
(define-read-only (is-spell-ready (spell-id uint))
  (match (map-get? spell-book spell-id)
    spell-data 
    (and 
      (not (get consumed spell-data))
      (>= stacks-block-height (get activation-block spell-data))
    )
    false
  )
)

;; Get archmage
(define-read-only (get-archmage)
  archmage
)

;; Check if user is spell enchanter
(define-read-only (is-user-enchanter (spell-id uint) (wizard principal))
  (match (map-get? spell-book spell-id)
    spell-data (is-eq wizard (get enchanter spell-data))
    false
  )
)