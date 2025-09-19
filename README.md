# CryptoAdoption

A synthetic assets smart contract tracking cryptocurrency mainstream adoption and institutional investment on the Stacks blockchain.

## Overview

CryptoAdoption is a comprehensive Clarity smart contract that tracks and incentivizes cryptocurrency adoption through verifiable metrics and synthetic asset tokens. The contract enables authorized reporters to submit adoption metrics, institutional investment data, and provides a robust oracle system for verification. Users are rewarded with ADOPT tokens based on verified adoption milestones.

## Features

### 🚀 Core Functionality
- **Adoption Metrics Tracking**: Monitor various cryptocurrency adoption metrics including daily active users, institutional adoption, merchant acceptance, and regulatory clarity
- **Institutional Investment Monitoring**: Track and verify institutional cryptocurrency investments
- **Synthetic Asset Tokens (ADOPT)**: SIP-010 compliant fungible tokens representing adoption milestones
- **Oracle-Based Verification**: Secure verification system for all reported metrics and investments
- **Historical Data Storage**: Comprehensive tracking of metric history with timestamps and block heights

### 🔐 Security Features
- **Role-Based Access Control**: Separate permissions for contract owner, oracle, and authorized reporters
- **Emergency Controls**: Contract pause/unpause functionality for emergency situations
- **Input Validation**: Comprehensive validation for all metric reports and investment data
- **Supply Cap**: Maximum token supply limit to prevent inflation

### 📊 Data Management
- **Multi-Metric Support**: Support for various adoption metric types
- **Investment Tracking**: Detailed institutional investment records with asset type classification
- **Verification Status**: Track verification status for all reported data
- **Time-Series Data**: Historical metric tracking with indexing for analysis

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: ADOPT
- **Token Decimals**: 6
- **Maximum Supply**: 100,000,000 ADOPT tokens

### Contract Architecture

```
CryptoAdoption.clar
├── Token Management (SIP-010)
├── Adoption Metrics System
├── Institutional Investment Tracking
├── Oracle Verification System
├── Role-Based Access Control
└── Emergency Controls
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- Node.js (v16 or higher)
- NPM or Yarn

### Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd CryptoAdoption
   ```

2. **Install dependencies**:
   ```bash
   cd CryptoAdoption_contract
   npm install
   ```

3. **Run tests**:
   ```bash
   npm test
   ```

4. **Run tests with coverage**:
   ```bash
   npm run test:report
   ```

5. **Watch mode for development**:
   ```bash
   npm run test:watch
   ```

## Usage Examples

### Initialize Contract
```clarity
;; Initialize the contract (only owner)
(contract-call? .CryptoAdoption initialize)
```

### Add Authorized Reporter
```clarity
;; Add a new authorized reporter (only owner)
(contract-call? .CryptoAdoption add-reporter 'SP1HTBVD3JG9C05J7HDJKDYR7QM4K5R5DH0JMVPW)
```

### Report Adoption Metric
```clarity
;; Report daily active users metric (authorized reporters only)
(contract-call? .CryptoAdoption report-adoption-metric "daily-active-users" u1500000)
```

### Report Institutional Investment
```clarity
;; Report institutional investment (authorized reporters only)
(contract-call? .CryptoAdoption report-institutional-investment
  "MicroStrategy"
  u500000000
  "BTC")
```

### Verify Metrics
```clarity
;; Verify a reported metric (oracle only)
(contract-call? .CryptoAdoption verify-metric "daily-active-users" u1699123200)
```

