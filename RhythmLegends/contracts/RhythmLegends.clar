;; Rhythm Legends
;; A harmonious realm where musicians compete in beat battles and earn melodic rewards

;; ===========================================
;; HARMONIC CONSTANTS
;; ===========================================

(define-constant maestro tx-sender)
(define-constant err-maestro-only (err u100))
(define-constant err-track-not-found (err u101))
(define-constant err-already-performed (err u102))
(define-constant err-track-ended (err u103))
(define-constant err-insufficient-tokens (err u104))
(define-constant err-track-not-ended (err u105))
(define-constant err-invalid-track (err u106))
(define-constant err-no-royalties-left (err u107))
(define-constant err-invalid-melody (err u400))
(define-constant err-invalid-rhythm (err u401))
(define-constant err-invalid-length (err u402))
(define-constant err-empty-rhythm (err u403))
(define-constant err-already-mixed (err u404))
(define-constant err-performance-already-scored (err u405))
(define-constant err-invalid-entry-fee (err u406))
(define-constant err-insufficient-studio-funds (err u407))

;; ===========================================
;; HARMONIC VARIABLES
;; ===========================================

(define-data-var next-track-id uint u1)
(define-data-var studio-entry-fee uint u1000000)
(define-data-var studio-funds uint u0)

;; ===========================================
;; HARMONIC MAPS
;; ===========================================

(define-map beat-tracks 
  { track-id: uint }
  {
    melody-description: (string-ascii 200),
    perfect-rhythm: (string-ascii 100),
    producer: principal,
    recording-start: uint,
    recording-end: uint,
    royalty-pool: uint,
    performers-joined: uint,
    perfect-performances: uint,
    is-ended: bool,
    is-mixed: bool
  }
)

(define-map performer-rhythms
  { track-id: uint, performer: principal }
  { 
    submitted-rhythm: (string-ascii 100),
    performed-at: uint,
    is-perfect: (optional bool),
    royalties-paid: bool
  }
)

(define-map track-champions
  { track-id: uint }
  { 
    perfect-performers: (list 100 principal),
    royalties-per-performer: uint
  }
)

(define-map performer-records
  { performer: principal }
  {
    tracks-entered: uint,
    perfect-scores: uint,
    total-royalties: uint,
    combo-streak: uint,
    max-combo: uint
  }
)

;; ===========================================
;; HARMONIC READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-beat-track (track-id uint))
  (map-get? beat-tracks { track-id: track-id })
)

(define-read-only (get-track-summary (track-id uint))
  (match (get-beat-track track-id)
    track-info (some {
      melody-description: (get melody-description track-info),
      producer: (get producer track-info),
      recording-end: (get recording-end track-info),
      royalty-pool: (get royalty-pool track-info),
      performers-joined: (get performers-joined track-info),
      is-ended: (get is-ended track-info)
    })
    none
  )
)

(define-read-only (get-performer-rhythm (track-id uint) (performer principal))
  (map-get? performer-rhythms { track-id: track-id, performer: performer })
)

(define-read-only (get-track-champions (track-id uint))
  (map-get? track-champions { track-id: track-id })
)

(define-read-only (get-performer-record (performer principal))
  (default-to 
    { tracks-entered: u0, perfect-scores: u0, total-royalties: u0, combo-streak: u0, max-combo: u0 }
    (map-get? performer-records { performer: performer })
  )
)

(define-read-only (get-current-track-id)
  (- (var-get next-track-id) u1)
)

(define-read-only (get-next-track-id)
  (var-get next-track-id)
)

(define-read-only (get-studio-entry-fee)
  (var-get studio-entry-fee)
)

(define-read-only (get-studio-funds)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-track-recording (track-id uint))
  (match (get-beat-track track-id)
    track-info (and 
      (>= block-height (get recording-start track-info))
      (< block-height (get recording-end track-info))
      (not (get is-ended track-info))
    )
    false
  )
)

(define-read-only (can-claim-royalties (track-id uint) (performer principal))
  (match (get-performer-rhythm track-id performer)
    rhythm-info (and
      (is-some (get is-perfect rhythm-info))
      (is-eq (unwrap-panic (get is-perfect rhythm-info)) true)
      (not (get royalties-paid rhythm-info))
    )
    false
  )
)

;; ===========================================
;; HARMONIC PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-performer-record (performer principal) (perfect bool) (royalties uint))
  (let ((current-record (get-performer-record performer)))
    (let ((new-combo (if perfect (+ (get combo-streak current-record) u1) u0)))
      (map-set performer-records
        { performer: performer }
        {
          tracks-entered: (+ (get tracks-entered current-record) u1),
          perfect-scores: (if perfect (+ (get perfect-scores current-record) u1) (get perfect-scores current-record)),
          total-royalties: (+ (get total-royalties current-record) royalties),
          combo-streak: new-combo,
          max-combo: (if (> new-combo (get max-combo current-record)) 
                           new-combo 
                           (get max-combo current-record))
        }
      )
    )
  )
)

(define-private (finalize-champions (track-id uint))
  (match (get-beat-track track-id)
    track-info (begin
      (map-set beat-tracks
        { track-id: track-id }
        (merge track-info { is-mixed: true })
      )
      true
    )
    false
  )
)

(define-private (rhythm-matches (rhythm1 (string-ascii 100)) (rhythm2 (string-ascii 100)))
  (is-eq rhythm1 rhythm2)
)

;; ===========================================
;; HARMONIC PUBLIC FUNCTIONS
;; ===========================================

