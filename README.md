# CreatorEconomy

CreatorEconomy is a synthetic assets smart contract for tracking influencer platforms and content monetization trends on the Stacks blockchain.

## Overview

The CreatorEconomy smart contract enables the creation and trading of synthetic assets that track the performance of influencer platforms, content creators, and monetization trends in the creator economy. Built with Clarity, this contract provides a decentralized infrastructure for representing and trading exposure to creator economy metrics.

## Features

### Core Functionality
- **Platform Registration**: Register and manage influencer platforms with comprehensive metrics
- **Creator Management**: Track individual content creators with follower counts, engagement rates, and revenue data
- **Synthetic Assets**: Create tokenized representations of platform and creator performance
- **Trading System**: Buy and sell synthetic assets representing creator economy exposure
- **Performance Metrics**: Calculate creator performance scores based on multiple factors
- **Real-time Updates**: Update creator metrics and asset prices dynamically

### Key Metrics Tracked
- Follower counts and growth
- Engagement rates (in basis points)
- Monthly revenue figures
- Content categories
- Platform-specific data
- Market capitalization of synthetic assets
- Trading volume analytics

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Platforms
```clarity
{
  name: string-ascii 64,
  creator: principal,
  total-creators: uint,
  total-revenue: uint,
  avg-engagement-rate: uint,
  is-active: bool,
  created-at: uint
}
```

#### Creators
```clarity
{
  name: string-ascii 64,
  platform-id: uint,
  follower-count: uint,
  engagement-rate: uint,
  monthly-revenue: uint,
  content-category: string-ascii 32,
  is-verified: bool,
  created-at: uint
}
```

#### Synthetic Assets
```clarity
{
  name: string-ascii 64,
  symbol: string-ascii 16,
  asset-type: string-ascii 32,
  underlying-id: uint,
  current-price: uint,
  total-supply: uint,
  market-cap: uint,
  created-at: uint
}
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd CreatorEconomy
```

2. Navigate to the contract directory:
```bash
cd CreatorEconomy_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Register a Platform
```clarity
;; Register a new social media platform
(contract-call? .CreatorEconomy register-platform "TikTok")
```

### Register a Creator
```clarity
;; Register a creator on platform ID 1
(contract-call? .CreatorEconomy register-creator
  "CreatorName"
  u1           ;; platform-id
  u100000      ;; follower-count
  u500         ;; engagement-rate (5% in basis points)
  u5000        ;; monthly-revenue
  "Gaming"     ;; content-category
)
```

### Create Synthetic Asset
```clarity
;; Create a synthetic asset tracking a creator
(contract-call? .CreatorEconomy create-synthetic-asset
  "Creator Token"
  "CRT"
  "creator"
  u1           ;; underlying creator-id
  u1000        ;; initial-price
  u1000000     ;; total-supply
)
```

### Trade Assets
```clarity
;; Buy synthetic assets
(contract-call? .CreatorEconomy buy-asset u1 u100)

;; Sell synthetic assets
(contract-call? .CreatorEconomy sell-asset u1 u50)
```

## Contract Functions

### Public Functions

#### Platform Management
- `register-platform(name)` - Register a new platform (owner only)

#### Creator Management
- `register-creator(name, platform-id, follower-count, engagement-rate, monthly-revenue, content-category)` - Register a new creator
- `update-creator-metrics(creator-id, new-follower-count, new-engagement-rate, new-monthly-revenue)` - Update creator metrics (owner only)

#### Asset Management
- `create-synthetic-asset(name, symbol, asset-type, underlying-id, initial-price, total-supply)` - Create new synthetic asset (owner only)
- `update-asset-price(asset-id, new-price)` - Update asset price (owner only)

#### Trading Functions
- `buy-asset(asset-id, amount)` - Purchase synthetic assets
- `sell-asset(asset-id, amount)` - Sell synthetic assets

### Read-Only Functions

#### Data Retrieval
- `get-platform-info(platform-id)` - Get platform details
- `get-creator-info(creator-id)` - Get creator details
- `get-asset-info(asset-id)` - Get synthetic asset details
- `get-user-holdings(user, asset-id)` - Get user's asset balance

#### Analytics
- `get-total-trading-volume()` - Get total trading volume
- `get-platform-count()` - Get number of registered platforms
- `get-creator-count()` - Get number of registered creators
- `get-asset-count()` - Get number of synthetic assets
- `calculate-creator-score(creator-id)` - Calculate creator performance score

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Caller not authorized for this action |
| 101 | ERR-INVALID-PLATFORM | Platform does not exist |
| 102 | ERR-INVALID-CREATOR | Creator does not exist |
| 103 | ERR-INSUFFICIENT-BALANCE | Insufficient asset balance |
| 104 | ERR-ASSET-NOT-FOUND | Synthetic asset not found |
| 105 | ERR-INVALID-PRICE | Invalid price value |
| 106 | ERR-PLATFORM-ALREADY-EXISTS | Platform already registered |
| 107 | ERR-CREATOR-ALREADY-EXISTS | Creator already registered |

## Deployment Guide

### Local Deployment (Devnet)
```bash
# Start local devnet
clarinet integrate

# Deploy contract
clarinet deploy --devnet
```

### Testnet Deployment
```bash
# Configure testnet settings in settings/Testnet.toml
# Deploy to testnet
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
# Configure mainnet settings in settings/Mainnet.toml
# Deploy to mainnet (ensure thorough testing first)
clarinet deploy --mainnet
```

## Security Considerations

### Access Control
- Contract owner has exclusive rights to:
  - Register platforms
  - Create synthetic assets
  - Update creator metrics
  - Update asset prices

### Data Integrity
- All numeric values are validated for positive amounts
- Platform and creator existence is verified before operations
- Asset balances are checked before sell operations

### Best Practices
- Always verify asset existence before trading
- Check user balances before attempting sales
- Validate all input parameters
- Monitor for unusual trading patterns

### Known Limitations
- Price updates are centralized (owner-only)
- No automated market maker functionality
- No slippage protection
- No time-based restrictions on updates

## Development

### Testing
```bash
# Run contract tests
clarinet test

# Run specific test
clarinet test tests/CreatorEconomy_test.ts
```

### Linting
```bash
# Check contract formatting
clarinet check
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or contributions, please open an issue on the GitHub repository.

---

**Disclaimer**: This smart contract is for educational and experimental purposes. Always conduct thorough testing and security audits before deploying to mainnet with real funds.