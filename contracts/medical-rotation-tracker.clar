;; Medical Rotation Tracker Smart Contract
;; Manages medical student rotations, supervisor assignments, and performance evaluations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-rotation-not-active (err u106))
(define-constant err-already-completed (err u107))
(define-constant err-not-supervisor (err u108))
(define-constant err-invalid-score (err u109))
(define-constant err-evaluation-exists (err u110))

;; Data Variables
(define-data-var rotation-id-nonce uint u0)
(define-data-var evaluation-id-nonce uint u0)
(define-data-var contract-initialized bool false)

;; Data Maps

;; Student Records
(define-map students
  principal
  {
    full-name: (string-ascii 100),
    medical-school: (string-ascii 100),
    program-year: uint,
    total-rotations: uint,
    completed-rotations: uint,
    average-score: uint,
    is-active: bool,
    registration-block: uint
  }
)

;; Supervisor Records
(define-map supervisors
  principal
  {
    full-name: (string-ascii 100),
    credentials: (string-ascii 100),
    specialty: (string-ascii 50),
    years-experience: uint,
    total-students-supervised: uint,
    is-active: bool,
    registration-block: uint
  }
)

;; Rotation Records
(define-map rotations
  uint
  {
    student: principal,
    department: (string-ascii 50),
    supervisor: (optional principal),
    start-date: uint,
    end-date: uint,
    required-hours: uint,
    completed-hours: uint,
    status: (string-ascii 20),
    created-block: uint,
    started-block: (optional uint),
    completed-block: (optional uint)
  }
)

;; Evaluation Records
(define-map evaluations
  uint
  {
    rotation-id: uint,
    evaluator: principal,
    clinical-skills-score: uint,
    medical-knowledge-score: uint,
    professionalism-score: uint,
    communication-score: uint,
    overall-score: uint,
    feedback: (string-ascii 500),
    recommendations: (string-ascii 300),
    submission-block: uint,
    is-final: bool
  }
)

;; Student Rotation Tracking
(define-map student-rotation-list
  { student: principal, index: uint }
  { rotation-id: uint }
)

;; Supervisor Rotation Tracking
(define-map supervisor-rotation-list
  { supervisor: principal, index: uint }
  { rotation-id: uint }
)

;; Rotation to Evaluation Mapping
(define-map rotation-evaluation-map
  uint
  uint
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-registered-student (student principal))
  (is-some (map-get? students student))
)

(define-private (is-registered-supervisor (supervisor principal))
  (is-some (map-get? supervisors supervisor))
)

(define-private (is-active-student (student principal))
  (match (map-get? students student)
    student-data (get is-active student-data)
    false
  )
)

(define-private (is-active-supervisor (supervisor principal))
  (match (map-get? supervisors supervisor)
    supervisor-data (get is-active supervisor-data)
    false
  )
)

(define-private (calculate-overall-score (clinical uint) (knowledge uint) (professional uint) (communication uint))
  (/ (+ clinical knowledge professional communication) u4)
)

(define-private (validate-score (score uint))
  (and (>= score u0) (<= score u100))
)

(define-private (update-student-stats (student principal) (score uint))
  (match (map-get? students student)
    student-data
      (let
        (
          (current-completed (get completed-rotations student-data))
          (current-avg (get average-score student-data))
          (new-completed (+ current-completed u1))
          (new-avg (/ (+ (* current-avg current-completed) score) new-completed))
        )
        (map-set students student
          (merge student-data {
            completed-rotations: new-completed,
            average-score: new-avg
          })
        )
        true
      )
    false
  )
)

;; Public Functions

;; Initialize Contract
(define-public (initialize-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (var-get contract-initialized)) err-already-exists)
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Register Student
(define-public (register-student 
    (student principal) 
    (full-name (string-ascii 100)) 
    (medical-school (string-ascii 100)) 
    (program-year uint)
  )
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (is-registered-student student)) err-already-exists)
    (asserts! (> (len full-name) u0) err-invalid-input)
    (asserts! (> (len medical-school) u0) err-invalid-input)
    (asserts! (and (>= program-year u1) (<= program-year u7)) err-invalid-input)
    (ok (map-set students student {
      full-name: full-name,
      medical-school: medical-school,
      program-year: program-year,
      total-rotations: u0,
      completed-rotations: u0,
      average-score: u0,
      is-active: true,
      registration-block: stacks-block-height
    }))
  )
)

