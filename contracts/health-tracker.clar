;; Pet Health Records Smart Contract - Health Tracker
;; Comprehensive pet health management system with veterinary integration

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_PET_NOT_FOUND (err u2))
(define-constant ERR_VETERINARIAN_NOT_FOUND (err u3))
(define-constant ERR_INVALID_RECORD_TYPE (err u4))
(define-constant ERR_RECORD_NOT_FOUND (err u5))
(define-constant ERR_ACCESS_DENIED (err u6))
(define-constant ERR_INVALID_DATE (err u7))
(define-constant ERR_DUPLICATE_REGISTRATION (err u8))
(define-constant ERR_EXPIRED_ACCESS (err u9))
(define-constant ERR_INVALID_HEALTH_DATA (err u10))

;; Data Variables
(define-data-var next-pet-id uint u1)
(define-data-var next-record-id uint u1)
(define-data-var next-vet-id uint u1)
(define-data-var next-appointment-id uint u1)
(define-data-var emergency-access-duration uint u604800) ;; 7 days in seconds

;; Data Maps
(define-map PetRegistry
  { pet-id: uint }
  {
    owner: principal,
    pet-name: (string-ascii 64),
    species: (string-ascii 32), ;; dog, cat, bird, reptile, etc.
    breed: (string-ascii 64),
    date-of-birth: uint,
    gender: (string-ascii 16), ;; male, female, unknown
    microchip-id: (string-ascii 32),
    registration-date: uint,
    weight-kg: uint, ;; Weight in grams for precision
    color-markings: (string-ascii 128),
    insurance-policy: (string-ascii 64),
    emergency-contact: principal,
    active-status: bool
  }
)

(define-map HealthRecords
  { record-id: uint }
  {
    pet-id: uint,
    record-type: (string-ascii 32), ;; vaccination, checkup, surgery, medication, diagnosis
    veterinarian-id: uint,
    record-date: uint,
    description: (string-ascii 256),
    treatment-notes: (string-ascii 512),
    medications-prescribed: (list 5 (string-ascii 128)),
    next-appointment-date: uint,
    urgency-level: (string-ascii 16), ;; routine, urgent, emergency
    cost-estimate: uint, ;; In cents
    follow-up-required: bool,
    health-score: uint, ;; 1-100 health assessment
    attachments: (list 3 (string-ascii 128)) ;; File references
  }
)

(define-map VaccinationRecords
  { pet-id: uint, vaccine-type: (string-ascii 64) }
  {
    veterinarian-id: uint,
    vaccination-date: uint,
    vaccine-name: (string-ascii 128),
    batch-number: (string-ascii 32),
    expiry-date: uint,
    next-due-date: uint,
    manufacturer: (string-ascii 64),
    adverse-reactions: (string-ascii 256),
    booster-required: bool,
    vaccination-site: (string-ascii 32)
  }
)

(define-map Veterinarians
  { vet-id: uint }
  {
    principal-address: principal,
    name: (string-ascii 128),
    license-number: (string-ascii 32),
    specialization: (string-ascii 64),
    clinic-name: (string-ascii 128),
    clinic-address: (string-ascii 256),
    phone-number: (string-ascii 16),
    email: (string-ascii 128),
    verification-status: (string-ascii 16), ;; pending, verified, suspended
    registration-date: uint,
    total-patients: uint,
    years-experience: uint
  }
)

(define-map MedicationSchedule
  { pet-id: uint, medication-id: uint }
  {
    medication-name: (string-ascii 128),
    dosage: (string-ascii 64),
    frequency: (string-ascii 32), ;; daily, twice-daily, weekly, etc.
    start-date: uint,
    end-date: uint,
    prescribing-vet: uint,
    administration-notes: (string-ascii 256),
    side-effects: (list 5 (string-ascii 128)),
    current-status: (string-ascii 16), ;; active, completed, discontinued
    refill-date: uint
  }
)

