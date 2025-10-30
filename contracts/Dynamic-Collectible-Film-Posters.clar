;; title: Dynamic-Collectible-Film-Posters

(define-non-fungible-token film-poster uint)

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-listing-not-found (err u102))
(define-constant err-nft-not-found (err u103))
(define-constant err-film-not-found (err u104))
(define-constant err-invalid-evolution-stage (err u105))
(define-constant err-milestone-not-reached (err u106))
(define-constant err-already-evolved (err u107))
(define-constant err-invalid-price (err u108))
(define-constant err-invalid-royalty (err u109))

(define-data-var last-token-id uint u0)
(define-data-var last-film-id uint u0)
(define-data-var default-royalty-percentage uint u5)

(define-map token-uri uint (string-ascii 256))
(define-map token-film uint uint)
(define-map token-evolution-stage uint uint)
(define-map token-metadata uint {
    title: (string-ascii 100),
    film-id: uint,
    evolution-stage: uint,
    minted-at: uint
})

(define-map films uint {
    title: (string-ascii 100),
    director: (string-ascii 100),
    created-at: uint,
    box-office: uint,
    awards-count: uint,
    critics-score: uint,
    audience-score: uint,
    release-milestone: uint,
    success-milestone: uint,
    legendary-milestone: uint
})

(define-map film-posters uint (list 100 uint))

(define-map marketplace uint {
    price: uint,
    seller: principal
})

(define-map film-royalty-percentage uint uint)
(define-map accumulated-royalties principal uint)

(define-read-only (get-last-token-id)
    (var-get last-token-id)
)

(define-read-only (get-last-film-id)
    (var-get last-film-id)
)

(define-read-only (get-token-uri (token-id uint))
    (map-get? token-uri token-id)
)

(define-read-only (get-owner (token-id uint))
    (nft-get-owner? film-poster token-id)
)

(define-read-only (get-token-metadata (token-id uint))
    (map-get? token-metadata token-id)
)

(define-read-only (get-film (film-id uint))
    (map-get? films film-id)
)

(define-read-only (get-token-evolution-stage (token-id uint))
    (default-to u0 (map-get? token-evolution-stage token-id))
)

(define-read-only (get-film-posters (film-id uint))
    (default-to (list) (map-get? film-posters film-id))
)

(define-read-only (get-listing (token-id uint))
    (map-get? marketplace token-id)
)

(define-read-only (get-film-royalty-percentage (film-id uint))
    (default-to (var-get default-royalty-percentage) (map-get? film-royalty-percentage film-id))
)

(define-read-only (get-accumulated-royalties (owner principal))
    (default-to u0 (map-get? accumulated-royalties owner))
)

(define-read-only (can-evolve (token-id uint))
    (let (
        (current-stage (get-token-evolution-stage token-id))
        (token-meta (unwrap! (get-token-metadata token-id) false))
        (film-data (unwrap! (get-film (get film-id token-meta)) false))
        (current-block u1)
    )
    (if (is-eq current-stage u0)
        (>= current-block (+ (get created-at film-data) (get release-milestone film-data)))
        (if (is-eq current-stage u1)
            (and 
                (>= (get box-office film-data) u1000000)
                (>= (get critics-score film-data) u70)
                (>= current-block (+ (get created-at film-data) (get success-milestone film-data))))
            (if (is-eq current-stage u2)
                (and
                    (>= (get awards-count film-data) u3)
                    (>= (get audience-score film-data) u85)
                    (>= current-block (+ (get created-at film-data) (get legendary-milestone film-data))))
                false)))
    )
)

(define-public (create-film (title (string-ascii 100)) (director (string-ascii 100)))
    (let (
        (film-id (+ (var-get last-film-id) u1))
        (current-block u1)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set films film-id {
        title: title,
        director: director,
        created-at: current-block,
        box-office: u0,
        awards-count: u0,
        critics-score: u0,
        audience-score: u0,
        release-milestone: u144,
        success-milestone: u1008,
        legendary-milestone: u4320
    })
    (var-set last-film-id film-id)
    (ok film-id)
    )
)

(define-public (mint-poster (film-id uint) (title (string-ascii 100)) (uri (string-ascii 256)) (recipient principal))
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (current-block u1)
        (film-posters-list (get-film-posters film-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (get-film film-id)) err-film-not-found)
    
    (try! (nft-mint? film-poster token-id recipient))
    
    (map-set token-uri token-id uri)
    (map-set token-film token-id film-id)
    (map-set token-evolution-stage token-id u0)
    (map-set token-metadata token-id {
        title: title,
        film-id: film-id,
        evolution-stage: u0,
        minted-at: current-block
    })
    
    (map-set film-posters film-id 
        (unwrap! (as-max-len? (append film-posters-list token-id) u100) err-owner-only))
    
    (var-set last-token-id token-id)
    (ok token-id)
    )
)

