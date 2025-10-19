# Carbon Index

A Clarity smart contract for tracking weighted indices of carbon credit types and market performance on the Stacks blockchain. This contract enables the creation and management of carbon credit portfolios with dynamic weighting, price tracking, and historical data snapshots.

## Overview

The Carbon Index contract provides a decentralized solution for managing and tracking various carbon credit types within a weighted index structure. It supports real-time price updates, weight adjustments, historical data queries, and comprehensive market performance tracking.

## Features

- **Multi-Type Carbon Credits**: Add and manage multiple carbon credit types with unique identifiers
- **Weighted Index Calculation**: Track weighted indices using basis points (100 = 1%)
- **Price Management**: Update and track carbon credit prices in micro-STX
- **Historical Data**: Store price history and index snapshots at block heights
- **Dynamic Weight Adjustment**: Modify carbon type weights to rebalance the index
- **Active/Inactive States**: Deactivate or reactivate carbon types while maintaining historical data
- **Supply Tracking**: Monitor total supply for each carbon credit type
- **Owner-Only Controls**: Secure administrative functions restricted to contract owner
- **Query Interface**: Read-only functions for accessing current and historical data

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Contract Name**: carbon-index
- **Price Unit**: Micro-STX (1 STX = 1,000,000 micro-STX)
- **Weight Unit**: Basis points (1% = 100 basis points)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd carbon-index
```

2. Navigate to the contract directory:
```bash
cd carbon-index_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Contract Structure

### Data Variables

- `total-index-weight`: Total weight of all active carbon types in basis points
- `last-update-block`: Block height of the last index update
- `index-value`: Current calculated index value
- `next-type-id`: Counter for generating unique carbon type IDs

### Data Maps

**carbon-types**: Stores carbon credit type metadata
- `type-id`: Unique identifier (uint)
- `name`: Carbon type name (max 50 characters)
- `description`: Detailed description (max 200 characters)
- `weight`: Index weight in basis points
- `current-price`: Current price in micro-STX
- `total-supply`: Total available supply
- `active`: Active status (bool)
- `created-at`: Block height when created

**price-history**: Historical price data
- Key: `{ type-id, block-height }`
- Value: `{ price }`

**index-snapshots**: Index state at specific block heights
- Key: `{ block-height }`
- Value: `{ value, total-weight, timestamp }`

## Usage Examples

### Adding a Carbon Credit Type

```clarity
;; Add a new carbon credit type to the index
;; Parameters: name, description, weight (basis points), initial-price (micro-STX)
(contract-call? .carbon-index add-carbon-type
  "VCS-Forest"
  "Verified Carbon Standard forestry credits from tropical reforestation projects"
  u3000  ;; 30% weight
  u5000000  ;; 5 STX per credit
)
```

### Updating Carbon Credit Price

```clarity
;; Update the price of a carbon credit type
;; Parameters: type-id, new-price (micro-STX)
(contract-call? .carbon-index update-price
  u1
  u5500000  ;; 5.5 STX per credit
)
```

### Adjusting Index Weight

```clarity
;; Update the weight of a carbon credit type
;; Parameters: type-id, new-weight (basis points)
(contract-call? .carbon-index update-weight
  u1
  u4000  ;; Change to 40% weight
)
```

### Updating Supply

```clarity
;; Update total supply for a carbon type
;; Parameters: type-id, new-supply
(contract-call? .carbon-index update-supply
  u1
  u1000000  ;; 1 million credits available
)
```

### Deactivating a Carbon Type

```clarity
;; Temporarily remove a carbon type from the index
;; Parameters: type-id
(contract-call? .carbon-index deactivate-carbon-type u1)
```

### Reactivating a Carbon Type

```clarity
;; Restore a deactivated carbon type to the index
;; Parameters: type-id
(contract-call? .carbon-index reactivate-carbon-type u1)
```

### Querying Carbon Type Information

```clarity
;; Get details about a specific carbon credit type
(contract-call? .carbon-index get-carbon-type u1)
```

### Retrieving Current Index Value

```clarity
;; Get the current weighted index value
(contract-call? .carbon-index get-index-value)
```

### Accessing Historical Data

```clarity
;; Get price at a specific block height
(contract-call? .carbon-index get-price-at-block u1 u12345)

;; Get index snapshot at a specific block height
(contract-call? .carbon-index get-index-snapshot u12345)
```

### Checking Index Metadata