(define-map AccessPermissions
  { pet-id: uint, granted-to: principal }
  {
    permission-type: (string-ascii 32), ;; full, emergency, limited, veterinary
    granted-by: principal,
    granted-date: uint,
    expiry-date: uint,
    access-reason: (string-ascii 128),
    can-modify: bool,
    can-view-sensitive: bool,
    emergency-access: bool
  }
)

(define-map Appointments
  { appointment-id: uint }
  {
    pet-id: uint,
    veterinarian-id: uint,
    appointment-date: uint,
    appointment-type: (string-ascii 32), ;; checkup, vaccination, surgery, emergency
    status: (string-ascii 16), ;; scheduled, completed, cancelled, no-show
    reason: (string-ascii 256),
    duration-minutes: uint,
    cost: uint,
    notes: (string-ascii 512),
    follow-up-required: bool
  }
)

;; Private Functions
(define-private (is-pet-owner (pet-id uint) (caller principal))
  (match (map-get? PetRegistry { pet-id: pet-id })
    pet-data (is-eq (get owner pet-data) caller)
    false
  )
)

(define-private (has-veterinary-access (pet-id uint) (caller principal))
  (match (map-get? AccessPermissions { pet-id: pet-id, granted-to: caller })
    permission-data 
      (and 
        (or (is-eq (get permission-type permission-data) "veterinary") (is-eq (get permission-type permission-data) "full"))
        (>= (get expiry-date permission-data) (unwrap-panic (get-block-info? time (- block-height u1))))
      )
    false
  )
)

