
;; title: RecycleChain
;; version: 1.0.0
;; summary: Supply chain tracking smart contract for recycling process verification
;; description: RecycleChain enables transparent tracking of materials through the recycling
;;              process, supporting circular economy principles by recording each step from
;;              waste collection to new product creation.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_INVALID_STATUS (err u400))
(define-constant ERR_ALREADY_EXISTS (err u409))

;; Material status constants
(define-constant STATUS_COLLECTED u1)
(define-constant STATUS_SORTED u2)
(define-constant STATUS_PROCESSED u3)
(define-constant STATUS_RECYCLED u4)
(define-constant STATUS_MANUFACTURED u5)

;; data vars
(define-data-var next-material-id uint u1)
(define-data-var next-batch-id uint u1)

;; data maps
;; Track individual materials through the recycling process
(define-map materials
  { material-id: uint }
  {
    material-type: (string-ascii 50),
    current-status: uint,
    collector: principal,
    processor: (optional principal),
    manufacturer: (optional principal),
    weight-kg: uint,
    carbon-footprint: uint,
    collection-timestamp: uint,
    processing-timestamp: (optional uint),
    recycling-timestamp: (optional uint),
    metadata: (string-ascii 500)
  }
)

;; Track processing batches
(define-map processing-batches
  { batch-id: uint }
  {
    processor: principal,
    material-ids: (list 100 uint),
    batch-status: uint,
    processing-method: (string-ascii 100),
    energy-consumed: uint,
    yield-percentage: uint,
    created-timestamp: uint,
    completed-timestamp: (optional uint)
  }
)

;; Track authorized participants in the supply chain
(define-map authorized-participants
  { participant: principal }
  {
    role: (string-ascii 20),
    company-name: (string-ascii 100),
    certification-level: uint,
    active: bool
  }
)

;; Track recycling metrics for circular economy reporting
(define-map recycling-metrics
  { period: uint }
  {
    total-materials-collected: uint,
    total-weight-processed: uint,
    total-carbon-saved: uint,
    recycling-rate: uint,
    energy-efficiency: uint
  }
)

;; public functions

;; Initialize or update participant authorization
(define-public (register-participant (participant principal) (role (string-ascii 20)) (company-name (string-ascii 100)) (certification-level uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-participants
      { participant: participant }
      {
        role: role,
        company-name: company-name,
        certification-level: certification-level,
        active: true
      }
    ))
  )
)

;; Record new material collection
(define-public (register-material (material-type (string-ascii 50)) (weight-kg uint) (carbon-footprint uint) (metadata (string-ascii 500)))
  (let
    (
      (material-id (var-get next-material-id))
      (participant-info (map-get? authorized-participants { participant: tx-sender }))
    )
    (asserts! (is-some participant-info) ERR_UNAUTHORIZED)
    (asserts! (get active (unwrap-panic participant-info)) ERR_UNAUTHORIZED)

    (map-set materials
      { material-id: material-id }
      {
        material-type: material-type,
        current-status: STATUS_COLLECTED,
        collector: tx-sender,
        processor: none,
        manufacturer: none,
        weight-kg: weight-kg,
        carbon-footprint: carbon-footprint,
        collection-timestamp: block-height,
        processing-timestamp: none,
        recycling-timestamp: none,
        metadata: metadata
      }
    )

    (var-set next-material-id (+ material-id u1))
    (ok material-id)
  )
)

;; Update material status through the recycling process
(define-public (update-material-status (material-id uint) (new-status uint) (processor (optional principal)))
  (let
    (
      (material-info (unwrap! (map-get? materials { material-id: material-id }) ERR_NOT_FOUND))
      (participant-info (map-get? authorized-participants { participant: tx-sender }))
      (current-status (get current-status material-info))
    )
    (asserts! (is-some participant-info) ERR_UNAUTHORIZED)
    (asserts! (get active (unwrap-panic participant-info)) ERR_UNAUTHORIZED)
    (asserts! (and (>= new-status u1) (<= new-status u5)) ERR_INVALID_STATUS)
    (asserts! (> new-status current-status) ERR_INVALID_STATUS)

    (map-set materials
      { material-id: material-id }
      (merge material-info {
        current-status: new-status,
        processor: (if (is-eq new-status STATUS_PROCESSED) (some tx-sender) (get processor material-info)),
        manufacturer: (if (is-eq new-status STATUS_MANUFACTURED) (some tx-sender) (get manufacturer material-info)),
        processing-timestamp: (if (is-eq new-status STATUS_PROCESSED) (some block-height) (get processing-timestamp material-info)),
        recycling-timestamp: (if (is-eq new-status STATUS_RECYCLED) (some block-height) (get recycling-timestamp material-info))
      })
    )

    (ok true)
  )
)

