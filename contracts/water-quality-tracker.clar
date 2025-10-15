;; Water Quality Tracker Contract
;; Monitor water quality using distributed sensors, detect contamination events,
;; track pollution sources, verify safety standards, and generate real-time quality reports

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u500))
(define-constant ERR_NOT_FOUND (err u501))
(define-constant ERR_ALREADY_EXISTS (err u502))
(define-constant ERR_INVALID_READING (err u503))
(define-constant ERR_SENSOR_OFFLINE (err u504))
(define-constant ERR_CONTAMINATION_THRESHOLD (err u505))
(define-constant ERR_INVALID_COORDINATES (err u506))

;; Water quality parameters
(define-constant MIN_PH u0)
(define-constant MAX_PH u14)
(define-constant MAX_TURBIDITY u1000)
(define-constant MIN_DISSOLVED_OXYGEN u0)
(define-constant MAX_DISSOLVED_OXYGEN u20)
(define-constant MAX_CONTAMINANT_LEVEL u100)

;; Alert levels
(define-constant ALERT_NONE u0)
(define-constant ALERT_LOW u1)
(define-constant ALERT_MEDIUM u2)
(define-constant ALERT_HIGH u3)
(define-constant ALERT_CRITICAL u4)

;; Sensor status
(define-constant SENSOR_ACTIVE u1)
(define-constant SENSOR_MAINTENANCE u2)
(define-constant SENSOR_OFFLINE u3)
(define-constant SENSOR_CALIBRATING u4)

;; Data Variables
(define-data-var sensor-counter uint u0)
(define-data-var reading-counter uint u0)
(define-data-var alert-counter uint u0)
(define-data-var location-counter uint u0)

;; Sensor network management
(define-map sensors
    uint
    {
        owner: principal,
        location-id: uint,
        sensor-type: (string-ascii 50),
        installation-date: uint,
        last-maintenance: uint,
        calibration-date: uint,
        status: uint,
        accuracy-rating: uint,
        measurement-interval: uint,
        battery-level: uint,
        connectivity-status: bool,
        firmware-version: (string-ascii 20),
        manufacturer: (string-ascii 50),
        serial-number: (string-ascii 30)
    }
)

;; Water quality readings storage
(define-map water-readings
    uint
    {
        sensor-id: uint,
        location-id: uint,
        timestamp: uint,
        ph-level: uint,
        turbidity: uint,
        dissolved-oxygen: uint,
        temperature: uint,
        conductivity: uint,
        total-dissolved-solids: uint,
        chlorine-level: uint,
        nitrate-level: uint,
        bacteria-count: uint,
        heavy-metals: uint,
        overall-quality-score: uint,
        contamination-detected: bool,
        alert-level: uint
    }
)

;; Monitoring locations and geographic data
(define-map monitoring-locations
    uint
    {
        name: (string-ascii 100),
        description: (string-ascii 300),
        latitude: int,
        longitude: int,
        water-source-type: (string-ascii 50),
        population-served: uint,
        regulatory-authority: (string-ascii 100),
        safety-standards: (list 5 (string-ascii 50)),
        risk-level: uint,
        last-inspection: uint,
        certified: bool,
        public-access: bool,
        environmental-factors: (list 3 (string-ascii 100))
    }
)

;; Contamination event tracking
(define-map contamination-events
    uint
    {
        location-id: uint,
        detection-time: uint,
        contamination-type: (string-ascii 100),
        severity-level: uint,
        affected-area: uint,
        source-identified: bool,
        pollution-source: (string-ascii 200),
        health-risk-level: uint,
        authorities-notified: bool,
        cleanup-initiated: bool,
        resolution-time: uint,
        lessons-learned: (string-ascii 400),
        prevention-measures: (list 3 (string-ascii 100))
    }
)

;; Safety compliance tracking
(define-map compliance-records
    uint
    {
        location-id: uint,
        assessment-date: uint,
        epa-compliant: bool,
        who-compliant: bool,
        local-standards-met: bool,
        ph-compliance: bool,
        turbidity-compliance: bool,
        bacterial-compliance: bool,
        chemical-compliance: bool,
        overall-compliance-score: uint,
        violations-count: uint,
        corrective-actions: (list 5 (string-ascii 100)),
        next-assessment-due: uint
    }
)

;; Alert and notification system
(define-map water-quality-alerts
    uint
    {
        location-id: uint,
        alert-type: (string-ascii 50),
        severity: uint,
        triggered-time: uint,
        message: (string-ascii 300),
        affected-population: uint,
        response-required: bool,
        authorities-contacted: (list 3 principal),
        public-notification: bool,
        resolution-status: uint,
        follow-up-required: bool
    }
)

