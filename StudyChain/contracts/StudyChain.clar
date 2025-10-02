;; StudyChain - Decentralized Learning Platform with Token Rewards
;; Complete courses, earn credentials, and get rewarded for learning

(define-constant owner tx-sender)
(define-constant err-owner-required (err u300))
(define-constant err-missing (err u301))
(define-constant err-duplicate (err u302))
(define-constant err-bad-input (err u303))

(define-constant token-title "StudyChain Credit")
(define-constant token-ticker "SCC")
(define-constant supply-cap u75000000000)

(define-constant quiz-points u2000000)
(define-constant assignment-points u5000000)
(define-constant project-points u8000000)
(define-constant exam-points u10000000)

(define-data-var total-tokens uint u0)
(define-data-var session-id uint u1)
(define-data-var course-id uint u1)

(define-map token-holdings principal uint)

(define-map learners
  principal
  {
    display-name: (string-ascii 28),
    sessions-done: uint,
    knowledge-points: uint,
    scholar-level: uint,
    study-streak: uint,
    enrolled-at: uint
  }
)

(define-map study-sessions
  uint
  {
    learner: principal,
    session-type: (string-ascii 14),
    topic: (string-ascii 96),
    points-earned: uint,
    time-spent: uint,
    submitted-at: uint,
    approved: bool
  }
)

(define-map learning-courses
  uint
  {
    instructor: principal,
    course-title: (string-ascii 52),
    target-points: uint,
    weeks-duration: uint,
    enrollments: uint,
    bonus-pool: uint,
    available: bool
  }
)

(define-map course-enrollments
  { course-id: uint, learner: principal }
  {
    points-accumulated: uint,
    graduated: bool
  }
)

(define-read-only (get-token-name)
  (ok token-title)
)

(define-read-only (get-token-ticker)
  (ok token-ticker)
)

(define-read-only (balance-of (account principal))
  (ok (default-to u0 (map-get? token-holdings account)))
)

(define-private (mint-tokens (receiver principal) (quantity uint))
  (let (
    (existing (default-to u0 (map-get? token-holdings receiver)))
    (updated-balance (+ existing quantity))
    (updated-supply (+ (var-get total-tokens) quantity))
  )
    (asserts! (<= updated-supply supply-cap) err-bad-input)
    (map-set token-holdings receiver updated-balance)
    (var-set total-tokens updated-supply)
    (ok quantity)
  )
)

(define-public (submit-study-session (type (string-ascii 14)) (topic (string-ascii 96)) (minutes uint))
  (let (
    (session-num (var-get session-id))
    (learner-profile (default-to 
      {display-name: "", sessions-done: u0, knowledge-points: u0, scholar-level: u1, study-streak: u0, enrolled-at: block-height}
      (map-get? learners tx-sender)))
  )
    (asserts! (> minutes u0) err-bad-input)
    (asserts! (> (len topic) u0) err-bad-input)
    
    (let (
      (points (if (is-eq type "quiz") quiz-points
              (if (is-eq type "assignment") assignment-points
              (if (is-eq type "project") project-points
              exam-points))))
    )
      (map-set study-sessions session-num {
        learner: tx-sender,
        session-type: type,
        topic: topic,
        points-earned: points,
        time-spent: minutes,
        submitted-at: block-height,
        approved: false
      })
      
      (map-set learners tx-sender
        (merge learner-profile {
          sessions-done: (+ (get sessions-done learner-profile) u1),
          knowledge-points: (+ (get knowledge-points learner-profile) points)
        })
      )
      
      (try! (mint-tokens tx-sender points))
      (var-set session-id (+ session-num u1))
      (ok session-num)
    )
  )
)

(define-public (create-course (title (string-ascii 52)) (target uint) (weeks uint))
  (let (
    (new-course-id (var-get course-id))
  )
    (asserts! (> target u0) err-bad-input)
    (asserts! (and (> weeks u0) (<= weeks u52)) err-bad-input)
    
    (map-set learning-courses new-course-id {
      instructor: tx-sender,
      course-title: title,
      target-points: target,
      weeks-duration: weeks,
      enrollments: u0,
      bonus-pool: u0,
      available: true
    })
    
    (var-set course-id (+ new-course-id u1))
    (ok new-course-id)
  )
)

(define-public (enroll-in-course (course-num uint))
  (let (
    (course-data (unwrap! (map-get? learning-courses course-num) err-missing))
  )
    (asserts! (get available course-data) err-bad-input)
    (asserts! (is-none (map-get? course-enrollments {course-id: course-num, learner: tx-sender})) err-duplicate)
    
    (map-set course-enrollments {course-id: course-num, learner: tx-sender} {
      points-accumulated: u0,
      graduated: false
    })
    
    (map-set learning-courses course-num
      (merge course-data {enrollments: (+ (get enrollments course-data) u1)})
    )
    (ok true)
  )
)

(define-public (update-learner-name (name (string-ascii 28)))
  (let (
    (profile (default-to 
      {display-name: "", sessions-done: u0, knowledge-points: u0, scholar-level: u1, study-streak: u0, enrolled-at: block-height}
      (map-get? learners tx-sender)))
  )
    (asserts! (> (len name) u0) err-bad-input)
    (map-set learners tx-sender (merge profile {display-name: name}))
    (ok true)
  )
)

(define-read-only (get-learner-profile (student principal))
  (map-get? learners student)
)

(define-read-only (get-study-session (session-num uint))
  (map-get? study-sessions session-num)
)

(define-read-only (get-course-info (course-num uint))
  (map-get? learning-courses course-num)
)

(define-read-only (get-enrollment-status (course-num uint) (student principal))
  (map-get? course-enrollments {course-id: course-num, learner: student})
)

(define-public (approve-session (session-num uint))
  (let (
    (session-data (unwrap! (map-get? study-sessions session-num) err-missing))
  )
    (asserts! (is-eq tx-sender owner) err-owner-required)
    (map-set study-sessions session-num (merge session-data {approved: true}))
    (ok true)
  )
)