;; Create a processing batch
(define-public (create-processing-batch (material-ids (list 100 uint)) (processing-method (string-ascii 100)) (energy-consumed uint))
  (let
    (
      (batch-id (var-get next-batch-id))
      (participant-info (map-get? authorized-participants { participant: tx-sender }))
    )
    (asserts! (is-some participant-info) ERR_UNAUTHORIZED)
    (asserts! (get active (unwrap-panic participant-info)) ERR_UNAUTHORIZED)

    (map-set processing-batches
      { batch-id: batch-id }
      {
        processor: tx-sender,
        material-ids: material-ids,
        batch-status: STATUS_PROCESSED,
        processing-method: processing-method,
        energy-consumed: energy-consumed,
        yield-percentage: u0,
        created-timestamp: block-height,
        completed-timestamp: none
      }
    )

    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

;; Complete processing batch with yield information
(define-public (complete-processing-batch (batch-id uint) (yield-percentage uint))
  (let
    (
      (batch-info (unwrap! (map-get? processing-batches { batch-id: batch-id }) ERR_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get processor batch-info)) ERR_UNAUTHORIZED)
    (asserts! (is-none (get completed-timestamp batch-info)) ERR_INVALID_STATUS)

    (map-set processing-batches
      { batch-id: batch-id }
      (merge batch-info {
        yield-percentage: yield-percentage,
        completed-timestamp: (some block-height)
      })
    )

    (ok true)
  )
)

;; Update recycling metrics for a period
(define-public (update-recycling-metrics (period uint) (total-materials uint) (total-weight uint) (carbon-saved uint) (recycling-rate uint) (energy-efficiency uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)

    (map-set recycling-metrics
      { period: period }
      {
        total-materials-collected: total-materials,
        total-weight-processed: total-weight,
        total-carbon-saved: carbon-saved,
        recycling-rate: recycling-rate,
        energy-efficiency: energy-efficiency
      }
    )

    (ok true)
  )
)

;; read only functions

;; Get material information
(define-read-only (get-material-info (material-id uint))
  (map-get? materials { material-id: material-id })
)

;; Get processing batch information
(define-read-only (get-batch-info (batch-id uint))
  (map-get? processing-batches { batch-id: batch-id })
)

;; Get participant information
(define-read-only (get-participant-info (participant principal))
  (map-get? authorized-participants { participant: participant })
)

;; Get recycling metrics for a period
(define-read-only (get-recycling-metrics (period uint))
  (map-get? recycling-metrics { period: period })
)

;; Get current material ID counter
(define-read-only (get-next-material-id)
  (var-get next-material-id)
)

;; Get current batch ID counter
(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

;; Check if material exists and get its current status
(define-read-only (get-material-status (material-id uint))
  (match (map-get? materials { material-id: material-id })
    material-info (ok (get current-status material-info))
    ERR_NOT_FOUND
  )
)

;; Get materials by status
(define-read-only (is-material-status (material-id uint) (status uint))
  (match (map-get? materials { material-id: material-id })
    material-info (is-eq (get current-status material-info) status)
    false
  )
)

;; Verify supply chain integrity for a material
(define-read-only (verify-supply-chain (material-id uint))
  (match (map-get? materials { material-id: material-id })
    material-info
    (let
      (
        (collector-authorized (is-some (map-get? authorized-participants { participant: (get collector material-info) })))
        (processor-valid (match (get processor material-info)
          processor-principal (is-some (map-get? authorized-participants { participant: processor-principal }))
          true
        ))
        (manufacturer-valid (match (get manufacturer material-info)
          manufacturer-principal (is-some (map-get? authorized-participants { participant: manufacturer-principal }))
          true
        ))
      )
      (ok (and collector-authorized processor-valid manufacturer-valid))
    )
    ERR_NOT_FOUND
  )
)

;; private functions

;; Helper function to validate status transitions
(define-private (is-valid-status-transition (current-status uint) (new-status uint))
  (and
    (> new-status current-status)
    (<= new-status u5)
    (>= new-status u1)
  )
)
