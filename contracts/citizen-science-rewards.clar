;; Citizen Science Rewards Contract
;; Incentivize participation in water quality monitoring, reward data collectors,
;; encourage sensor maintenance, track environmental impact achievements,
;; and build community engagement through gamified conservation efforts

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_NOT_FOUND (err u601))
(define-constant ERR_ALREADY_EXISTS (err u602))
(define-constant ERR_INVALID_AMOUNT (err u603))
(define-constant ERR_INSUFFICIENT_BALANCE (err u604))
(define-constant ERR_INVALID_LEVEL (err u605))
(define-constant ERR_COOLDOWN_ACTIVE (err u606))
(define-constant ERR_INVALID_BADGE (err u607))
(define-constant ERR_QUOTA_EXCEEDED (err u608))

;; Token supply and distribution
(define-constant TOTAL_SUPPLY u100000000) ;; 100M tokens
(define-constant READING_REWARD u10)
(define-constant MAINTENANCE_REWARD u25)
(define-constant QUALITY_BONUS u15)
(define-constant CONTAMINATION_ALERT_REWARD u50)
(define-constant LOCATION_DISCOVERY_REWARD u100)
(define-constant MONTHLY_PARTICIPATION_BONUS u200)

;; Achievement levels
(define-constant LEVEL_NOVICE u1)
(define-constant LEVEL_CONTRIBUTOR u2)
(define-constant LEVEL_GUARDIAN u3)
(define-constant LEVEL_STEWARD u4)
(define-constant LEVEL_CHAMPION u5)

;; Badge types
(define-constant BADGE_FIRST_READING u1)
(define-constant BADGE_ACCURACY_EXPERT u2)
(define-constant BADGE_CONTAMINATION_DETECTOR u3)
(define-constant BADGE_COMMUNITY_LEADER u4)
(define-constant BADGE_ENVIRONMENTAL_HERO u5)
(define-constant BADGE_DATA_SCIENTIST u6)
(define-constant BADGE_SENSOR_TECHNICIAN u7)
(define-constant BADGE_CONSERVATION_ADVOCATE u8)

;; Data Variables
(define-data-var total-participants uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var community-pool uint TOTAL_SUPPLY)
(define-data-var badge-counter uint u0)
(define-data-var challenge-counter uint u0)

;; Participant profiles and engagement tracking
(define-map participants
    principal
    {
        join-date: uint,
        total-contributions: uint,
        accurate-readings: uint,
        contamination-reports: uint,
        sensor-maintenances: uint,
        level: uint,
        experience-points: uint,
        reputation-score: uint,
        consecutive-days-active: uint,
        last-activity: uint,
        total-rewards-earned: uint,
        badges-earned: (list 20 uint),
        referrals-made: uint,
        community-impact-score: uint,
        specialization: (string-ascii 50)
    }
)

;; Token balance management
(define-map token-balances
    principal
    uint
)

;; Weekly and monthly challenges
(define-map community-challenges
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 400),
        challenge-type: (string-ascii 50),
        start-time: uint,
        end-time: uint,
        target-metric: uint,
        current-progress: uint,
        participants-count: uint,
        reward-pool: uint,
        completion-threshold: uint,
        status: uint, ;; 1=active, 2=completed, 3=failed
        winners: (list 10 principal),
        impact-category: (string-ascii 50)
    }
)

;; Badge definitions and requirements
(define-map achievement-badges
    uint
    {
        name: (string-ascii 50),
        description: (string-ascii 200),
        icon: (string-ascii 100),
        rarity: uint, ;; 1=common, 2=uncommon, 3=rare, 4=epic, 5=legendary
        requirements: (string-ascii 300),
        reward-amount: uint,
        holders-count: uint,
        unlock-condition: (string-ascii 100)
    }
)

;; Environmental impact tracking
(define-map environmental-impact
    principal
    {
        water-sources-protected: uint,
        contamination-prevented: uint,
        communities-served: uint,
        sensors-maintained: uint,
        data-accuracy-rating: uint,
        carbon-footprint-offset: uint,
        educational-outreach: uint,
        policy-contributions: uint,
        research-citations: uint,
        conservation-initiatives: uint
    }
)

