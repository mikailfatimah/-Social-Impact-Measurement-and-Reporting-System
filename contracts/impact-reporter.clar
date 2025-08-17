;; Impact Reporting and Metrics Contract
;; Generates standardized reports and calculates aggregate metrics

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-INVALID-INPUT (err u301))
(define-constant ERR-REPORT-NOT-FOUND (err u302))
(define-constant ERR-INVALID-DATE-RANGE (err u303))
(define-constant ERR-NO-DATA-AVAILABLE (err u304))
(define-constant ERR-REPORT-ALREADY-EXISTS (err u305))
(define-constant ERR-INVALID-REPORT-TYPE (err u306))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Report type constants
(define-constant REPORT-QUARTERLY "quarterly")
(define-constant REPORT-ANNUAL "annual")
(define-constant REPORT-CUSTOM "custom")
(define-constant REPORT-MILESTONE "milestone")
(define-constant REPORT-IMPACT-SUMMARY "impact-summary")

;; Data structures
(define-map reports
  { report-id: uint }
  {
    program-id: uint,
    report-type: (string-ascii 20),
    title: (string-ascii 100),
    description: (string-ascii 300),
    start-period: uint,
    end-period: uint,
    generated-by: principal,
    generated-at: uint,
    status: (string-ascii 20),
    total-beneficiaries: uint,
    total-outcomes: uint,
    completion-rate: uint,
    budget-utilization: uint,
    impact-score: uint
  }
)

(define-map report-metrics
  { report-id: uint, metric-type: (string-ascii 50) }
  {
    metric-name: (string-ascii 100),
    current-value: uint,
    target-value: uint,
    previous-value: uint,
    percentage-change: int,
    measurement-unit: (string-ascii 20),
    trend: (string-ascii 10),
    category: (string-ascii 30)
  }
)

(define-map report-outcomes
  { report-id: uint, outcome-index: uint }
  {
    outcome-type: (string-ascii 50),
    total-count: uint,
    success-count: uint,
    success-rate: uint,
    average-value: uint,
    beneficiary-count: uint,
    cost-per-outcome: uint
  }
)

(define-map stakeholder-access
  { report-id: uint, stakeholder: principal }
  {
    access-level: (string-ascii 20),
    granted-by: principal,
    granted-at: uint,
    expires-at: (optional uint)
  }
)

(define-map report-templates
  { template-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    report-type: (string-ascii 20),
    required-metrics: (list 10 (string-ascii 50)),
    format-settings: (string-ascii 200),
    created-by: principal,
    is-public: bool
  }
)

(define-map aggregate-metrics
  { metric-key: (string-ascii 100) }
  {
    total-value: uint,
    count: uint,
    average: uint,
    last-updated: uint,
    trend-direction: (string-ascii 10)
  }
)

;; Global counters
(define-data-var next-report-id uint u1)
(define-data-var next-template-id uint u1)
(define-data-var total-reports uint u0)
(define-data-var total-templates uint u0)

;; Report generation functions
(define-public (generate-report
  (program-id uint)
  (report-type (string-ascii 20))
  (title (string-ascii 100))
  (start-period uint)
  (end-period uint)
  (description (string-ascii 300))
)
  (let ((report-id (var-get next-report-id)))
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-report-type report-type) ERR-INVALID-REPORT-TYPE)
    (asserts! (> end-period start-period) ERR-INVALID-DATE-RANGE)
    (asserts! (<= start-period block-height) ERR-INVALID-INPUT)

    ;; Calculate report metrics
    (let (
      (total-beneficiaries (calculate-total-beneficiaries program-id start-period end-period))
      (total-outcomes (calculate-total-outcomes program-id start-period end-period))
      (completion-rate (calculate-completion-rate program-id start-period end-period))
      (budget-utilization (calculate-budget-utilization program-id))
      (impact-score (calculate-impact-score program-id start-period end-period))
    )
      ;; Create report
      (map-set reports
        { report-id: report-id }
        {
          program-id: program-id,
          report-type: report-type,
          title: title,
          description: description,
          start-period: start-period,
          end-period: end-period,
          generated-by: tx-sender,
          generated-at: block-height,
          status: "draft",
          total-beneficiaries: total-beneficiaries,
          total-outcomes: total-outcomes,
          completion-rate: completion-rate,
          budget-utilization: budget-utilization,
          impact-score: impact-score
        }
      )

      ;; Generate detailed metrics
      (generate-report-metrics report-id program-id start-period end-period)

      ;; Update counters
      (var-set next-report-id (+ report-id u1))
      (var-set total-reports (+ (var-get total-reports) u1))

      (ok report-id)
    )
  )
)