(define-private (has-emergency-access (pet-id uint) (caller principal))
  (let (
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (match (map-get? AccessPermissions { pet-id: pet-id, granted-to: caller })
      permission-data
        (and
          (get emergency-access permission-data)
          (>= (get expiry-date permission-data) current-time)
        )
      false
    )
  )
)

(define-private (calculate-health-score (pet-id uint))
  ;; Simplified health score calculation based on recent records
  (let (
    (base-score u85) ;; Default good health score
  )
    ;; This would normally analyze recent health records, vaccinations, etc.
    base-score
  )
)

(define-private (is-valid-veterinarian (vet-id uint))
  (match (map-get? Veterinarians { vet-id: vet-id })
    vet-data (is-eq (get verification-status vet-data) "verified")
    false
  )
)

;; Public Functions

;; Register Pet
(define-public (register-pet
  (pet-name (string-ascii 64))
  (species (string-ascii 32))
  (breed (string-ascii 64))
  (date-of-birth uint)
  (gender (string-ascii 16))
  (microchip-id (string-ascii 32))
  (weight-kg uint)
  (color-markings (string-ascii 128))
  (emergency-contact principal)
)
  (let (
    (pet-id (var-get next-pet-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (asserts! (> (len pet-name) u0) ERR_INVALID_HEALTH_DATA)
    (asserts! (> weight-kg u0) ERR_INVALID_HEALTH_DATA)
    (asserts! (< date-of-birth current-time) ERR_INVALID_DATE)
    
    (map-set PetRegistry
      { pet-id: pet-id }
      {
        owner: tx-sender,
        pet-name: pet-name,
        species: species,
        breed: breed,
        date-of-birth: date-of-birth,
        gender: gender,
        microchip-id: microchip-id,
        registration-date: current-time,
        weight-kg: weight-kg,
        color-markings: color-markings,
        insurance-policy: "",
        emergency-contact: emergency-contact,
        active-status: true
      }
    )
    (var-set next-pet-id (+ pet-id u1))
    (ok pet-id)
  )
)

;; Register Veterinarian
(define-public (register-veterinarian
  (name (string-ascii 128))
  (license-number (string-ascii 32))
  (specialization (string-ascii 64))
  (clinic-name (string-ascii 128))
  (clinic-address (string-ascii 256))
  (phone-number (string-ascii 16))
  (email (string-ascii 128))
  (years-experience uint)
)
  (let (
    (vet-id (var-get next-vet-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (asserts! (> (len name) u0) ERR_INVALID_HEALTH_DATA)
    (asserts! (> (len license-number) u0) ERR_INVALID_HEALTH_DATA)
    
    (map-set Veterinarians
      { vet-id: vet-id }
      {
        principal-address: tx-sender,
        name: name,
        license-number: license-number,
        specialization: specialization,
        clinic-name: clinic-name,
        clinic-address: clinic-address,
        phone-number: phone-number,
        email: email,
        verification-status: "pending",
        registration-date: current-time,
        total-patients: u0,
        years-experience: years-experience
      }
    )
    (var-set next-vet-id (+ vet-id u1))
    (ok vet-id)
  )
)

;; Verify Veterinarian (Owner Only)
(define-public (verify-veterinarian (vet-id uint))
  (let (
    (vet-data (unwrap! (map-get? Veterinarians { vet-id: vet-id }) ERR_VETERINARIAN_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set Veterinarians
      { vet-id: vet-id }
      (merge vet-data { verification-status: "verified" })
    )
    (ok true)
  )
)

;; Add Health Record
(define-public (add-health-record
  (pet-id uint)
  (record-type (string-ascii 32))
  (veterinarian-id uint)
  (description (string-ascii 256))
  (treatment-notes (string-ascii 512))
  (urgency-level (string-ascii 16))
  (cost-estimate uint)
)
  (let (
    (record-id (var-get next-record-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    (pet-data (unwrap! (map-get? PetRegistry { pet-id: pet-id }) ERR_PET_NOT_FOUND))
  )
    (asserts! (or 
      (is-pet-owner pet-id tx-sender)
      (has-veterinary-access pet-id tx-sender)
      (has-emergency-access pet-id tx-sender)
    ) ERR_ACCESS_DENIED)
    (asserts! (is-valid-veterinarian veterinarian-id) ERR_VETERINARIAN_NOT_FOUND)
    
    (map-set HealthRecords
      { record-id: record-id }
      {
        pet-id: pet-id,
        record-type: record-type,
        veterinarian-id: veterinarian-id,
        record-date: current-time,
        description: description,
        treatment-notes: treatment-notes,
        medications-prescribed: (list),
        next-appointment-date: u0,
        urgency-level: urgency-level,
        cost-estimate: cost-estimate,
        follow-up-required: false,
        health-score: (calculate-health-score pet-id),
        attachments: (list)
      }
    )
    (var-set next-record-id (+ record-id u1))
    (ok record-id)
  )
)

;; Add Vaccination Record
(define-public (add-vaccination
  (pet-id uint)
  (vaccine-type (string-ascii 64))
  (veterinarian-id uint)
  (vaccine-name (string-ascii 128))
  (batch-number (string-ascii 32))
  (next-due-date uint)
  (manufacturer (string-ascii 64))
)
  (let (
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    (pet-data (unwrap! (map-get? PetRegistry { pet-id: pet-id }) ERR_PET_NOT_FOUND))
  )
    (asserts! (or 
      (is-pet-owner pet-id tx-sender)
      (has-veterinary-access pet-id tx-sender)
    ) ERR_ACCESS_DENIED)
    (asserts! (is-valid-veterinarian veterinarian-id) ERR_VETERINARIAN_NOT_FOUND)
    
    (map-set VaccinationRecords
      { pet-id: pet-id, vaccine-type: vaccine-type }
      {
        veterinarian-id: veterinarian-id,
        vaccination-date: current-time,
        vaccine-name: vaccine-name,
        batch-number: batch-number,
        expiry-date: (+ current-time u31536000), ;; 1 year default expiry
        next-due-date: next-due-date,
        manufacturer: manufacturer,
        adverse-reactions: "",
        booster-required: true,
        vaccination-site: "standard"
      }
    )
    (ok true)
  )
)

;; Grant Access Permission
(define-public (grant-access
  (pet-id uint)
  (granted-to principal)
  (permission-type (string-ascii 32))
  (expiry-date uint)
  (access-reason (string-ascii 128))
  (emergency-access bool)
)
  (let (
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> expiry-date current-time) ERR_INVALID_DATE)
    
    (map-set AccessPermissions
      { pet-id: pet-id, granted-to: granted-to }
      {
        permission-type: permission-type,
        granted-by: tx-sender,
        granted-date: current-time,
        expiry-date: expiry-date,
        access-reason: access-reason,
        can-modify: (is-eq permission-type "full"),
        can-view-sensitive: (not (is-eq permission-type "limited")),
        emergency-access: emergency-access
      }
    )
    (ok true)
  )
)

;; Schedule Appointment
(define-public (schedule-appointment
  (pet-id uint)
  (veterinarian-id uint)
  (appointment-date uint)
  (appointment-type (string-ascii 32))
  (reason (string-ascii 256))
  (duration-minutes uint)
)
  (let (
    (appointment-id (var-get next-appointment-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    (asserts! (or 
      (is-pet-owner pet-id tx-sender)
      (has-veterinary-access pet-id tx-sender)
    ) ERR_ACCESS_DENIED)
    (asserts! (> appointment-date current-time) ERR_INVALID_DATE)
    (asserts! (is-valid-veterinarian veterinarian-id) ERR_VETERINARIAN_NOT_FOUND)
    
    (map-set Appointments
      { appointment-id: appointment-id }
      {
        pet-id: pet-id,
        veterinarian-id: veterinarian-id,
        appointment-date: appointment-date,
        appointment-type: appointment-type,
        status: "scheduled",
        reason: reason,
        duration-minutes: duration-minutes,
        cost: u0,
        notes: "",
        follow-up-required: false
      }
    )
    (var-set next-appointment-id (+ appointment-id u1))
    (ok appointment-id)
  )
)

;; Transfer Pet Ownership
(define-public (transfer-pet-ownership (pet-id uint) (new-owner principal))
  (let (
    (pet-data (unwrap! (map-get? PetRegistry { pet-id: pet-id }) ERR_PET_NOT_FOUND))
  )
    (asserts! (is-pet-owner pet-id tx-sender) ERR_UNAUTHORIZED)
    (map-set PetRegistry
      { pet-id: pet-id }
      (merge pet-data { owner: new-owner })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get Pet Information
(define-read-only (get-pet-info (pet-id uint))
  (map-get? PetRegistry { pet-id: pet-id })
)

;; Get Health Record
(define-read-only (get-health-record (record-id uint))
  (map-get? HealthRecords { record-id: record-id })
)

;; Get Vaccination Record
(define-read-only (get-vaccination-record (pet-id uint) (vaccine-type (string-ascii 64)))
  (map-get? VaccinationRecords { pet-id: pet-id, vaccine-type: vaccine-type })
)

;; Get Veterinarian Info
(define-read-only (get-veterinarian-info (vet-id uint))
  (map-get? Veterinarians { vet-id: vet-id })
)

;; Get Access Permissions
(define-read-only (get-access-permissions (pet-id uint) (granted-to principal))
  (map-get? AccessPermissions { pet-id: pet-id, granted-to: granted-to })
)

;; Get Appointment
(define-read-only (get-appointment (appointment-id uint))
  (map-get? Appointments { appointment-id: appointment-id })
)

;; Get Pet Count
(define-read-only (get-pet-count)
  (- (var-get next-pet-id) u1)
)

;; Get Veterinarian Count
(define-read-only (get-veterinarian-count)
  (- (var-get next-vet-id) u1)
)

;; Get Record Count
(define-read-only (get-record-count)
  (- (var-get next-record-id) u1)
)

;; Check Pet Ownership
(define-read-only (check-pet-ownership (pet-id uint) (caller principal))
  (is-pet-owner pet-id caller)
)


;; title: health-tracker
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