;; Leaderboards and competitions
(define-map monthly-leaderboards
    { month: uint, category: (string-ascii 30) }
    {
        top-contributors: (list 10 principal),
        top-scores: (list 10 uint),
        prize-distribution: (list 10 uint),
        participation-count: uint,
        total-impact: uint
    }
)

;; Referral and community building
(define-map referral-network
    principal
    {
        referrer: (optional principal),
        referrals: (list 50 principal),
        referral-rewards: uint,
        network-size: uint,
        mentorship-provided: uint,
        training-sessions: uint
    }
)

;; Reward multipliers and bonuses
(define-map reward-multipliers
    principal
    {
        base-multiplier: uint, ;; in basis points (10000 = 1.0x)
        accuracy-multiplier: uint,
        consistency-multiplier: uint,
        community-multiplier: uint,
        special-event-multiplier: uint,
        expiration-date: uint
    }
)

;; Public Functions

;; Register new participant in the citizen science program
(define-public (register-participant (referrer (optional principal)))
    (begin
        (asserts! (is-none (map-get? participants tx-sender)) ERR_ALREADY_EXISTS)
        
        (map-set participants tx-sender
            {
                join-date: stacks-block-height,
                total-contributions: u0,
                accurate-readings: u0,
                contamination-reports: u0,
                sensor-maintenances: u0,
                level: LEVEL_NOVICE,
                experience-points: u0,
                reputation-score: u100,
                consecutive-days-active: u1,
                last-activity: stacks-block-height,
                total-rewards-earned: u0,
                badges-earned: (list),
                referrals-made: u0,
                community-impact-score: u0,
                specialization: "General"
            }
        )
        
        (map-set token-balances tx-sender u0)
        
        ;; Setup referral network
        (map-set referral-network tx-sender
            {
                referrer: referrer,
                referrals: (list),
                referral-rewards: u0,
                network-size: u0,
                mentorship-provided: u0,
                training-sessions: u0
            }
        )
        
        ;; Initialize environmental impact tracking
        (map-set environmental-impact tx-sender
            {
                water-sources-protected: u0,
                contamination-prevented: u0,
                communities-served: u0,
                sensors-maintained: u0,
                data-accuracy-rating: u100,
                carbon-footprint-offset: u0,
                educational-outreach: u0,
                policy-contributions: u0,
                research-citations: u0,
                conservation-initiatives: u0
            }
        )
        
        ;; Reward referrer if applicable
        (match referrer
            referrer-principal (try! (reward-referral referrer-principal))
            true
        )
        
        ;; Award first participation badge
        (try! (award-badge tx-sender BADGE_FIRST_READING))
        
        (var-set total-participants (+ (var-get total-participants) u1))
        (ok true)
    )
)

;; Reward data contribution (called by water quality tracker)
(define-public (reward-data-contribution
    (contributor principal)
    (reading-quality uint)
    (data-accuracy uint)
)
    (let
        (
            (participant (unwrap! (map-get? participants contributor) ERR_NOT_FOUND))
            (base-reward READING_REWARD)
            (accuracy-bonus (if (>= data-accuracy u95) QUALITY_BONUS u0))
            (total-reward (+ base-reward accuracy-bonus))
            (multiplier (get-reward-multiplier contributor))
            (final-reward (/ (* total-reward multiplier) u10000))
        )
        (asserts! (>= reading-quality u1) ERR_INVALID_AMOUNT)
        
        ;; Update participant stats
        (map-set participants contributor
            (merge participant {
                total-contributions: (+ (get total-contributions participant) u1),
                accurate-readings: (if (>= data-accuracy u90) 
                    (+ (get accurate-readings participant) u1) 
                    (get accurate-readings participant)),
                experience-points: (+ (get experience-points participant) (* reading-quality u2)),
                last-activity: stacks-block-height,
                total-rewards-earned: (+ (get total-rewards-earned participant) final-reward)
            })
        )
        
        ;; Distribute reward tokens
        (try! (distribute-reward contributor final-reward))
        
        ;; Check for level progression
        (try! (check-level-progression contributor))
        
        ;; Check for achievement badges
        (try! (check-accuracy-achievements contributor data-accuracy))
        
        ;; Update environmental impact
        (try! (update-environmental-impact contributor "data-contribution" reading-quality))
        
        (ok final-reward)
    )
)