(define-public (evolve-poster (token-id uint))
    (let (
        (current-owner (unwrap! (get-owner token-id) err-nft-not-found))
        (current-stage (get-token-evolution-stage token-id))
        (token-meta (unwrap! (get-token-metadata token-id) err-nft-not-found))
        (new-stage (+ current-stage u1))
    )
    (asserts! (or (is-eq tx-sender current-owner) (is-eq tx-sender contract-owner)) err-not-token-owner)
    (asserts! (< current-stage u3) err-invalid-evolution-stage)
    (asserts! (can-evolve token-id) err-milestone-not-reached)
    
    (map-set token-evolution-stage token-id new-stage)
    (map-set token-metadata token-id (merge token-meta { evolution-stage: new-stage }))
    (ok new-stage)
    )
)

(define-public (update-film-stats (film-id uint) (box-office uint) (awards-count uint) (critics-score uint) (audience-score uint))
    (let (
        (film-data (unwrap! (get-film film-id) err-film-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set films film-id (merge film-data {
        box-office: box-office,
        awards-count: awards-count,
        critics-score: critics-score,
        audience-score: audience-score
    }))
    (ok true)
    )
)

(define-public (list-poster (token-id uint) (price uint))
    (let (
        (owner (unwrap! (get-owner token-id) err-nft-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (asserts! (> price u0) err-invalid-price)
    (map-set marketplace token-id { price: price, seller: tx-sender })
    (ok true)
    )
)

(define-public (unlist-poster (token-id uint))
    (let (
        (listing (unwrap! (get-listing token-id) err-listing-not-found))
        (owner (unwrap! (get-owner token-id) err-nft-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (map-delete marketplace token-id)
    (ok true)
    )
)

(define-public (buy-poster (token-id uint))
    (let (
        (listing (unwrap! (get-listing token-id) err-listing-not-found))
        (price (get price listing))
        (seller (get seller listing))
        (token-meta (unwrap! (get-token-metadata token-id) err-nft-not-found))
        (film-id (get film-id token-meta))
        (royalty-pct (get-film-royalty-percentage film-id))
        (royalty-amount (/ (* price royalty-pct) u100))
        (seller-amount (- price royalty-amount))
        (current-royalties (get-accumulated-royalties contract-owner))
    )
    (try! (stx-transfer? seller-amount tx-sender seller))
    (try! (stx-transfer? royalty-amount tx-sender contract-owner))
    (try! (nft-transfer? film-poster token-id seller tx-sender))
    (map-set accumulated-royalties contract-owner (+ current-royalties royalty-amount))
    (map-delete marketplace token-id)
    (ok true)
    )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? film-poster token-id sender recipient)
    )
)

(define-public (set-token-uri (token-id uint) (new-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (get-owner token-id)) err-nft-not-found)
        (map-set token-uri token-id new-uri)
        (ok true)
    )
)

(define-public (batch-evolve-posters (token-ids (list 50 uint)))
    (let (
        (results (map evolve-poster-internal token-ids))
    )
    (ok results)
    )
)

(define-private (evolve-poster-internal (token-id uint))
    (match (evolve-poster token-id)
        success success
        error u0
    )
)

(define-read-only (get-evolution-requirements (evolution-stage uint))
    (if (is-eq evolution-stage u1) 
        { box-office: u1000000, critics-score: u70, awards: u0, audience: u0 }
        (if (is-eq evolution-stage u2) 
            { box-office: u1000000, critics-score: u70, awards: u3, audience: u85 }
            { box-office: u0, critics-score: u0, awards: u0, audience: u0 }))
)

(define-public (set-film-royalty-percentage (film-id uint) (percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (get-film film-id)) err-film-not-found)
        (asserts! (<= percentage u100) err-invalid-royalty)
        (map-set film-royalty-percentage film-id percentage)
        (ok true)
    )
)

(define-public (withdraw-royalties)
    (let (
        (royalty-balance (get-accumulated-royalties contract-owner))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> royalty-balance u0) err-invalid-price)
        (try! (stx-transfer? royalty-balance (as-contract tx-sender) contract-owner))
        (map-set accumulated-royalties contract-owner u0)
        (ok royalty-balance)
    )
)

(define-read-only (get-contract-info)
    {
        name: "Dynamic Collectible Film Posters",
        total-posters: (var-get last-token-id),
        total-films: (var-get last-film-id),
        owner: contract-owner
    }
)
