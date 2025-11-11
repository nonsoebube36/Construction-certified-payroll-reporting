;; certified-payroll-manager
;; Manage certified payroll reporting, wage verification, and prevailing wage compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-project-not-found (err u102))
(define-constant err-report-not-found (err u103))
(define-constant err-worker-not-found (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-invalid-wage (err u107))
(define-constant err-contractor-not-registered (err u108))
(define-constant err-invalid-classification (err u109))
(define-constant err-report-already-submitted (err u110))

;; Data Variables
(define-data-var project-id-nonce uint u0)
(define-data-var report-id-nonce uint u0)
(define-data-var worker-entry-id-nonce uint u0)
(define-data-var violation-id-nonce uint u0)

;; Data Maps

;; Projects
(define-map projects
    { project-id: uint }
    {
        project-name: (string-utf8 200),
        awarding-agency: principal,
        prime-contractor: principal,
        project-location: (string-ascii 100),
        start-date: uint,
        end-date: (optional uint),
        prevailing-wage-determination: (string-ascii 50),
        status: (string-ascii 20)
    }
)

;; Registered contractors
(define-map contractors
    { contractor: principal }
    {
        company-name: (string-utf8 200),
        license-number: (string-ascii 50),
        contact-email: (string-ascii 100),
        registered-at: uint,
        active: bool
    }
)

;; Certified payroll reports
(define-map payroll-reports
    { report-id: uint }
    {
        project-id: uint,
        contractor: principal,
        week-ending: uint,
        submitted-at: uint,
        submitted-by: principal,
        status: (string-ascii 20),
        certified: bool,
        reviewer: (optional principal),
        review-notes: (optional (string-utf8 500))
    }
)

;; Worker entries in payroll reports
(define-map worker-entries
    { entry-id: uint }
    {
        report-id: uint,
        worker-name: (string-utf8 100),
        classification: (string-ascii 50),
        regular-hours: uint,
        overtime-hours: uint,
        hourly-rate: uint,
        overtime-rate: uint,
        fringe-benefits: uint,
        total-gross: uint
    }
)

;; Prevailing wage rates by classification
(define-map prevailing-wage-rates
    { project-id: uint, classification: (string-ascii 50) }
    {
        base-rate: uint,
        overtime-rate: uint,
        fringe-rate: uint,
        effective-date: uint
    }
)

;; Violations and corrections
(define-map violations
    { violation-id: uint }
    {
        report-id: uint,
        entry-id: uint,
        violation-type: (string-ascii 50),
        description: (string-utf8 500),
        identified-by: principal,
        identified-at: uint,
        status: (string-ascii 20),
        restitution-amount: uint,
        resolution-notes: (optional (string-utf8 500))
    }
)

;; Agency administrators
(define-map agency-admins
    { admin: principal }
    { authorized: bool }
)

;; Read-only functions

(define-read-only (get-project (project-id uint))
    (map-get? projects { project-id: project-id })
)

(define-read-only (get-contractor (contractor principal))
    (map-get? contractors { contractor: contractor })
)

(define-read-only (get-payroll-report (report-id uint))
    (map-get? payroll-reports { report-id: report-id })
)

(define-read-only (get-worker-entry (entry-id uint))
    (map-get? worker-entries { entry-id: entry-id })
)

(define-read-only (get-prevailing-wage-rate (project-id uint) (classification (string-ascii 50)))
    (map-get? prevailing-wage-rates { project-id: project-id, classification: classification })
)

(define-read-only (get-violation (violation-id uint))
    (map-get? violations { violation-id: violation-id })
)

(define-read-only (is-agency-admin (user principal))
    (default-to false (get authorized (map-get? agency-admins { admin: user })))
)

(define-read-only (is-contractor-registered (contractor principal))
    (is-some (map-get? contractors { contractor: contractor }))
)

(define-read-only (get-project-count)
    (var-get project-id-nonce)
)

(define-read-only (get-report-count)
    (var-get report-id-nonce)
)

(define-read-only (get-violation-count)
    (var-get violation-id-nonce)
)

(define-read-only (can-submit-report (project-id uint) (contractor principal))
    (let
        (
            (project-data (unwrap! (get-project project-id) false))
            (contractor-data (unwrap! (get-contractor contractor) false))
        )
        (and
            (get active contractor-data)
            (or
                (is-eq contractor (get prime-contractor project-data))
                (is-eq contractor (get awarding-agency project-data))
            )
        )
    )
)

;; Public functions

;; Add agency administrator
(define-public (add-agency-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? agency-admins { admin: new-admin })) err-already-exists)
        (map-set agency-admins { admin: new-admin } { authorized: true })
        (ok true)
    )
)

