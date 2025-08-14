;; SciAsset: A smart contract for scientific specimen digital certificates
;; This enables unique digital ownership of scientific research data and specimens

(define-non-fungible-token scientificAsset uint)

;; Error codes
(define-constant ERR_UNAUTHORIZED_ACCESS (err u100))
(define-constant ERR_ASSET_EXISTS (err u101))
(define-constant ERR_ASSET_NOT_FOUND (err u102))
(define-constant ERR_NOT_ASSET_HOLDER (err u103))
(define-constant ERR_METADATA_LOCKED (err u104))
(define-constant ERR_INVALID_TIMESTAMP (err u105))
(define-constant ERR_INVALID_DATA_HASH (err u106))
(define-constant ERR_ROYALTY_LIMIT_EXCEEDED (err u107))
(define-constant ERR_INVALID_PARAMETER (err u108))
(define-constant ERR_EMPTY_STRING (err u109))
(define-constant ERR_INVALID_MOLECULAR_MASS (err u110))
(define-constant ERR_INVALID_DATE (err u111))

;; Data maps for storing Asset information
(define-map scientificAssetRegistry
  uint
  {
    holder: principal,
    originator: principal,
    metadataLocation: (string-utf8 256),
    contentHash: (buff 32),
    createdAt: uint,
    modifiedAt: uint,
    metadataLocked: bool,
    royaltyRate: uint
  }
)

;; Map to store taxonomic classification information
(define-map taxonomyRegistry
  uint
  {
    taxonomyDomain: (string-utf8 64),
    taxonomyKingdom: (string-utf8 64),
    taxonomyPhylum: (string-utf8 64),
    taxonomyClass: (string-utf8 64),
    taxonomyOrder: (string-utf8 64),
    taxonomyFamily: (string-utf8 64),
    taxonomyGenus: (string-utf8 64),
    taxonomySpecies: (string-utf8 64)
  }
)

;; Map to store scientific measurement data for the Asset
(define-map scientificMeasurements
  uint
  {
    geneticSequence: (string-utf8 1024),
    molecularMass: uint,
    structuralData: (string-utf8 512),
    collectionDate: uint,
    certificationDetails: (string-utf8 256)
  }
)

;; Contract variables
(define-data-var currentAssetId uint u0)
(define-data-var adminPrincipal principal tx-sender)
(define-data-var systemPaused bool false)

;; Validation functions
(define-private (validate-string-256 (input (string-utf8 256)))
  (not (is-eq input u""))
)

(define-private (validate-string-64 (input (string-utf8 64)))
  (not (is-eq input u""))
)

(define-private (validate-string-512 (input (string-utf8 512)))
  (not (is-eq input u""))
)

(define-private (validate-string-1024 (input (string-utf8 1024)))
  (not (is-eq input u""))
)

(define-private (validate-metadata-location (location (string-utf8 256)))
  (validate-string-256 location)
)

(define-private (validate-taxonomy-field (field (string-utf8 64)))
  (validate-string-64 field)
)

(define-private (validate-molecular-mass (mass uint))
  (> mass u0)
)

(define-private (validate-timestamp (timestamp uint))
  (and
    (> timestamp u0)
    (<= timestamp (default-to u0 (get-block-info? time (- block-height u1))))
  )
)

(define-private (validate-recipient (recipient principal))
  (not (is-eq recipient tx-sender))
)

;; Read-only functions
(define-read-only (getAssetHolder (assetId uint))
  (ok (get holder (default-to 
    {
      holder: tx-sender,
      originator: tx-sender,
      metadataLocation: u"",
      contentHash: 0x,
      createdAt: u0,
      modifiedAt: u0,
      metadataLocked: false,
      royaltyRate: u0
    }
    (map-get? scientificAssetRegistry assetId)
  )))
)

(define-read-only (getCurrentAssetId)
  (ok (var-get currentAssetId))
)

(define-read-only (getAssetMetadata (assetId uint))
  (ok (get metadataLocation (default-to
    {
      holder: tx-sender,
      originator: tx-sender,
      metadataLocation: u"",
      contentHash: 0x,
      createdAt: u0,
      modifiedAt: u0,
      metadataLocked: false,
      royaltyRate: u0
    }
    (map-get? scientificAssetRegistry assetId)
  )))
)

(define-read-only (getTaxonomyInfo (assetId uint))
  (ok (map-get? taxonomyRegistry assetId))
)

(define-read-only (getScientificData (assetId uint))
  (ok (map-get? scientificMeasurements assetId))
)