;; Register Supervisor
(define-public (register-supervisor
    (supervisor principal)
    (full-name (string-ascii 100))
    (credentials (string-ascii 100))
    (specialty (string-ascii 50))
    (years-experience uint)
  )
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (is-registered-supervisor supervisor)) err-already-exists)
    (asserts! (> (len full-name) u0) err-invalid-input)
    (asserts! (> (len credentials) u0) err-invalid-input)
    (asserts! (> (len specialty) u0) err-invalid-input)
    (ok (map-set supervisors supervisor {
      full-name: full-name,
      credentials: credentials,
      specialty: specialty,
      years-experience: years-experience,
      total-students-supervised: u0,
      is-active: true,
      registration-block: stacks-block-height
    }))
  )
)

;; Update Student Status
(define-public (update-student-status (student principal) (is-active bool))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-registered-student student) err-not-found)
    (match (map-get? students student)
      student-data
        (ok (map-set students student
          (merge student-data { is-active: is-active })
        ))
      err-not-found
    )
  )
)

;; Update Supervisor Status
(define-public (update-supervisor-status (supervisor principal) (is-active bool))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-registered-supervisor supervisor) err-not-found)
    (match (map-get? supervisors supervisor)
      supervisor-data
        (ok (map-set supervisors supervisor
          (merge supervisor-data { is-active: is-active })
        ))
      err-not-found
    )
  )
)

;; Create Rotation
(define-public (create-rotation
    (student principal)
    (department (string-ascii 50))
    (start-date uint)
    (end-date uint)
    (required-hours uint)
  )
  (let
    (
      (new-rotation-id (+ (var-get rotation-id-nonce) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-active-student student) err-not-found)
    (asserts! (> (len department) u0) err-invalid-input)
    (asserts! (> end-date start-date) err-invalid-input)
    (asserts! (> required-hours u0) err-invalid-input)
    (map-set rotations new-rotation-id {
      student: student,
      department: department,
      supervisor: none,
      start-date: start-date,
      end-date: end-date,
      required-hours: required-hours,
      completed-hours: u0,
      status: "scheduled",
      created-block: stacks-block-height,
      started-block: none,
      completed-block: none
    })
    (match (map-get? students student)
      student-data
        (begin
          (map-set students student
            (merge student-data {
              total-rotations: (+ (get total-rotations student-data) u1)
            })
          )
          (map-set student-rotation-list
            { student: student, index: (get total-rotations student-data) }
            { rotation-id: new-rotation-id }
          )
          (var-set rotation-id-nonce new-rotation-id)
          (ok new-rotation-id)
        )
      err-not-found
    )
  )
)

;; Assign Supervisor to Rotation
(define-public (assign-supervisor (rotation-id uint) (supervisor principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-active-supervisor supervisor) err-not-found)
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (or (is-eq (get status rotation-data) "scheduled") 
                       (is-eq (get status rotation-data) "active")) 
                   err-invalid-status)
          (map-set rotations rotation-id
            (merge rotation-data { supervisor: (some supervisor) })
          )
          (match (map-get? supervisors supervisor)
            supervisor-data
              (begin
                (map-set supervisors supervisor
                  (merge supervisor-data {
                    total-students-supervised: (+ (get total-students-supervised supervisor-data) u1)
                  })
                )
                (map-set supervisor-rotation-list
                  { supervisor: supervisor, index: (get total-students-supervised supervisor-data) }
                  { rotation-id: rotation-id }
                )
                (ok true)
              )
            err-not-found
          )
        )
      err-not-found
    )
  )
)

;; Start Rotation
(define-public (start-rotation (rotation-id uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (is-eq (get status rotation-data) "scheduled") err-invalid-status)
          (asserts! (is-some (get supervisor rotation-data)) err-not-found)
          (ok (map-set rotations rotation-id
            (merge rotation-data {
              status: "active",
              started-block: (some stacks-block-height)
            })
          ))
        )
      err-not-found
    )
  )
)

;; Update Rotation Hours
(define-public (update-rotation-hours (rotation-id uint) (hours uint))
  (begin
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (is-eq (get status rotation-data) "active") err-rotation-not-active)
          (asserts! (or (is-eq tx-sender contract-owner)
                       (is-eq (some tx-sender) (get supervisor rotation-data)))
                   err-unauthorized)
          (ok (map-set rotations rotation-id
            (merge rotation-data { completed-hours: hours })
          ))
        )
      err-not-found
    )
  )
)