(define-public (produce-track (melody-description (string-ascii 200)) (perfect-rhythm (string-ascii 100)) (recording-blocks uint))
  (let ((track-id (var-get next-track-id)))
    (asserts! (> recording-blocks u0) err-invalid-length)
    (asserts! (> (len melody-description) u0) err-invalid-melody)
    (asserts! (> (len perfect-rhythm) u0) err-invalid-rhythm)
    
    (try! (stx-transfer? (var-get studio-entry-fee) tx-sender (as-contract tx-sender)))
    
    (map-set beat-tracks
      { track-id: track-id }
      {
        melody-description: melody-description,
        perfect-rhythm: perfect-rhythm,
        producer: tx-sender,
        recording-start: block-height,
        recording-end: (+ block-height recording-blocks),
        royalty-pool: (var-get studio-entry-fee),
        performers-joined: u0,
        perfect-performances: u0,
        is-ended: false,
        is-mixed: false
      }
    )
    
    (var-set next-track-id (+ track-id u1))
    
    (ok track-id)
  )
)

(define-public (perform-track (track-id uint) (submitted-rhythm (string-ascii 100)))
  (let ((track-info (unwrap! (get-beat-track track-id) err-track-not-found)))
    (asserts! (is-track-recording track-id) err-track-ended)
    (asserts! (is-none (get-performer-rhythm track-id tx-sender)) err-already-performed)
    (asserts! (> (len submitted-rhythm) u0) err-empty-rhythm)
    
    (try! (stx-transfer? (var-get studio-entry-fee) tx-sender (as-contract tx-sender)))
    
    (map-set beat-tracks
      { track-id: track-id }
      (merge track-info { 
        royalty-pool: (+ (get royalty-pool track-info) (var-get studio-entry-fee)),
        performers-joined: (+ (get performers-joined track-info) u1)
      })
    )
    
    (map-set performer-rhythms
      { track-id: track-id, performer: tx-sender }
      { 
        submitted-rhythm: submitted-rhythm, 
        performed-at: block-height,
        is-perfect: none,
        royalties-paid: false
      }
    )
    
    (ok true)
  )
)

(define-public (end-track (track-id uint))
  (let ((track-info (unwrap! (get-beat-track track-id) err-track-not-found)))
    (asserts! (>= block-height (get recording-end track-info)) err-track-not-ended)
    (asserts! (not (get is-ended track-info)) err-track-ended)
    
    (map-set beat-tracks
      { track-id: track-id }
      (merge track-info { is-ended: true })
    )
    
    (finalize-champions track-id)
    
    (ok true)
  )
)

(define-public (mix-track (track-id uint))
  (let ((track-info (unwrap! (get-beat-track track-id) err-track-not-found)))
    (asserts! (get is-ended track-info) err-track-not-ended)
    (asserts! (not (get is-mixed track-info)) err-already-mixed)
    
    (map-set beat-tracks
      { track-id: track-id }
      (merge track-info { is-mixed: true })
    )
    
    (ok true)
  )
)

(define-public (score-performance (track-id uint) (performer principal))
  (let (
    (track-info (unwrap! (get-beat-track track-id) err-track-not-found))
    (rhythm-info (unwrap! (get-performer-rhythm track-id performer) err-track-not-found))
  )
    (asserts! (get is-ended track-info) err-track-not-ended)
    (asserts! (is-none (get is-perfect rhythm-info)) err-performance-already-scored)
    
    (let ((is-perfect (rhythm-matches (get submitted-rhythm rhythm-info) (get perfect-rhythm track-info))))
      (map-set performer-rhythms
        { track-id: track-id, performer: performer }
        (merge rhythm-info { is-perfect: (some is-perfect) })
      )
      
      (update-performer-record performer is-perfect u0)
      
      (ok is-perfect)
    )
  )
)

(define-public (claim-royalties (track-id uint))
  (let (
    (track-info (unwrap! (get-beat-track track-id) err-track-not-found))
    (rhythm-info (unwrap! (get-performer-rhythm track-id tx-sender) err-track-not-found))
  )
    (asserts! (get is-mixed track-info) err-track-not-ended)
    (asserts! (can-claim-royalties track-id tx-sender) err-no-royalties-left)
    
    (let (
      (total-pool (get royalty-pool track-info))
      (performers (get performers-joined track-info))
      (royalty-amount (if (> performers u0) (/ total-pool u2) u0))
    )
      
      (try! (as-contract (stx-transfer? royalty-amount tx-sender tx-sender)))
      
      (map-set performer-rhythms
        { track-id: track-id, performer: tx-sender }
        (merge rhythm-info { royalties-paid: true })
      )
      
      (let ((current-record (get-performer-record tx-sender)))
        (map-set performer-records
          { performer: tx-sender }
          (merge current-record { 
            total-royalties: (+ (get total-royalties current-record) royalty-amount) 
          })
        )
      )
      
      (ok royalty-amount)
    )
  )
)

;; ===========================================
;; MAESTRO FUNCTIONS
;; ===========================================

(define-public (set-studio-entry-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender maestro) err-maestro-only)
    (asserts! (> new-fee u0) err-invalid-entry-fee)
    (var-set studio-entry-fee new-fee)
    (ok true)
  )
)

(define-public (emergency-end-track (track-id uint))
  (begin
    (asserts! (is-eq tx-sender maestro) err-maestro-only)
    (let ((track-info (unwrap! (get-beat-track track-id) err-track-not-found)))
      (map-set beat-tracks
        { track-id: track-id }
        (merge track-info { is-ended: true, is-mixed: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-studio-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender maestro) err-maestro-only)
    (let ((current-funds (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-funds) err-insufficient-studio-funds)
      (try! (as-contract (stx-transfer? amount tx-sender maestro)))
      (ok amount)
    )
  )
)