;; Register contractor
(define-public (register-contractor
    (company-name (string-utf8 200))
    (license-number (string-ascii 50))
    (contact-email (string-ascii 100)))
    (begin
        (asserts! (is-none (map-get? contractors { contractor: tx-sender })) err-already-exists)
        (map-set contractors
            { contractor: tx-sender }
            {
                company-name: company-name,
                license-number: license-number,
                contact-email: contact-email,
                registered-at: burn-block-height,
                active: true
            }
        )
        (ok true)
    )
)

;; Create new project
(define-public (create-project
    (project-name (string-utf8 200))
    (prime-contractor principal)
    (project-location (string-ascii 100))
    (start-date uint)
    (prevailing-wage-determination (string-ascii 50)))
    (let
        (
            (new-project-id (+ (var-get project-id-nonce) u1))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (asserts! (is-contractor-registered prime-contractor) err-contractor-not-registered)
        (map-set projects
            { project-id: new-project-id }
            {
                project-name: project-name,
                awarding-agency: tx-sender,
                prime-contractor: prime-contractor,
                project-location: project-location,
                start-date: start-date,
                end-date: none,
                prevailing-wage-determination: prevailing-wage-determination,
                status: "active"
            }
        )
        (var-set project-id-nonce new-project-id)
        (ok new-project-id)
    )
)

;; Set prevailing wage rate for classification
(define-public (set-prevailing-wage-rate
    (project-id uint)
    (classification (string-ascii 50))
    (base-rate uint)
    (overtime-rate uint)
    (fringe-rate uint))
    (let
        (
            (project-data (unwrap! (get-project project-id) err-project-not-found))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (asserts! (> base-rate u0) err-invalid-wage)
        (map-set prevailing-wage-rates
            { project-id: project-id, classification: classification }
            {
                base-rate: base-rate,
                overtime-rate: overtime-rate,
                fringe-rate: fringe-rate,
                effective-date: burn-block-height
            }
        )
        (ok true)
    )
)

;; Submit certified payroll report
(define-public (submit-payroll-report
    (project-id uint)
    (week-ending uint)
    (certified bool))
    (let
        (
            (new-report-id (+ (var-get report-id-nonce) u1))
            (project-data (unwrap! (get-project project-id) err-project-not-found))
        )
        (asserts! (can-submit-report project-id tx-sender) err-not-authorized)
        (map-set payroll-reports
            { report-id: new-report-id }
            {
                project-id: project-id,
                contractor: tx-sender,
                week-ending: week-ending,
                submitted-at: burn-block-height,
                submitted-by: tx-sender,
                status: "submitted",
                certified: certified,
                reviewer: none,
                review-notes: none
            }
        )
        (var-set report-id-nonce new-report-id)
        (ok new-report-id)
    )
)

;; Add worker entry to payroll report
(define-public (add-worker-entry
    (report-id uint)
    (worker-name (string-utf8 100))
    (classification (string-ascii 50))
    (regular-hours uint)
    (overtime-hours uint)
    (hourly-rate uint)
    (overtime-rate uint)
    (fringe-benefits uint))
    (let
        (
            (new-entry-id (+ (var-get worker-entry-id-nonce) u1))
            (report-data (unwrap! (get-payroll-report report-id) err-report-not-found))
            (total-gross (+ (* regular-hours hourly-rate) (+ (* overtime-hours overtime-rate) fringe-benefits)))
        )
        (asserts! (is-eq tx-sender (get contractor report-data)) err-not-authorized)
        (asserts! (is-eq (get status report-data) "submitted") err-invalid-status)
        (map-set worker-entries
            { entry-id: new-entry-id }
            {
                report-id: report-id,
                worker-name: worker-name,
                classification: classification,
                regular-hours: regular-hours,
                overtime-hours: overtime-hours,
                hourly-rate: hourly-rate,
                overtime-rate: overtime-rate,
                fringe-benefits: fringe-benefits,
                total-gross: total-gross
            }
        )
        (var-set worker-entry-id-nonce new-entry-id)
        (ok new-entry-id)
    )
)

;; Review payroll report
(define-public (review-payroll-report
    (report-id uint)
    (new-status (string-ascii 20))
    (review-notes (optional (string-utf8 500))))
    (let
        (
            (report-data (unwrap! (get-payroll-report report-id) err-report-not-found))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (asserts! (or (is-eq new-status "approved") (is-eq new-status "rejected") (is-eq new-status "under-review")) err-invalid-status)
        (map-set payroll-reports
            { report-id: report-id }
            (merge report-data {
                status: new-status,
                reviewer: (some tx-sender),
                review-notes: review-notes
            })
        )
        (ok true)
    )
)

;; Flag wage violation
(define-public (flag-violation
    (report-id uint)
    (entry-id uint)
    (violation-type (string-ascii 50))
    (description (string-utf8 500))
    (restitution-amount uint))
    (let
        (
            (new-violation-id (+ (var-get violation-id-nonce) u1))
            (report-data (unwrap! (get-payroll-report report-id) err-report-not-found))
            (entry-data (unwrap! (get-worker-entry entry-id) err-worker-not-found))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (asserts! (is-eq (get report-id entry-data) report-id) err-worker-not-found)
        (map-set violations
            { violation-id: new-violation-id }
            {
                report-id: report-id,
                entry-id: entry-id,
                violation-type: violation-type,
                description: description,
                identified-by: tx-sender,
                identified-at: burn-block-height,
                status: "open",
                restitution-amount: restitution-amount,
                resolution-notes: none
            }
        )
        (var-set violation-id-nonce new-violation-id)
        (ok new-violation-id)
    )
)

;; Resolve violation
(define-public (resolve-violation
    (violation-id uint)
    (resolution-notes (string-utf8 500)))
    (let
        (
            (violation-data (unwrap! (get-violation violation-id) err-report-not-found))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (map-set violations
            { violation-id: violation-id }
            (merge violation-data {
                status: "resolved",
                resolution-notes: (some resolution-notes)
            })
        )
        (ok true)
    )
)

;; Update project status
(define-public (update-project-status
    (project-id uint)
    (new-status (string-ascii 20))
    (end-date (optional uint)))
    (let
        (
            (project-data (unwrap! (get-project project-id) err-project-not-found))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (asserts! (or (is-eq new-status "active") (is-eq new-status "completed") (is-eq new-status "suspended")) err-invalid-status)
        (map-set projects
            { project-id: project-id }
            (merge project-data {
                status: new-status,
                end-date: end-date
            })
        )
        (ok true)
    )
)

;; Deactivate contractor
(define-public (deactivate-contractor (contractor principal))
    (let
        (
            (contractor-data (unwrap! (get-contractor contractor) err-contractor-not-registered))
        )
        (asserts! (is-agency-admin tx-sender) err-not-authorized)
        (map-set contractors
            { contractor: contractor }
            (merge contractor-data { active: false })
        )
        (ok true)
    )
)

;; Update report certification status
(define-public (update-certification-status (report-id uint) (certified bool))
    (let
        (
            (report-data (unwrap! (get-payroll-report report-id) err-report-not-found))
        )
        (asserts! (is-eq tx-sender (get contractor report-data)) err-not-authorized)
        (asserts! (is-eq (get status report-data) "submitted") err-invalid-status)
        (map-set payroll-reports
            { report-id: report-id }
            (merge report-data { certified: certified })
        )
        (ok true)
    )
)
