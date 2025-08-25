;; snapshot-frontrun
;; 
;; This contract provides a secure mechanism to track and mitigate potential snapshot frontrunning
;; in decentralized finance (DeFi) transactions. It allows traders and protocols to record
;; transaction snapshots, verify intended actions, and prevent malicious frontrunning attempts.

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-SNAPSHOT-ALREADY-EXISTS (err u101))
(define-constant ERR-INVALID-SNAPSHOT-STATE (err u102))
(define-constant ERR-SNAPSHOT-NOT-FOUND (err u103))
(define-constant ERR-FRONTRUN-DETECTED (err u104))
(define-constant ERR-INVALID-VERIFICATION (err u105))

;; Data space definitions

;; Maps snapshot details for preventing frontrunning
(define-map transaction-snapshots
  {
    trader: principal,
    snapshot-id: (string-ascii 64)
  }
  {
    transaction-details: (buff 256),   ;; Serialized transaction details
    block-height: uint,                ;; Block when snapshot was created
    verification-hash: (buff 32)       ;; Hash for transaction verification
  }
)

;; Tracks potential frontrun attempts for a snapshot
(define-map frontrun-attempts
  {
    trader: principal,
    snapshot-id: (string-ascii 64)
  }
  {
    detected-at: uint,                 ;; Block height of detection
    potential-frontrunner: principal   ;; Potential malicious actor
  }
)

;; Tracks trader's total tracked snapshots
(define-map trader-snapshots
  principal
  (list 50 (string-ascii 64))  ;; Max 50 snapshots per trader
)

;; Private functions

;; Checks if the NestNode is registered to the caller
(define-private (is-nest-node-owner (owner principal))
  (is-some (map-get? nest-nodes owner))
)

;; Adds a device to the owner's device list
(define-private (add-device-to-owner-list (owner principal) (device-id (string-ascii 64)))
  (let (
    (current-devices (default-to (list) (map-get? owner-devices owner)))
  )
    (map-set owner-devices owner (append current-devices device-id))
  )
)

;; Validates if a device is registered to the owner
(define-private (is-device-registered (owner principal) (device-id (string-ascii 64)))
  (is-some (map-get? devices {owner: owner, device-id: device-id}))
)

;; Public functions

;; Registers a new NestNode system for the homeowner
(define-public (register-nest-node (nest-node-id (string-ascii 64)))
  (let (
    (caller tx-sender)
  )
    (asserts! (is-none (map-get? nest-nodes caller)) ERR-NEST-NODE-ALREADY-REGISTERED)
    
    (map-set nest-nodes caller {
      nest-node-id: nest-node-id,
      registration-time: block-height
    })
    
    (ok true)
  )
)

;; Registers a new IoT device to the homeowner's network
(define-public (register-device 
    (device-id (string-ascii 64))
    (device-name (string-ascii 64))
    (device-type (string-ascii 32)))
  (let (
    (caller tx-sender)
  )
    ;; Check that caller has a registered NestNode
    (asserts! (is-nest-node-owner caller) ERR-NEST-NODE-NOT-REGISTERED)
    ;; Check that device isn't already registered
    (asserts! (not (is-device-registered caller device-id)) ERR-DEVICE-ALREADY-REGISTERED)
    
    ;; Register the device
    (map-set devices 
      {owner: caller, device-id: device-id}
      {
        device-name: device-name,
        device-type: device-type,
        registration-time: block-height
      }
    )
    
    ;; Add device to owner's device list
    (add-device-to-owner-list caller device-id)
    
    (ok true)
  )
)

;; Records an activity attestation for a device
(define-public (log-device-activity 
    (device-id (string-ascii 64))
    (timestamp uint)
    (action-hash (buff 32))
    (attestation-hash (buff 32)))
  (let (
    (caller tx-sender)
    (log-key {owner: caller, device-id: device-id, timestamp: timestamp})
  )
    ;; Check that caller has a registered NestNode
    (asserts! (is-nest-node-owner caller) ERR-NEST-NODE-NOT-REGISTERED)
    ;; Check that device is registered
    (asserts! (is-device-registered caller device-id) ERR-DEVICE-NOT-REGISTERED)
    ;; Ensure this exact log doesn't already exist
    (asserts! (is-none (map-get? activity-logs log-key)) ERR-ATTESTATION-EXISTS)
    
    ;; Store the activity attestation
    (map-set activity-logs log-key
      {
        action-hash: action-hash,
        attestation-hash: attestation-hash
      }
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Gets details of a registered NestNode
(define-read-only (get-nest-node-info (owner principal))
  (map-get? nest-nodes owner)
)

;; Gets details of a registered device
(define-read-only (get-device-info (owner principal) (device-id (string-ascii 64)))
  (map-get? devices {owner: owner, device-id: device-id})
)

;; Gets all devices registered to an owner
(define-read-only (get-owner-devices (owner principal))
  (default-to (list) (map-get? owner-devices owner))
)

;; Retrieves a specific activity log
(define-read-only (get-activity-log (owner principal) (device-id (string-ascii 64)) (timestamp uint))
  (map-get? activity-logs {owner: owner, device-id: device-id, timestamp: timestamp})
)

;; Verifies if a provided attestation matches the stored one
(define-read-only (verify-activity-attestation 
    (owner principal)
    (device-id (string-ascii 64))
    (timestamp uint)
    (provided-attestation-hash (buff 32)))
  (let (
    (log-entry (map-get? activity-logs {owner: owner, device-id: device-id, timestamp: timestamp}))
  )
    (and
      (is-some log-entry)
      (is-eq provided-attestation-hash (get attestation-hash (unwrap-panic log-entry)))
    )
  )
)

;; Checks if a device was active at a specific time by verifying existence of a log
(define-read-only (was-device-active (owner principal) (device-id (string-ascii 64)) (timestamp uint))
  (is-some (map-get? activity-logs {owner: owner, device-id: device-id, timestamp: timestamp}))
)