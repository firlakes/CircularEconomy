# CircularEconomy

A comprehensive synthetic assets smart contract platform providing exposure to the waste-to-energy and recycling industries on the Stacks blockchain.

## Overview

CircularEconomy enables users to invest in and trade synthetic assets representing waste-to-energy operations and recycling facilities. The platform facilitates the creation of tokenized exposure to the circular economy while tracking real-world environmental impact metrics.

## Features

### Core Functionality
- **Synthetic Asset Creation**: Create tokenized representations of waste-to-energy and recycling operations
- **Asset Trading**: Buy and sell synthetic assets with automated pricing and fee management
- **Facility Registration**: Register and verify waste-to-energy facilities and recycling centers
- **Performance Tracking**: Monitor and record environmental impact metrics
- **Staking System**: Stake synthetic assets to earn rewards based on facility performance
- **Price History**: Comprehensive price tracking and historical data storage

### Environmental Impact Tracking
- **Waste-to-Energy Facilities**: Track capacity, efficiency ratings, energy output, and carbon offset
- **Recycling Centers**: Monitor materials processed, recovery rates, and environmental impact scores
- **Performance Metrics**: Real-time efficiency, output, and environmental benefit measurements

### Token Economy
- **CE Token**: Platform utility token for governance and rewards
- **Fee Structure**: 1% platform fee on all transactions
- **Treasury Management**: Automated fee collection and treasury balance tracking

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

#### Core Data Structures
- `synthetic-assets`: Asset definitions with pricing and performance data
- `asset-balances`: User holdings for each synthetic asset
- `wte-facilities`: Waste-to-energy facility registry
- `recycling-centers`: Recycling center registry
- `performance-metrics`: Facility performance tracking
- `price-history`: Historical pricing data
- `user-stakes`: Staking positions and rewards

#### Error Codes
- `u100`: Owner-only operation
- `u101`: Asset/facility not found
- `u102`: Insufficient balance
- `u103`: Invalid amount
- `u104`: Asset/facility already exists
- `u105`: Unauthorized operation
- `u106`: Invalid price

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0
- [Node.js](https://nodejs.org/) >= 18.0
- [TypeScript](https://www.typescriptlang.org/) >= 5.0

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd CircularEconomy
```

2. Navigate to the contract directory:
```bash
cd CircularEconomy_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize the Contract
```clarity
(contract-call? .CircularEconomy initialize)
```

### Create a Synthetic Asset
```clarity
(contract-call? .CircularEconomy create-synthetic-asset
    "WTE-Energy-Index"
    "WTE-IDX"
    u1000000      ;; 1M tokens initial supply
    u1000000      ;; 1 STX initial price
    "waste-to-energy"
    u10000)       ;; 1x performance multiplier
```

### Register a Waste-to-Energy Facility
```clarity
(contract-call? .CircularEconomy register-wte-facility
    u1                          ;; facility-id
    "Green Energy Plant"        ;; name
    "San Francisco, CA"         ;; location
    u1000                       ;; capacity (tons/day)
    u8500)                      ;; efficiency rating (85%)
```

### Buy Synthetic Assets
```clarity
(contract-call? .CircularEconomy buy-synthetic-asset
    u1          ;; asset-id
    u100)       ;; amount
```

### Stake Assets for Rewards
```clarity
(contract-call? .CircularEconomy stake-assets
    u1          ;; asset-id
    u50)        ;; amount to stake
```

## Contract Functions Documentation

### Public Functions

#### Asset Management
- `initialize()`: Initialize contract with platform tokens
- `create-synthetic-asset(name, symbol, supply, price, category, multiplier)`: Create new synthetic asset
- `buy-synthetic-asset(asset-id, amount)`: Purchase synthetic asset tokens
- `sell-synthetic-asset(asset-id, amount)`: Sell synthetic asset tokens
- `update-asset-price(asset-id, price)`: Update asset price (owner only)

#### Facility Management
- `register-wte-facility(id, name, location, capacity, efficiency)`: Register waste-to-energy facility
- `register-recycling-center(id, name, location, recovery-rate)`: Register recycling center
- `update-performance-metrics(type, id, efficiency, output, benefit)`: Update facility metrics

#### Staking
- `stake-assets(asset-id, amount)`: Stake synthetic assets for rewards

### Read-Only Functions

#### Asset Queries
- `get-synthetic-asset(asset-id)`: Get asset details
- `get-asset-balance(asset-id, user)`: Get user's asset balance
- `get-total-assets()`: Get total number of assets created
- `get-price-history(asset-id, timestamp)`: Get historical price data

#### Facility Queries
- `get-wte-facility(facility-id)`: Get waste-to-energy facility data
- `get-recycling-center(center-id)`: Get recycling center data
- `get-performance-metrics(type, id, period)`: Get facility performance data

#### Platform Queries
- `get-platform-fee-rate()`: Get current platform fee rate
- `get-treasury-balance()`: Get treasury balance
- `get-ce-token-balance(user)`: Get user's CE token balance
- `get-user-stake(user, asset-id)`: Get user's staking information

## Deployment Guide

### Local Development (Devnet)
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Initialize the contract:
```clarity
(contract-call? .CircularEconomy initialize)
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply -p testnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply -p mainnet
```

## Security Considerations

### Access Control
- Contract owner has exclusive rights to create synthetic assets and update prices
- Facility operators can update their own facility metrics
- All financial operations include proper balance checks

### Safety Measures
- Input validation for all parameters
- Overflow protection using safe arithmetic
- Rate limiting through efficiency rating caps (≤100%)
- Asset existence verification before operations

### Best Practices
- Regular auditing of facility performance metrics
- Monitoring of price feed updates
- Treasury balance management
- Staking reward calculations validation

### Known Limitations
- Price oracle dependency (manual price updates by owner)
- Centralized asset creation (owner-only)
- Simplified reward calculation mechanism
- No slashing mechanism for underperforming facilities

## Testing

Run the comprehensive test suite:
```bash
npm test
```

For coverage reports:
```bash
npm run test:report
```

For continuous testing during development:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request

## License

ISC License - see LICENSE file for details

## Support

For technical support or questions about the CircularEconomy platform, please refer to the official documentation or submit an issue in the repository.

---

**Disclaimer**: This smart contract is designed for educational and demonstration purposes. Ensure thorough testing and auditing before production deployment.