;; Reward sensor maintenance activity
(define-public (reward-maintenance-activity
    (maintainer principal)
    (sensor-id uint)
    (maintenance-quality uint)
)
    (let
        (
            (participant (unwrap! (map-get? participants maintainer) ERR_NOT_FOUND))
            (base-reward MAINTENANCE_REWARD)
            (quality-multiplier (if (>= maintenance-quality u8) u150 u100)) ;; 1.5x for high quality
            (final-reward (/ (* base-reward quality-multiplier) u100))
        )
        (asserts! (and (>= maintenance-quality u1) (<= maintenance-quality u10)) ERR_INVALID_AMOUNT)
        
        ;; Update participant maintenance stats
        (map-set participants maintainer
            (merge participant {
                sensor-maintenances: (+ (get sensor-maintenances participant) u1),
                experience-points: (+ (get experience-points participant) (* maintenance-quality u3)),
                last-activity: stacks-block-height,
                total-rewards-earned: (+ (get total-rewards-earned participant) final-reward)
            })
        )
        
        ;; Distribute reward
        (try! (distribute-reward maintainer final-reward))
        
        ;; Check for maintenance-related badges
        (try! (check-maintenance-achievements maintainer))
        
        ;; Update environmental impact
        (try! (update-environmental-impact maintainer "maintenance" maintenance-quality))
        
        (ok final-reward)
    )
)

;; Report contamination event and earn rewards
(define-public (reward-contamination-report
    (reporter principal)
    (severity-level uint)
    (verification-status bool)
)
    (let
        (
            (participant (unwrap! (map-get? participants reporter) ERR_NOT_FOUND))
            (base-reward CONTAMINATION_ALERT_REWARD)
            (severity-multiplier (if (>= severity-level u4) u200 u150))
            (verification-bonus (if verification-status u50 u0))
            (total-reward (+ (/ (* base-reward severity-multiplier) u100) verification-bonus))
        )
        (asserts! (and (>= severity-level u1) (<= severity-level u5)) ERR_INVALID_LEVEL)
        
        ;; Update contamination reporting stats
        (map-set participants reporter
            (merge participant {
                contamination-reports: (+ (get contamination-reports participant) u1),
                experience-points: (+ (get experience-points participant) (* severity-level u10)),
                reputation-score: (+ (get reputation-score participant) u10),
                last-activity: stacks-block-height,
                total-rewards-earned: (+ (get total-rewards-earned participant) total-reward)
            })
        )
        
        ;; Distribute reward and update impact
        (begin
            (try! (distribute-reward reporter total-reward))
            (try! (update-environmental-impact reporter "contamination-prevention" severity-level))
        )
        
        (ok total-reward)
    )
)

;; Create community challenge
(define-public (create-community-challenge
    (title (string-ascii 100))
    (description (string-ascii 400))
    (challenge-type (string-ascii 50))
    (duration uint)
    (target-metric uint)
    (reward-pool uint)
)
    (let
        (
            (challenge-id (+ (var-get challenge-counter) u1))
        )
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> duration u0) ERR_INVALID_AMOUNT)
        (asserts! (> target-metric u0) ERR_INVALID_AMOUNT)
        (asserts! (<= reward-pool (var-get community-pool)) ERR_INSUFFICIENT_BALANCE)
        
        (map-set community-challenges challenge-id
            {
                title: title,
                description: description,
                challenge-type: challenge-type,
                start-time: stacks-block-height,
                end-time: (+ stacks-block-height duration),
                target-metric: target-metric,
                current-progress: u0,
                participants-count: u0,
                reward-pool: reward-pool,
                completion-threshold: u75, ;; 75% of target
                status: u1, ;; active
                winners: (list),
                impact-category: challenge-type
            }
        )
        
        (var-set community-pool (- (var-get community-pool) reward-pool))
        (var-set challenge-counter challenge-id)
        (ok challenge-id)
    )
)

