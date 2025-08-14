# SciAsset Smart Contract

## Overview

SciAsset is a Clarity smart contract designed for creating and managing NFTs (Non-Fungible Tokens) that represent scientific specimens and research data. This contract enables researchers, institutions, and collectors to tokenize biological data, taxonomic classifications, and scientific measurements as unique digital assets on the Stacks blockchain.

## Features

### Core Functionality
- **Asset Creation**: Mint NFTs representing scientific specimens with comprehensive metadata
- **Ownership Management**: Transfer assets between principals with full ownership verification
- **Metadata Management**: Update asset metadata with lockable/immutable options
- **Scientific Data Storage**: Store taxonomic classifications and measurement data on-chain
- **Royalty System**: Built-in royalty mechanism for creators (0-100%)
- **Asset Destruction**: Burn assets and clean up associated data

### Data Categories

**Basic Asset Information:**
- Holder/Owner and Original Creator
- Metadata URI and Content Hash
- Creation and Modification Timestamps
- Royalty Percentage
- Metadata Lock Status

**Taxonomic Classification:**
- Domain, Kingdom, Phylum, Class
- Order, Family, Genus, Species

**Scientific Measurements:**
- Genetic Sequence (up to 1024 characters)
- Molecular Mass
- Structural Data (up to 512 characters)
- Collection Date
- Laboratory Certification Details

## Contract Architecture

### Error Codes
- `ERR_UNAUTHORIZED_ACCESS (u100)` - Access denied
- `ERR_ASSET_EXISTS (u101)` - Asset already exists
- `ERR_ASSET_NOT_FOUND (u102)` - Asset does not exist
- `ERR_NOT_ASSET_HOLDER (u103)` - Caller is not the asset owner
- `ERR_METADATA_LOCKED (u104)` - Metadata is frozen
- `ERR_INVALID_TIMESTAMP (u105)` - Invalid timestamp
- `ERR_INVALID_DATA_HASH (u106)` - Invalid content hash
- `ERR_ROYALTY_LIMIT_EXCEEDED (u107)` - Royalty exceeds 100%
- `ERR_INVALID_PARAMETER (u108)` - Invalid input parameter
- `ERR_EMPTY_STRING (u109)` - Empty string provided
- `ERR_INVALID_MOLECULAR_MASS (u110)` - Invalid molecular mass
- `ERR_INVALID_DATE (u111)` - Invalid date

### Data Storage
The contract uses three main data maps:
- `scientificAssetRegistry`: Core asset information
- `taxonomyRegistry`: Biological classification data
- `scientificMeasurements`: Scientific measurement data

## Public Functions

### Asset Management

#### `createAsset`
Mints a new scientific asset NFT with complete scientific data.

**Parameters:**
- `metadataLocation`: URI pointing to off-chain metadata
- `contentHash`: 32-byte hash of the scientific data
- `royaltyRate`: Royalty percentage (0-100)
- Taxonomic fields: domain, kingdom, phylum, class, order, family, genus, species
- Scientific data: genetic sequence, molecular mass, structural data, collection date, certification

**Returns:** Asset ID of the newly created NFT

#### `transferAsset`
Transfers ownership of an asset to a new holder.

**Parameters:**
- `assetId`: ID of the asset to transfer
- `newHolder`: Principal address of the new owner

#### `destroyAsset`
Burns an asset and removes all associated data.

**Parameters:**
- `assetId`: ID of the asset to destroy

### Data Updates

#### `updateAssetMetadata`
Updates the metadata URI of an asset (only if not locked).

#### `updateTaxonomyData`
Updates the taxonomic classification information.

#### `updateScientificMeasurements`
Updates the scientific measurement data.

#### `lockMetadata`
Permanently locks the metadata URI, preventing further updates.

### Read-Only Functions

#### `getAssetHolder`
Returns the current holder of an asset.

#### `getCurrentAssetId`
Returns the ID of the most recently created asset.

#### `getAssetMetadata`
Returns the metadata URI of an asset.

#### `getTaxonomyInfo`
Returns the complete taxonomic classification data.

#### `getScientificData`
Returns the scientific measurement data.

## Administrative Functions

### `updateAdmin`
Changes the contract administrator (only callable by current admin).

### `toggleSystemStatus`
Pauses or unpauses the contract (only callable by admin).

## Usage Example

```clarity
;; Create a new scientific asset
(contract-call? .sci-asset createAsset
  "https://metadata.example.com/specimen-001"
  0x1234567890abcdef1234567890abcdef12345678
  u10  ;; 10% royalty
  "Eukaryota"
  "Animalia" 
  "Chordata"
  "Mammalia"
  "Primates"
  "Hominidae"
  "Homo"
  "sapiens"
  "ATCGATCGATCG..."
  u75000
  "Alpha helix structure..."
  u1640995200
  "Lab Cert #12345")

;; Transfer the asset
(contract-call? .sci-asset transferAsset u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Security Features

- **Owner Validation**: All modification functions verify caller ownership
- **Input Validation**: Comprehensive validation for all parameters
- **Metadata Locking**: Prevents unauthorized metadata changes
- **Admin Controls**: System-wide pause functionality
- **Data Integrity**: Hash verification and timestamp validation

## Deployment Requirements

- Stacks blockchain environment
- Clarity smart contract runtime
- Sufficient STX tokens for deployment and transactions