;; Public functions
(define-public (createAsset (metadataLocation (string-utf8 256)) 
                           (contentHash (buff 32))
                           (royaltyRate uint)
                           (taxonomyDomain (string-utf8 64))
                           (taxonomyKingdom (string-utf8 64))
                           (taxonomyPhylum (string-utf8 64))
                           (taxonomyClass (string-utf8 64))
                           (taxonomyOrder (string-utf8 64))
                           (taxonomyFamily (string-utf8 64))
                           (taxonomyGenus (string-utf8 64))
                           (taxonomySpecies (string-utf8 64))
                           (geneticSequence (string-utf8 1024))
                           (molecularMass uint)
                           (structuralData (string-utf8 512))
                           (collectionDate uint)
                           (certificationDetails (string-utf8 256)))
  (let ((nextAssetId (+ (var-get currentAssetId) u1))
        (blockTime (get-block-info? time (- block-height u1))))
    
    ;; Check constraints
    (asserts! (not (var-get systemPaused)) ERR_UNAUTHORIZED_ACCESS)
    (asserts! (is-some blockTime) ERR_INVALID_TIMESTAMP)
    (asserts! (<= royaltyRate u100) ERR_ROYALTY_LIMIT_EXCEEDED)
    (asserts! (is-eq (len contentHash) u32) ERR_INVALID_DATA_HASH)
    
    ;; Validate input data
    (asserts! (validate-metadata-location metadataLocation) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyDomain) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyKingdom) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyPhylum) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyClass) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyOrder) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyFamily) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyGenus) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomySpecies) ERR_EMPTY_STRING)
    (asserts! (validate-string-1024 geneticSequence) ERR_EMPTY_STRING)
    (asserts! (validate-molecular-mass molecularMass) ERR_INVALID_MOLECULAR_MASS)
    (asserts! (validate-string-512 structuralData) ERR_EMPTY_STRING)
    (asserts! (validate-timestamp collectionDate) ERR_INVALID_DATE)
    (asserts! (validate-string-256 certificationDetails) ERR_EMPTY_STRING)
    
    ;; Mint the Asset
    (try! (nft-mint? scientificAsset nextAssetId tx-sender))
    
    ;; Store the Asset data
    (map-set scientificAssetRegistry nextAssetId {
      holder: tx-sender,
      originator: tx-sender,
      metadataLocation: metadataLocation,
      contentHash: contentHash,
      createdAt: (default-to u0 blockTime),
      modifiedAt: (default-to u0 blockTime),
      metadataLocked: false,
      royaltyRate: royaltyRate
    })
    
    ;; Store the taxonomic classification data
    (map-set taxonomyRegistry nextAssetId {
      taxonomyDomain: taxonomyDomain,
      taxonomyKingdom: taxonomyKingdom,
      taxonomyPhylum: taxonomyPhylum,
      taxonomyClass: taxonomyClass,
      taxonomyOrder: taxonomyOrder,
      taxonomyFamily: taxonomyFamily,
      taxonomyGenus: taxonomyGenus,
      taxonomySpecies: taxonomySpecies
    })
    
    ;; Store the scientific measurement data
    (map-set scientificMeasurements nextAssetId {
      geneticSequence: geneticSequence,
      molecularMass: molecularMass,
      structuralData: structuralData,
      collectionDate: collectionDate,
      certificationDetails: certificationDetails
    })
    
    ;; Update the current Asset ID
    (var-set currentAssetId nextAssetId)
    
    (ok nextAssetId)
  )
)

(define-public (transferAsset (assetId uint) (newHolder principal))
  (begin
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Validate recipient
    (asserts! (validate-recipient newHolder) ERR_INVALID_PARAMETER)
    
    ;; Transfer the Asset
    (try! (nft-transfer? scientificAsset assetId tx-sender newHolder))
    
    ;; Update the holder in the data map
    (let ((assetData (unwrap! (map-get? scientificAssetRegistry assetId) ERR_ASSET_NOT_FOUND))
          (blockTime (get-block-info? time (- block-height u1))))
      
      (map-set scientificAssetRegistry assetId (merge assetData {
        holder: newHolder,
        modifiedAt: (default-to u0 blockTime)
      }))
    )
    
    (ok true)
  )
)

(define-public (updateAssetMetadata (assetId uint) (newMetadataLocation (string-utf8 256)))
  (let ((assetData (unwrap! (map-get? scientificAssetRegistry assetId) ERR_ASSET_NOT_FOUND))
        (blockTime (get-block-info? time (- block-height u1))))
    
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Check if metadata is locked
    (asserts! (not (get metadataLocked assetData)) ERR_METADATA_LOCKED)
    
    ;; Validate new metadata location
    (asserts! (validate-metadata-location newMetadataLocation) ERR_EMPTY_STRING)
    
    ;; Update the metadata
    (map-set scientificAssetRegistry assetId (merge assetData {
      metadataLocation: newMetadataLocation,
      modifiedAt: (default-to u0 blockTime)
    }))
    
    (ok true)
  )
)