;; Award achievement badge
(define-public (award-badge (recipient principal) (badge-type uint))
    (let
        (
            (participant-opt (map-get? participants recipient))
        )
        (asserts! (is-some participant-opt) ERR_NOT_FOUND)
        (asserts! (and (>= badge-type u1) (<= badge-type u8)) ERR_INVALID_BADGE)
        
        (let
            (
                (participant (unwrap-panic participant-opt))
                (current-badges (get badges-earned participant))
                (badge-exists (is-some (index-of current-badges badge-type)))
            )
            (asserts! (not badge-exists) ERR_ALREADY_EXISTS)
            
            ;; Add badge to participant's collection
            (map-set participants recipient
                (merge participant {
                    badges-earned: (unwrap! (as-max-len? (append current-badges badge-type) u20) ERR_INVALID_BADGE),
                    reputation-score: (+ (get reputation-score participant) u25)
                })
            )
            
            ;; Award badge reward if applicable (simplified)
            (let
                (
                    (badge-reward (get-badge-reward badge-type))
                    (current-balance (default-to u0 (map-get? token-balances recipient)))
                )
                (if (> badge-reward u0)
                    (begin
                        (map-set token-balances recipient (+ current-balance badge-reward))
                        (var-set community-pool (- (var-get community-pool) badge-reward))
                        (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) badge-reward))
                        true
                    )
                    true
                )
            )
            
            (ok true)
        )
    )
)

;; Redeem tokens for rewards or ecosystem benefits
(define-public (redeem-tokens (amount uint) (redemption-type (string-ascii 50)))
    (let
        (
            (user-balance (default-to u0 (map-get? token-balances tx-sender)))
        )
        (asserts! (>= user-balance amount) ERR_INSUFFICIENT_BALANCE)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        
        ;; Deduct tokens from user balance
        (map-set token-balances tx-sender (- user-balance amount))
        
        ;; Process redemption based on type
        (process-redemption tx-sender amount redemption-type)
        
        (ok true)
    )
)

;; Read-only Functions

;; Get participant profile
(define-read-only (get-participant (user principal))
    (map-get? participants user)
)

;; Get token balance
(define-read-only (get-token-balance (user principal))
    (default-to u0 (map-get? token-balances user))
)

;; Get community challenge
(define-read-only (get-community-challenge (challenge-id uint))
    (map-get? community-challenges challenge-id)
)

;; Get achievement badge info
(define-read-only (get-achievement-badge (badge-id uint))
    (map-get? achievement-badges badge-id)
)

;; Get environmental impact
(define-read-only (get-environmental-impact (user principal))
    (map-get? environmental-impact user)
)

;; Get referral network
(define-read-only (get-referral-network (user principal))
    (map-get? referral-network user)
)

;; Get monthly leaderboard
(define-read-only (get-monthly-leaderboard (month uint) (category (string-ascii 30)))
    (map-get? monthly-leaderboards { month: month, category: category })
)

;; Get program statistics
(define-read-only (get-program-stats)
    {
        total-participants: (var-get total-participants),
        total-rewards-distributed: (var-get total-rewards-distributed),
        community-pool-remaining: (var-get community-pool),
        active-challenges: (var-get challenge-counter)
    }
)

;; Check user's reward multiplier
(define-read-only (get-reward-multiplier (user principal))
    (let
        (
            (multiplier-data (map-get? reward-multipliers user))
        )
        (match multiplier-data
            data (if (> (get expiration-date data) stacks-block-height)
                    (get base-multiplier data)
                    u10000) ;; 1.0x default
            u10000 ;; 1.0x default if no multiplier
        )
    )
)

;; Private Functions

;; Distribute reward tokens to participant
(define-private (distribute-reward (recipient principal) (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? token-balances recipient)))
            (pool-balance (var-get community-pool))
        )
        (asserts! (<= amount pool-balance) ERR_INSUFFICIENT_BALANCE)
        
        (map-set token-balances recipient (+ current-balance amount))
        (var-set community-pool (- pool-balance amount))
        (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) amount))
        
        (ok true)
    )
)