;; Quality trend analysis
(define-map quality-trends
    { location-id: uint, parameter: (string-ascii 30) }
    {
        current-value: uint,
        previous-value: uint,
        trend-direction: uint,
        change-percentage: uint,
        stability-score: uint,
        prediction-next-week: uint,
        confidence-level: uint,
        anomaly-detected: bool,
        seasonal-variation: uint
    }
)

;; Public Functions

;; Register new water monitoring sensor
(define-public (register-sensor
    (location-id uint)
    (sensor-type (string-ascii 50))
    (manufacturer (string-ascii 50))
    (serial-number (string-ascii 30))
    (measurement-interval uint)
)
    (let
        (
            (sensor-id (+ (var-get sensor-counter) u1))
            (location-exists (is-some (map-get? monitoring-locations location-id)))
        )
        (asserts! location-exists ERR_NOT_FOUND)
        (asserts! (> measurement-interval u0) ERR_INVALID_READING)
        
        (map-set sensors sensor-id
            {
                owner: tx-sender,
                location-id: location-id,
                sensor-type: sensor-type,
                installation-date: stacks-block-height,
                last-maintenance: stacks-block-height,
                calibration-date: stacks-block-height,
                status: SENSOR_ACTIVE,
                accuracy-rating: u90,
                measurement-interval: measurement-interval,
                battery-level: u100,
                connectivity-status: true,
                firmware-version: "1.0.0",
                manufacturer: manufacturer,
                serial-number: serial-number
            }
        )
        
        (var-set sensor-counter sensor-id)
        (ok sensor-id)
    )
)

;; Submit water quality reading from sensor
(define-public (submit-water-reading
    (sensor-id uint)
    (ph-level uint)
    (turbidity uint)
    (dissolved-oxygen uint)
    (temperature uint)
    (chlorine-level uint)
    (nitrate-level uint)
    (bacteria-count uint)
)
    (let
        (
            (reading-id (+ (var-get reading-counter) u1))
            (sensor-data (unwrap! (map-get? sensors sensor-id) ERR_NOT_FOUND))
            (quality-score (calculate-quality-score ph-level turbidity dissolved-oxygen bacteria-count))
            (contamination (detect-contamination ph-level turbidity bacteria-count))
            (alert-level (determine-alert-level quality-score contamination))
        )
        (asserts! (is-eq tx-sender (get owner sensor-data)) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status sensor-data) SENSOR_ACTIVE) ERR_SENSOR_OFFLINE)
        (asserts! (and (>= ph-level MIN_PH) (<= ph-level MAX_PH)) ERR_INVALID_READING)
        (asserts! (<= turbidity MAX_TURBIDITY) ERR_INVALID_READING)
        
        ;; Store reading
        (begin
            (map-set water-readings reading-id
                {
                    sensor-id: sensor-id,
                    location-id: (get location-id sensor-data),
                    timestamp: stacks-block-height,
                    ph-level: ph-level,
                    turbidity: turbidity,
                    dissolved-oxygen: dissolved-oxygen,
                    temperature: temperature,
                    conductivity: u0,
                    total-dissolved-solids: u0,
                    chlorine-level: chlorine-level,
                    nitrate-level: nitrate-level,
                    bacteria-count: bacteria-count,
                    heavy-metals: u0,
                    overall-quality-score: quality-score,
                    contamination-detected: contamination,
                    alert-level: alert-level
                }
            )
            
            ;; Update quality trends (simplified)
            (map-set quality-trends { location-id: (get location-id sensor-data), parameter: "ph" }
                {
                    current-value: ph-level,
                    previous-value: u70,
                    trend-direction: u1,
                    change-percentage: u5,
                    stability-score: u8,
                    prediction-next-week: ph-level,
                    confidence-level: u7,
                    anomaly-detected: false,
                    seasonal-variation: u3
                }
            )
            
            ;; Trigger alerts if necessary (simplified)
            (if (> alert-level ALERT_LOW)
                (let
                    (
                        (alert-id (+ (var-get alert-counter) u1))
                    )
                    (map-set water-quality-alerts alert-id
                        {
                            location-id: (get location-id sensor-data),
                            alert-type: "Quality Alert",
                            severity: alert-level,
                            triggered-time: stacks-block-height,
                            message: "Water quality below acceptable standards",
                            affected-population: u1000,
                            response-required: true,
                            authorities-contacted: (list),
                            public-notification: (>= alert-level ALERT_HIGH),
                            resolution-status: u0,
                            follow-up-required: true
                        }
                    )
                    (var-set alert-counter alert-id)
                )
                true
            )
            
            (var-set reading-counter reading-id)
            (ok reading-id)
        )
    )
)

