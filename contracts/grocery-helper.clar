;; Basic Elderly Grocery Helper Contract
;; Connects seniors with volunteers for shopping assistance

(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-request-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-already-assigned (err u103))

(define-map shopping-requests
  uint
  {
    senior: principal,
    description: (string-utf8 500),
    shopping-list: (string-utf8 1000),
    volunteer: (optional principal),
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  })

(define-map user-profiles
  principal
  {
    name: (string-utf8 100),
    phone: (string-utf8 20),
    address: (string-utf8 200),
    user-type: (string-ascii 10)
  })

(define-data-var next-request-id uint u1)

(define-public (register-user (name (string-utf8 100)) (phone (string-utf8 20)) (address (string-utf8 200)) (user-type (string-ascii 10)))
  (begin
    (map-set user-profiles tx-sender {
      name: name,
      phone: phone,
      address: address,
      user-type: user-type
    })
    (ok true)))

(define-public (create-shopping-request (description (string-utf8 500)) (shopping-list (string-utf8 1000)))
  (let ((request-id (var-get next-request-id)))
    (map-set shopping-requests request-id {
      senior: tx-sender,
      description: description,
      shopping-list: shopping-list,
      volunteer: none,
      status: "open",
      created-at: stacks-block-height,
      completed-at: none
    })
    (var-set next-request-id (+ request-id u1))
    (ok request-id)))

(define-public (assign-volunteer (request-id uint))
  (let ((request (unwrap! (map-get? shopping-requests request-id) err-request-not-found)))
    (asserts! (is-eq (get status request) "open") err-invalid-status)
    (asserts! (is-none (get volunteer request)) err-already-assigned)
    (map-set shopping-requests request-id (merge request {
      volunteer: (some tx-sender),
      status: "assigned"
    }))
    (ok true)))

(define-public (confirm-delivery (request-id uint))
  (let ((request (unwrap! (map-get? shopping-requests request-id) err-request-not-found)))
    (asserts! (is-eq (some tx-sender) (get volunteer request)) err-not-authorized)
    (asserts! (is-eq (get status request) "assigned") err-invalid-status)
    (map-set shopping-requests request-id (merge request {
      status: "completed",
      completed-at: (some stacks-block-height)
    }))
    (ok true)))

(define-read-only (get-request (request-id uint))
  (map-get? shopping-requests request-id))

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user))

(define-read-only (get-next-request-id)
  (var-get next-request-id))