;; Check and update participant level
(define-private (check-level-progression (user principal))
    (let
        (
            (participant (unwrap! (map-get? participants user) ERR_NOT_FOUND))
            (exp-points (get experience-points participant))
            (current-level (get level participant))
            (new-level (calculate-level exp-points))
        )
        (if (> new-level current-level)
            (begin
                (map-set participants user
                    (merge participant { level: new-level })
                )
                ;; Award level progression bonus
                (try! (distribute-reward user (* new-level u50)))
                (ok true)
            )
            (ok true)
        )
    )
)

;; Calculate level based on experience points
(define-private (calculate-level (exp-points uint))
    (if (>= exp-points u2000)
        LEVEL_CHAMPION
        (if (>= exp-points u1000)
            LEVEL_STEWARD
            (if (>= exp-points u500)
                LEVEL_GUARDIAN
                (if (>= exp-points u200)
                    LEVEL_CONTRIBUTOR
                    LEVEL_NOVICE
                )
            )
        )
    )
)

;; Check accuracy-based achievements
(define-private (check-accuracy-achievements (user principal) (accuracy uint))
    (if (>= accuracy u98)
        (award-badge user BADGE_ACCURACY_EXPERT)
        (ok true)
    )
)

;; Check maintenance-based achievements
(define-private (check-maintenance-achievements (user principal))
    (let
        (
            (participant (unwrap! (map-get? participants user) ERR_NOT_FOUND))
            (maintenance-count (get sensor-maintenances participant))
        )
        (if (>= maintenance-count u10)
            (award-badge user BADGE_SENSOR_TECHNICIAN)
            (ok true)
        )
    )
)

;; Get badge reward amount
(define-private (get-badge-reward (badge-type uint))
    (if (is-eq badge-type BADGE_ACCURACY_EXPERT)
        u100
        (if (is-eq badge-type BADGE_CONTAMINATION_DETECTOR)
            u150
            (if (is-eq badge-type BADGE_SENSOR_TECHNICIAN)
                u200
                u50 ;; default badge reward
            )
        )
    )
)

;; Reward referral
(define-private (reward-referral (referrer-principal principal))
    (let
        (
            (referral-data (unwrap! (map-get? referral-network referrer-principal) ERR_NOT_FOUND))
        )
        (map-set referral-network referrer-principal
            (merge referral-data {
                referral-rewards: (+ (get referral-rewards referral-data) u25),
                network-size: (+ (get network-size referral-data) u1)
            })
        )
        (distribute-reward referrer-principal u25)
    )
)

;; Update environmental impact metrics
(define-private (update-environmental-impact (user principal) (impact-type (string-ascii 30)) (impact-value uint))
    (begin
        (asserts! (is-some (map-get? environmental-impact user)) ERR_NOT_FOUND)
        (let
            (
                (current-impact (unwrap-panic (map-get? environmental-impact user)))
            )
            (if (is-eq impact-type "data-contribution")
                (map-set environmental-impact user
                    (merge current-impact {
                        water-sources-protected: (+ (get water-sources-protected current-impact) u1)
                    })
                )
                (if (is-eq impact-type "maintenance")
                    (map-set environmental-impact user
                        (merge current-impact {
                            sensors-maintained: (+ (get sensors-maintained current-impact) u1)
                        })
                    )
                    (if (is-eq impact-type "contamination-prevention")
                        (map-set environmental-impact user
                            (merge current-impact {
                                contamination-prevented: (+ (get contamination-prevented current-impact) impact-value)
                            })
                        )
                        true ;; default case
                    )
                )
            )
        )
        (ok true)
    )
)

;; Process different types of token redemptions
(define-private (process-redemption (user principal) (amount uint) (redemption-type (string-ascii 50)))
    ;; Simplified redemption processing
    ;; In production, this would integrate with external systems
    (begin
        ;; Log redemption event
        (ok true)
    )
)