```clarity
;; Get total index weight
(contract-call? .carbon-index get-total-weight)

;; Get last update block
(contract-call? .carbon-index get-last-update-block)

;; Get next available type ID
(contract-call? .carbon-index get-next-type-id)

;; Check if an address is the contract owner
(contract-call? .carbon-index is-contract-owner 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions (Owner-Only)

#### add-carbon-type
```clarity
(define-public (add-carbon-type
  (name (string-ascii 50))
  (description (string-ascii 200))
  (weight uint)
  (initial-price uint)
))
```
Adds a new carbon credit type to the index.

**Parameters:**
- `name`: Identifier name for the carbon type
- `description`: Detailed description of the carbon credit
- `weight`: Weight in basis points (must be > 0)
- `initial-price`: Starting price in micro-STX (must be > 0)

**Returns:** `(ok type-id)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-invalid-weight (u103)`: Weight is zero or invalid
- `err-invalid-price (u104)`: Price is zero or invalid

---

#### update-price
```clarity
(define-public (update-price (type-id uint) (new-price uint)))
```
Updates the current price for a carbon credit type.

**Parameters:**
- `type-id`: ID of the carbon type to update
- `new-price`: New price in micro-STX (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Carbon type does not exist
- `err-invalid-price (u104)`: Price is zero or invalid
- `err-invalid-carbon-type (u105)`: Carbon type is not active

---

#### update-weight
```clarity
(define-public (update-weight (type-id uint) (new-weight uint)))
```
Adjusts the index weight for a carbon credit type.

**Parameters:**
- `type-id`: ID of the carbon type to update
- `new-weight`: New weight in basis points (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Carbon type does not exist
- `err-invalid-weight (u103)`: Weight is zero or invalid
- `err-invalid-carbon-type (u105)`: Carbon type is not active

---

#### deactivate-carbon-type
```clarity
(define-public (deactivate-carbon-type (type-id uint)))
```
Removes a carbon type from active index calculations.

**Parameters:**
- `type-id`: ID of the carbon type to deactivate

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Carbon type does not exist
- `err-invalid-carbon-type (u105)`: Carbon type is already inactive

---

#### reactivate-carbon-type
```clarity
(define-public (reactivate-carbon-type (type-id uint)))
```
Restores a deactivated carbon type to the index.

**Parameters:**
- `type-id`: ID of the carbon type to reactivate

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Carbon type does not exist
- `err-invalid-carbon-type (u105)`: Carbon type is already active

---

#### update-supply
```clarity
(define-public (update-supply (type-id uint) (new-supply uint)))
```
Updates the total supply for a carbon credit type.

**Parameters:**
- `type-id`: ID of the carbon type to update
- `new-supply`: New total supply amount

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Carbon type does not exist
- `err-invalid-carbon-type (u105)`: Carbon type is not active

---

### Read-Only Functions

#### get-carbon-type
```clarity
(define-read-only (get-carbon-type (type-id uint)))
```
Retrieves complete information about a carbon credit type.

**Returns:** Optional map with carbon type data or `none` if not found

---

#### get-index-value
```clarity
(define-read-only (get-index-value))
```
Gets the current weighted index value.

**Returns:** `(ok index-value)`

---

#### get-total-weight
```clarity
(define-read-only (get-total-weight))
```
Returns the total weight of all active carbon types.

**Returns:** `(ok total-weight)`

---

#### get-last-update-block
```clarity
(define-read-only (get-last-update-block))
```
Gets the block height of the last index update.

**Returns:** `(ok block-height)`

---

#### get-price-at-block
```clarity
(define-read-only (get-price-at-block (type-id uint) (height uint)))
```
Retrieves historical price data for a carbon type at a specific block.

**Returns:** Optional map with price data or `none` if not found

---

#### get-index-snapshot
```clarity
(define-read-only (get-index-snapshot (height uint)))
```
Gets the index state snapshot at a specific block height.

**Returns:** Optional map with snapshot data or `none` if not found

---

#### get-next-type-id
```clarity
(define-read-only (get-next-type-id))
```
Returns the next available carbon type ID.

**Returns:** `(ok next-type-id)`

---

#### is-contract-owner
```clarity
(define-read-only (is-contract-owner (caller principal)))
```
Checks if a given principal is the contract owner.

**Returns:** `(ok true/false)`

---

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .carbon-index get-index-value)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Review the deployment plan carefully:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

**Important**: Ensure you have sufficient STX for deployment fees and thoroughly test on testnet before mainnet deployment.

## Security Notes

### Access Control

- All administrative functions (`add-carbon-type`, `update-price`, `update-weight`, `deactivate-carbon-type`, `reactivate-carbon-type`, `update-supply`) are restricted to the contract owner
- The contract owner is set to `tx-sender` at deployment and cannot be changed
- Ensure the deploying account is a secure, properly managed wallet

### Input Validation

- All price inputs must be greater than zero to prevent invalid market data
- All weight inputs must be greater than zero to maintain index integrity
- Carbon types must exist and be in the correct state (active/inactive) for operations

### Data Integrity

- Price history is immutable once recorded at a block height
- Index snapshots create an audit trail of all index changes
- Deactivated carbon types maintain their historical data but are excluded from index calculations

### Best Practices

1. **Owner Key Security**: Store the contract owner private key in a hardware wallet or secure key management system
2. **Price Updates**: Implement off-chain price oracles with validation before updating on-chain prices
3. **Weight Rebalancing**: Plan weight adjustments carefully as they affect the entire index calculation
4. **Testing**: Thoroughly test all operations on devnet and testnet before production use
5. **Monitoring**: Track `last-update-block` to ensure the index is updated regularly
6. **Backup**: Maintain off-chain records of all carbon types and their configurations

### Known Limitations

- The `calculate-index-value` function currently returns a placeholder value (u100000000)
- Production implementation requires a proper weighted calculation algorithm that iterates through all active carbon types
- No built-in price oracle integration; prices must be manually updated by the contract owner
- Total weight is not capped; ensure weights sum appropriately for intended index behavior

### Audit Recommendations

Before production deployment, consider:
- Professional smart contract audit
- Implementing automated price feeds
- Adding multi-signature requirements for critical operations
- Implementing time-locks for major configuration changes
- Adding emergency pause functionality

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Caller is not the contract owner |
| u101 | err-not-found | Carbon type does not exist |
| u102 | err-already-exists | Carbon type already exists (reserved) |
| u103 | err-invalid-weight | Weight is zero or invalid |
| u104 | err-invalid-price | Price is zero or invalid |
| u105 | err-invalid-carbon-type | Carbon type is in invalid state |

## Contributing

Contributions are welcome. Please ensure:
- All changes include appropriate tests
- Code follows Clarity best practices
- Documentation is updated accordingly
- Changes are tested on devnet and testnet

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For questions, issues, or contributions, please open an issue in the project repository.