;; Register new monitoring location
(define-public (register-monitoring-location
    (name (string-ascii 100))
    (description (string-ascii 300))
    (latitude int)
    (longitude int)
    (water-source-type (string-ascii 50))
    (population-served uint)
    (regulatory-authority (string-ascii 100))
)
    (let
        (
            (location-id (+ (var-get location-counter) u1))
        )
        (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) ERR_INVALID_COORDINATES)
        (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) ERR_INVALID_COORDINATES)
        
        (map-set monitoring-locations location-id
            {
                name: name,
                description: description,
                latitude: latitude,
                longitude: longitude,
                water-source-type: water-source-type,
                population-served: population-served,
                regulatory-authority: regulatory-authority,
                safety-standards: (list),
                risk-level: u3,
                last-inspection: u0,
                certified: false,
                public-access: true,
                environmental-factors: (list)
            }
        )
        
        (var-set location-counter location-id)
        (ok location-id)
    )
)

;; Report contamination event
(define-public (report-contamination
    (location-id uint)
    (contamination-type (string-ascii 100))
    (severity-level uint)
    (pollution-source (string-ascii 200))
    (health-risk-level uint)
)
    (let
        (
            (event-id (+ (var-get alert-counter) u1))
            (location-exists (is-some (map-get? monitoring-locations location-id)))
        )
        (asserts! location-exists ERR_NOT_FOUND)
        (asserts! (and (>= severity-level u1) (<= severity-level u5)) ERR_INVALID_READING)
        (asserts! (and (>= health-risk-level u1) (<= health-risk-level u5)) ERR_INVALID_READING)
        
        (map-set contamination-events event-id
            {
                location-id: location-id,
                detection-time: stacks-block-height,
                contamination-type: contamination-type,
                severity-level: severity-level,
                affected-area: u0,
                source-identified: true,
                pollution-source: pollution-source,
                health-risk-level: health-risk-level,
                authorities-notified: false,
                cleanup-initiated: false,
                resolution-time: u0,
                lessons-learned: "",
                prevention-measures: (list)
            }
        )
        
        ;; Trigger immediate alert for high-severity contamination (simplified)
        (if (>= severity-level u4)
            (let
                (
                    (alert-id (+ (var-get alert-counter) u1))
                )
                (map-set water-quality-alerts alert-id
                    {
                        location-id: location-id,
                        alert-type: "Contamination Alert",
                        severity: severity-level,
                        triggered-time: stacks-block-height,
                        message: "Contamination detected - immediate action required",
                        affected-population: u5000,
                        response-required: true,
                        authorities-contacted: (list),
                        public-notification: true,
                        resolution-status: u0,
                        follow-up-required: true
                    }
                )
            )
            true
        )
        
        (var-set alert-counter event-id)
        (ok event-id)
    )
)