;; Submit Evaluation
(define-public (submit-evaluation
    (rotation-id uint)
    (clinical-skills uint)
    (medical-knowledge uint)
    (professionalism uint)
    (communication uint)
    (feedback (string-ascii 500))
    (recommendations (string-ascii 300))
  )
  (let
    (
      (new-eval-id (+ (var-get evaluation-id-nonce) u1))
      (overall (calculate-overall-score clinical-skills medical-knowledge professionalism communication))
    )
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (is-eq (get status rotation-data) "active") err-rotation-not-active)
          (asserts! (is-eq (some tx-sender) (get supervisor rotation-data)) err-not-supervisor)
          (asserts! (is-none (map-get? rotation-evaluation-map rotation-id)) err-evaluation-exists)
          (asserts! (validate-score clinical-skills) err-invalid-score)
          (asserts! (validate-score medical-knowledge) err-invalid-score)
          (asserts! (validate-score professionalism) err-invalid-score)
          (asserts! (validate-score communication) err-invalid-score)
          (map-set evaluations new-eval-id {
            rotation-id: rotation-id,
            evaluator: tx-sender,
            clinical-skills-score: clinical-skills,
            medical-knowledge-score: medical-knowledge,
            professionalism-score: professionalism,
            communication-score: communication,
            overall-score: overall,
            feedback: feedback,
            recommendations: recommendations,
            submission-block: stacks-block-height,
            is-final: false
          })
          (map-set rotation-evaluation-map rotation-id new-eval-id)
          (var-set evaluation-id-nonce new-eval-id)
          (ok new-eval-id)
        )
      err-not-found
    )
  )
)

;; Finalize Evaluation
(define-public (finalize-evaluation (evaluation-id uint))
  (begin
    (match (map-get? evaluations evaluation-id)
      eval-data
        (begin
          (asserts! (is-eq tx-sender (get evaluator eval-data)) err-unauthorized)
          (asserts! (not (get is-final eval-data)) err-already-completed)
          (ok (map-set evaluations evaluation-id
            (merge eval-data { is-final: true })
          ))
        )
      err-not-found
    )
  )
)

;; Complete Rotation
(define-public (complete-rotation (rotation-id uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (is-eq (get status rotation-data) "active") err-invalid-status)
          (asserts! (>= (get completed-hours rotation-data) (get required-hours rotation-data)) err-invalid-input)
          (match (map-get? rotation-evaluation-map rotation-id)
            eval-id
              (match (map-get? evaluations eval-id)
                eval-data
                  (begin
                    (update-student-stats (get student rotation-data) (get overall-score eval-data))
                    (ok (map-set rotations rotation-id
                      (merge rotation-data {
                        status: "completed",
                        completed-block: (some stacks-block-height)
                      })
                    ))
                  )
                err-not-found
              )
            err-not-found
          )
        )
      err-not-found
    )
  )
)

;; Cancel Rotation
(define-public (cancel-rotation (rotation-id uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? rotations rotation-id)
      rotation-data
        (begin
          (asserts! (or (is-eq (get status rotation-data) "scheduled")
                       (is-eq (get status rotation-data) "active"))
                   err-invalid-status)
          (ok (map-set rotations rotation-id
            (merge rotation-data { status: "cancelled" })
          ))
        )
      err-not-found
    )
  )
)

;; Read-only Functions

(define-read-only (get-student (student principal))
  (ok (map-get? students student))
)

(define-read-only (get-supervisor (supervisor principal))
  (ok (map-get? supervisors supervisor))
)

(define-read-only (get-rotation (rotation-id uint))
  (ok (map-get? rotations rotation-id))
)

(define-read-only (get-evaluation (evaluation-id uint))
  (ok (map-get? evaluations evaluation-id))
)

(define-read-only (get-rotation-evaluation (rotation-id uint))
  (match (map-get? rotation-evaluation-map rotation-id)
    eval-id (ok (map-get? evaluations eval-id))
    (ok none)
  )
)

(define-read-only (get-student-rotation (student principal) (index uint))
  (match (map-get? student-rotation-list { student: student, index: index })
    rotation-ref (ok (map-get? rotations (get rotation-id rotation-ref)))
    (ok none)
  )
)

(define-read-only (get-supervisor-rotation (supervisor principal) (index uint))
  (match (map-get? supervisor-rotation-list { supervisor: supervisor, index: index })
    rotation-ref (ok (map-get? rotations (get rotation-id rotation-ref)))
    (ok none)
  )
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

(define-read-only (get-rotation-count)
  (ok (var-get rotation-id-nonce))
)

(define-read-only (get-evaluation-count)
  (ok (var-get evaluation-id-nonce))
)

(define-read-only (is-rotation-complete (rotation-id uint))
  (match (map-get? rotations rotation-id)
    rotation-data (ok (is-eq (get status rotation-data) "completed"))
    err-not-found
  )
)

;; title: medical-rotation-tracker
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