(define-public (updateTaxonomyData (assetId uint)
                                  (taxonomyDomain (string-utf8 64))
                                  (taxonomyKingdom (string-utf8 64))
                                  (taxonomyPhylum (string-utf8 64))
                                  (taxonomyClass (string-utf8 64))
                                  (taxonomyOrder (string-utf8 64))
                                  (taxonomyFamily (string-utf8 64))
                                  (taxonomyGenus (string-utf8 64))
                                  (taxonomySpecies (string-utf8 64)))
  (begin
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Validate taxonomy data
    (asserts! (validate-taxonomy-field taxonomyDomain) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyKingdom) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyPhylum) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyClass) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyOrder) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyFamily) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomyGenus) ERR_EMPTY_STRING)
    (asserts! (validate-taxonomy-field taxonomySpecies) ERR_EMPTY_STRING)
    
    ;; Update the classification data
    (map-set taxonomyRegistry assetId {
      taxonomyDomain: taxonomyDomain,
      taxonomyKingdom: taxonomyKingdom,
      taxonomyPhylum: taxonomyPhylum,
      taxonomyClass: taxonomyClass,
      taxonomyOrder: taxonomyOrder,
      taxonomyFamily: taxonomyFamily,
      taxonomyGenus: taxonomyGenus,
      taxonomySpecies: taxonomySpecies
    })
    
    (ok true)
  )
)

(define-public (updateScientificMeasurements (assetId uint)
                                             (geneticSequence (string-utf8 1024))
                                             (molecularMass uint)
                                             (structuralData (string-utf8 512))
                                             (collectionDate uint)
                                             (certificationDetails (string-utf8 256)))
  (begin
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Validate scientific data
    (asserts! (validate-string-1024 geneticSequence) ERR_EMPTY_STRING)
    (asserts! (validate-molecular-mass molecularMass) ERR_INVALID_MOLECULAR_MASS)
    (asserts! (validate-string-512 structuralData) ERR_EMPTY_STRING)
    (asserts! (validate-timestamp collectionDate) ERR_INVALID_DATE)
    (asserts! (validate-string-256 certificationDetails) ERR_EMPTY_STRING)
    
    ;; Update the scientific measurement data
    (map-set scientificMeasurements assetId {
      geneticSequence: geneticSequence,
      molecularMass: molecularMass,
      structuralData: structuralData,
      collectionDate: collectionDate,
      certificationDetails: certificationDetails
    })
    
    (ok true)
  )
)

(define-public (lockMetadata (assetId uint))
  (let ((assetData (unwrap! (map-get? scientificAssetRegistry assetId) ERR_ASSET_NOT_FOUND)))
    
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Lock the metadata
    (map-set scientificAssetRegistry assetId (merge assetData {
      metadataLocked: true
    }))
    
    (ok true)
  )
)

;; Admin functions
(define-public (updateAdmin (newAdmin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get adminPrincipal)) ERR_UNAUTHORIZED_ACCESS)
    (asserts! (validate-recipient newAdmin) ERR_INVALID_PARAMETER)
    (var-set adminPrincipal newAdmin)
    (ok true)
  )
)

(define-public (toggleSystemStatus)
  (begin
    (asserts! (is-eq tx-sender (var-get adminPrincipal)) ERR_UNAUTHORIZED_ACCESS)
    (var-set systemPaused (not (var-get systemPaused)))
    (ok true)
  )
)

(define-public (destroyAsset (assetId uint))
  (begin
    ;; Check if the Asset exists
    (asserts! (is-some (nft-get-owner? scientificAsset assetId)) ERR_ASSET_NOT_FOUND)
    
    ;; Check if the sender is the holder
    (asserts! (is-eq (unwrap! (nft-get-owner? scientificAsset assetId) ERR_ASSET_NOT_FOUND) tx-sender) ERR_NOT_ASSET_HOLDER)
    
    ;; Destroy the Asset
    (try! (nft-burn? scientificAsset assetId tx-sender))
    
    ;; Clean up data maps
    (map-delete scientificAssetRegistry assetId)
    (map-delete taxonomyRegistry assetId)
    (map-delete scientificMeasurements assetId)
    
    (ok true)
  )
)