;; Update sensor maintenance status
(define-public (update-sensor-status (sensor-id uint) (new-status uint))
    (let
        (
            (sensor-data (unwrap! (map-get? sensors sensor-id) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender (get owner sensor-data)) ERR_UNAUTHORIZED)
        (asserts! (and (>= new-status u1) (<= new-status u4)) ERR_INVALID_READING)
        
        (map-set sensors sensor-id
            (merge sensor-data {
                status: new-status,
                last-maintenance: (if (is-eq new-status SENSOR_MAINTENANCE) stacks-block-height (get last-maintenance sensor-data))
            })
        )
        
        (ok true)
    )
)

;; Record compliance assessment
(define-public (record-compliance-assessment
    (location-id uint)
    (epa-compliant bool)
    (who-compliant bool)
    (local-standards-met bool)
    (violations-count uint)
)
    (let
        (
            (assessment-id location-id)
            (location-exists (is-some (map-get? monitoring-locations location-id)))
            (overall-score (calculate-compliance-score epa-compliant who-compliant local-standards-met violations-count))
        )
        (asserts! location-exists ERR_NOT_FOUND)
        
        (map-set compliance-records assessment-id
            {
                location-id: location-id,
                assessment-date: stacks-block-height,
                epa-compliant: epa-compliant,
                who-compliant: who-compliant,
                local-standards-met: local-standards-met,
                ph-compliance: true,
                turbidity-compliance: true,
                bacterial-compliance: true,
                chemical-compliance: true,
                overall-compliance-score: overall-score,
                violations-count: violations-count,
                corrective-actions: (list),
                next-assessment-due: (+ stacks-block-height u4320) ;; ~30 days
            }
        )
        
        (ok assessment-id)
    )
)

;; Read-only Functions

;; Get sensor information
(define-read-only (get-sensor (sensor-id uint))
    (map-get? sensors sensor-id)
)

;; Get water quality reading
(define-read-only (get-water-reading (reading-id uint))
    (map-get? water-readings reading-id)
)

;; Get monitoring location details
(define-read-only (get-monitoring-location (location-id uint))
    (map-get? monitoring-locations location-id)
)

;; Get contamination event
(define-read-only (get-contamination-event (event-id uint))
    (map-get? contamination-events event-id)
)

;; Get compliance record
(define-read-only (get-compliance-record (location-id uint))
    (map-get? compliance-records location-id)
)

;; Get quality alert
(define-read-only (get-quality-alert (alert-id uint))
    (map-get? water-quality-alerts alert-id)
)

;; Get quality trend
(define-read-only (get-quality-trend (location-id uint) (parameter (string-ascii 30)))
    (map-get? quality-trends { location-id: location-id, parameter: parameter })
)

;; Get system statistics
(define-read-only (get-system-stats)
    {
        total-sensors: (var-get sensor-counter),
        total-readings: (var-get reading-counter),
        total-alerts: (var-get alert-counter),
        total-locations: (var-get location-counter)
    }
)

;; Check if location has active sensors
(define-read-only (location-has-active-sensors (location-id uint))
    ;; Simplified implementation - in production would iterate through sensors
    (> (var-get sensor-counter) u0)
)

;; Private Functions

;; Calculate overall water quality score
(define-private (calculate-quality-score (ph uint) (turbidity uint) (dissolved-oxygen uint) (bacteria uint))
    (let
        (
            (ph-score (if (and (>= ph u65) (<= ph u85)) u25 u10))
            (turbidity-score (if (<= turbidity u10) u25 u10))
            (oxygen-score (if (>= dissolved-oxygen u50) u25 u10))
            (bacteria-score (if (<= bacteria u10) u25 u0))
        )
        (+ ph-score turbidity-score oxygen-score bacteria-score)
    )
)

;; Detect contamination based on readings
(define-private (detect-contamination (ph uint) (turbidity uint) (bacteria uint))
    (or 
        (or (< ph u45) (> ph u95))
        (or (> turbidity u40) (> bacteria u50))
    )
)

;; Determine alert level based on quality and contamination
(define-private (determine-alert-level (quality-score uint) (contamination-detected bool))
    (if contamination-detected
        (if (< quality-score u30)
            ALERT_CRITICAL
            ALERT_HIGH
        )
        (if (< quality-score u50)
            ALERT_MEDIUM
            (if (< quality-score u70)
                ALERT_LOW
                ALERT_NONE
            )
        )
    )
)

;; Update quality trends for location
(define-private (update-quality-trends (location-id uint) (ph uint) (turbidity uint) (oxygen uint))
    ;; Simplified trend update - in production would calculate proper trends
    (begin
        (map-set quality-trends { location-id: location-id, parameter: "ph" }
            {
                current-value: ph,
                previous-value: u70,
                trend-direction: u1,
                change-percentage: u5,
                stability-score: u8,
                prediction-next-week: ph,
                confidence-level: u7,
                anomaly-detected: false,
                seasonal-variation: u3
            }
        )
        (ok true)
    )
)

;; Trigger water quality alert
(define-private (trigger-quality-alert (location-id uint) (alert-level uint) (quality-score uint))
    (let
        (
            (alert-id (+ (var-get alert-counter) u1))
        )
        (map-set water-quality-alerts alert-id
            {
                location-id: location-id,
                alert-type: "Quality Alert",
                severity: alert-level,
                triggered-time: stacks-block-height,
                message: "Water quality below acceptable standards",
                affected-population: u1000,
                response-required: true,
                authorities-contacted: (list),
                public-notification: (>= alert-level ALERT_HIGH),
                resolution-status: u0,
                follow-up-required: true
            }
        )
        (var-set alert-counter alert-id)
        (ok alert-id)
    )
)

;; Trigger contamination alert
(define-private (trigger-contamination-alert (location-id uint) (severity uint) (contamination-type (string-ascii 100)))
    (let
        (
            (alert-id (+ (var-get alert-counter) u1))
        )
        (map-set water-quality-alerts alert-id
            {
                location-id: location-id,
                alert-type: "Contamination Alert",
                severity: severity,
                triggered-time: stacks-block-height,
                message: "Contamination detected - immediate action required",
                affected-population: u5000,
                response-required: true,
                authorities-contacted: (list),
                public-notification: true,
                resolution-status: u0,
                follow-up-required: true
            }
        )
        (var-set alert-counter alert-id)
        (ok alert-id)
    )
)

;; Calculate compliance score
(define-private (calculate-compliance-score (epa bool) (who bool) (local bool) (violations uint))
    (let
        (
            (compliance-points (+ (if epa u30 u0) (+ (if who u30 u0) (if local u30 u0))))
            (violation-penalty (* violations u5))
        )
        (if (> compliance-points violation-penalty)
            (- compliance-points violation-penalty)
            u0
        )
    )
)