### Mint Adoption Tokens
```clarity
;; Mint tokens based on verified metrics (oracle only)
(contract-call? .CryptoAdoption mint-adoption-tokens
  'SP1HTBVD3JG9C05J7HDJKDYR7QM4K5R5DH0JMVPW
  u1000000)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions
- `initialize()` - Initialize contract with deployer as owner and oracle
- `set-oracle(new-oracle)` - Set new oracle address (owner only)
- `add-reporter(reporter)` - Add authorized metric reporter (owner only)
- `remove-reporter(reporter)` - Remove authorized reporter (owner only)
- `pause-contract()` - Emergency pause contract (owner only)
- `unpause-contract()` - Resume contract operations (owner only)

#### Reporting Functions
- `report-adoption-metric(metric-type, value)` - Report adoption metric (authorized reporters)
- `report-institutional-investment(institution, amount, asset)` - Report institutional investment (authorized reporters)

#### Verification Functions
- `verify-metric(metric-type, timestamp)` - Verify reported metric (oracle only)
- `verify-investment(institution, investment-id)` - Verify institutional investment (oracle only)

#### Token Functions
- `mint-adoption-tokens(recipient, amount)` - Mint ADOPT tokens (oracle only)
- `transfer(amount, sender, recipient)` - Transfer ADOPT tokens

### Read-Only Functions

#### Data Retrieval
- `get-adoption-metric(metric-type, timestamp)` - Get specific adoption metric
- `get-institutional-investment(institution, investment-id)` - Get investment details
- `get-metric-history(metric-type, index)` - Get historical metric data
- `get-balance(account)` - Get ADOPT token balance
- `get-total-supply()` - Get total token supply

#### Status Checks
- `is-contract-active()` - Check if contract is active
- `get-oracle-address()` - Get current oracle address
- `is-authorized-reporter(address)` - Check reporter authorization
- `get-metric-index(metric-type)` - Get current metric index
- `get-next-investment-id()` - Get next investment ID

#### SIP-010 Compliance
- `get-name()` - Token name: "CryptoAdoption Token"
- `get-symbol()` - Token symbol: "ADOPT"
- `get-decimals()` - Token decimals: 6
- `get-token-uri()` - Token metadata URI

### Supported Metric Types
- `"daily-active-users"` - Daily active cryptocurrency users
- `"institutional-adoption"` - Institutional adoption metrics
- `"merchant-acceptance"` - Merchant acceptance rates
- `"regulatory-clarity"` - Regulatory clarity index

## Deployment Guide

### Local Development (Devnet)
```bash
cd CryptoAdoption_contract
clarinet console
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy contract:
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

### Post-Deployment Steps
1. Call `initialize()` function
2. Set up authorized reporters
3. Configure oracle address if different from deployer
4. Test basic functionality with small amounts

## Security Considerations

### Access Controls
- **Owner Privileges**: Contract initialization, reporter management, emergency controls
- **Oracle Privileges**: Metric verification, token minting
- **Reporter Privileges**: Metric and investment reporting
- **User Privileges**: Token transfers

### Security Best Practices
- All metric reports require verification before token minting
- Supply cap prevents unlimited token inflation
- Emergency pause functionality for critical situations
- Input validation on all public functions
- Role separation prevents single point of failure

### Audit Recommendations
- Thoroughly test all edge cases before mainnet deployment
- Implement multi-signature for owner operations in production
- Consider time-locks for critical parameter changes
- Regular security audits for production deployments

### Known Limitations
- Metric verification is centralized through oracle
- Contract owner has significant privileges
- No built-in slashing mechanism for false reports

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR_OWNER_ONLY | Function restricted to contract owner |
| 101 | ERR_INSUFFICIENT_BALANCE | Insufficient token balance |
| 102 | ERR_INVALID_AMOUNT | Invalid amount provided |
| 103 | ERR_METRIC_NOT_FOUND | Requested metric not found |
| 104 | ERR_UNAUTHORIZED | Unauthorized access attempt |
| 105 | ERR_INVALID_METRIC | Invalid metric data |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add comprehensive tests
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please:
- Create an issue in the GitHub repository
- Join our community discussions
- Review the documentation thoroughly before reporting bugs

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security audits and testing before deploying to mainnet. The developers are not responsible for any loss of funds or security vulnerabilities.