(define-public (finalize-report (report-id uint))
  (let ((report (unwrap! (map-get? reports { report-id: report-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get generated-by report)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status report) "draft") ERR-INVALID-INPUT)

    (map-set reports
      { report-id: report-id }
      (merge report { status: "finalized" })
    )

    (ok true)
  )
)

(define-public (publish-report (report-id uint))
  (let ((report (unwrap! (map-get? reports { report-id: report-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get generated-by report)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status report) "finalized") ERR-INVALID-INPUT)

    (map-set reports
      { report-id: report-id }
      (merge report { status: "published" })
    )

    (ok true)
  )
)

;; Metrics calculation functions
(define-private (calculate-total-beneficiaries (program-id uint) (start-period uint) (end-period uint))
  ;; Simplified calculation - in practice, this would aggregate from outcome data
  u150
)

(define-private (calculate-total-outcomes (program-id uint) (start-period uint) (end-period uint))
  ;; Simplified calculation - in practice, this would count outcomes in the period
  u25
)

(define-private (calculate-completion-rate (program-id uint) (start-period uint) (end-period uint))
  ;; Simplified calculation - returns 85% completion rate
  u85
)

(define-private (calculate-budget-utilization (program-id uint))
  ;; Simplified calculation - returns 75% budget utilization
  u75
)

(define-private (calculate-impact-score (program-id uint) (start-period uint) (end-period uint))
  ;; Simplified calculation - composite score out of 100
  u82
)

(define-private (generate-report-metrics (report-id uint) (program-id uint) (start-period uint) (end-period uint))
  ;; Generate key metrics for the report
  (begin
    ;; Education completion metric
    (map-set report-metrics
      { report-id: report-id, metric-type: "education-completion" }
      {
        metric-name: "Education Program Completion Rate",
        current-value: u85,
        target-value: u90,
        previous-value: u80,
        percentage-change: 6,
        measurement-unit: "percentage",
        trend: "up",
        category: "education"
      }
    )

    ;; Job placement metric
    (map-set report-metrics
      { report-id: report-id, metric-type: "job-placement" }
      {
        metric-name: "Job Placement Rate",
        current-value: u72,
        target-value: u75,
        previous-value: u68,
        percentage-change: 6,
        measurement-unit: "percentage",
        trend: "up",
        category: "employment"
      }
    )

    ;; Cost effectiveness metric
    (map-set report-metrics
      { report-id: report-id, metric-type: "cost-effectiveness" }
      {
        metric-name: "Cost per Beneficiary",
        current-value: u1200,
        target-value: u1000,
        previous-value: u1300,
        percentage-change: -8,
        measurement-unit: "dollars",
        trend: "down",
        category: "efficiency"
      }
    )

    true
  )
)

;; Stakeholder access management
(define-public (grant-report-access
  (report-id uint)
  (stakeholder principal)
  (access-level (string-ascii 20))
  (expires-at (optional uint))
)
  (let ((report (unwrap! (map-get? reports { report-id: report-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get generated-by report)) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-access-level access-level) ERR-INVALID-INPUT)

    (map-set stakeholder-access
      { report-id: report-id, stakeholder: stakeholder }
      {
        access-level: access-level,
        granted-by: tx-sender,
        granted-at: block-height,
        expires-at: expires-at
      }
    )

    (ok true)
  )
)

(define-public (revoke-report-access (report-id uint) (stakeholder principal))
  (let ((report (unwrap! (map-get? reports { report-id: report-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get generated-by report)) ERR-NOT-AUTHORIZED)

    (map-delete stakeholder-access { report-id: report-id, stakeholder: stakeholder })
    (ok true)
  )
)

;; Template management
(define-public (create-report-template
  (name (string-ascii 100))
  (description (string-ascii 300))
  (report-type (string-ascii 20))
  (required-metrics (list 10 (string-ascii 50)))
  (format-settings (string-ascii 200))
  (is-public bool)
)
  (let ((template-id (var-get next-template-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-report-type report-type) ERR-INVALID-REPORT-TYPE)

    (map-set report-templates
      { template-id: template-id }
      {
        name: name,
        description: description,
        report-type: report-type,
        required-metrics: required-metrics,
        format-settings: format-settings,
        created-by: tx-sender,
        is-public: is-public
      }
    )

    (var-set next-template-id (+ template-id u1))
    (var-set total-templates (+ (var-get total-templates) u1))

    (ok template-id)
  )
)

;; Aggregate metrics functions
(define-public (update-aggregate-metric
  (metric-key (string-ascii 100))
  (value uint)
)
  (let ((current-metric (default-to
    { total-value: u0, count: u0, average: u0, last-updated: u0, trend-direction: "stable" }
    (map-get? aggregate-metrics { metric-key: metric-key })
  )))
    (let (
      (new-total (+ (get total-value current-metric) value))
      (new-count (+ (get count current-metric) u1))
      (new-average (/ new-total new-count))
      (trend (calculate-trend (get average current-metric) new-average))
    )
      (map-set aggregate-metrics
        { metric-key: metric-key }
        {
          total-value: new-total,
          count: new-count,
          average: new-average,
          last-updated: block-height,
          trend-direction: trend
        }
      )
    )

    (ok true)
  )
)

;; Comparison and benchmarking
(define-public (generate-comparison-report
  (program-ids (list 5 uint))
  (metric-types (list 5 (string-ascii 50)))
  (comparison-period uint)
)
  (let ((report-id (var-get next-report-id)))
    ;; Validate inputs
    (asserts! (> (len program-ids) u1) ERR-INVALID-INPUT)
    (asserts! (> (len metric-types) u0) ERR-INVALID-INPUT)

    ;; Create comparison report
    (map-set reports
      { report-id: report-id }
      {
        program-id: u0, ;; Special value for comparison reports
        report-type: "comparison",
        title: "Program Comparison Report",
        description: "Comparative analysis of multiple programs",
        start-period: (- block-height comparison-period),
        end-period: block-height,
        generated-by: tx-sender,
        generated-at: block-height,
        status: "draft",
        total-beneficiaries: u0,
        total-outcomes: u0,
        completion-rate: u0,
        budget-utilization: u0,
        impact-score: u0
      }
    )

    (var-set next-report-id (+ report-id u1))
    (var-set total-reports (+ (var-get total-reports) u1))

    (ok report-id)
  )
)

;; Helper functions
(define-private (is-valid-report-type (report-type (string-ascii 20)))
  (or
    (is-eq report-type REPORT-QUARTERLY)
    (is-eq report-type REPORT-ANNUAL)
    (is-eq report-type REPORT-CUSTOM)
    (is-eq report-type REPORT-MILESTONE)
    (is-eq report-type REPORT-IMPACT-SUMMARY)
    (is-eq report-type "comparison")
  )
)

(define-private (is-valid-access-level (access-level (string-ascii 20)))
  (or
    (is-eq access-level "read-only")
    (is-eq access-level "full-access")
    (is-eq access-level "summary-only")
    (is-eq access-level "metrics-only")
  )
)

(define-private (calculate-trend (previous-value uint) (current-value uint))
  (if (> current-value previous-value)
    "up"
    (if (< current-value previous-value)
      "down"
      "stable"
    )
  )
)

(define-private (has-report-access (report-id uint) (user principal))
  (let ((access-info (map-get? stakeholder-access { report-id: report-id, stakeholder: user })))
    (match access-info
      access-data (match (get expires-at access-data)
        expiry-date (<= block-height expiry-date)
        true ;; No expiry date
      )
      false
    )
  )
)

;; Query functions
(define-read-only (get-report (report-id uint))
  (map-get? reports { report-id: report-id })
)

(define-read-only (get-report-metric (report-id uint) (metric-type (string-ascii 50)))
  (map-get? report-metrics { report-id: report-id, metric-type: metric-type })
)

(define-read-only (get-report-outcome (report-id uint) (outcome-index uint))
  (map-get? report-outcomes { report-id: report-id, outcome-index: outcome-index })
)

(define-read-only (get-stakeholder-access (report-id uint) (stakeholder principal))
  (map-get? stakeholder-access { report-id: report-id, stakeholder: stakeholder })
)

(define-read-only (get-report-template (template-id uint))
  (map-get? report-templates { template-id: template-id })
)

(define-read-only (get-aggregate-metric (metric-key (string-ascii 100)))
  (map-get? aggregate-metrics { metric-key: metric-key })
)

(define-read-only (get-total-reports)
  (var-get total-reports)
)

(define-read-only (get-total-templates)
  (var-get total-templates)
)

;; Export and visualization functions
(define-public (export-report-data (report-id uint) (format (string-ascii 10)))
  (let ((report (unwrap! (map-get? reports { report-id: report-id }) ERR-REPORT-NOT-FOUND)))
    (asserts! (or
      (is-eq tx-sender (get generated-by report))
      (has-report-access report-id tx-sender)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status report) "published") ERR-INVALID-INPUT)

    ;; In practice, this would generate export data in the requested format
    (ok true)
  )
)

(define-public (schedule-automated-report
  (program-id uint)
  (report-type (string-ascii 20))
  (frequency uint)
  (recipients (list 5 principal))
)
  (begin
    ;; Validate inputs
    (asserts! (is-valid-report-type report-type) ERR-INVALID-REPORT-TYPE)
    (asserts! (> frequency u0) ERR-INVALID-INPUT)

    ;; In practice, this would set up automated report generation
    ;; For now, we just return success
    (ok true)
  )
)

;; Analytics and insights
(define-read-only (get-program-performance-summary (program-id uint))
  {
    total-reports: u5,
    latest-impact-score: u82,
    trend: "improving",
    benchmark-comparison: "above-average",
    key-achievements: (list "85% completion rate" "Cost reduction achieved"),
    areas-for-improvement: (list "Job placement rate" "Stakeholder engagement")
  }
)

(define-read-only (get-sector-benchmarks (sector (string-ascii 50)))
  {
    average-completion-rate: u78,
    average-cost-per-beneficiary: u1150,
    top-performers-count: u12,
    total-programs: u45,
    sector-trend: "stable"
  }
)
