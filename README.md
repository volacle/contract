# Oracle Price Feed System

A decentralized oracle system built with Solidity and Foundry for managing cryptocurrency price pairs on Base Sepolia testnet. This project implements a factory pattern to create and manage multiple price oracles with operator-controlled price updates.

## Overview

This oracle system consists of two main smart contracts:
- **Oracle**: Individual price oracle for a single trading pair (e.g., ETH/USD)
- **PairRegistry**: Factory contract that creates and manages multiple oracle instances

The system provides on-chain price feeds with staleness protection, operator access control, and comprehensive event logging.

## Features

- **Factory Pattern**: Create multiple price oracle pairs on-demand
- **Access Control**: Operator-only price updates for data integrity
- **Staleness Protection**: 1-hour price staleness enforcement
- **Event Logging**: Complete price update history via events
- **High Precision**: 8 decimal places for price accuracy
- **Gas Optimized**: Custom errors for efficient gas usage
- **Comprehensive Testing**: Full test coverage with Foundry

## Architecture

### Oracle Contract

The `Oracle.sol` contract represents a single price feed for a trading pair:

```
Oracle (e.g., ETH/USD)
├── Price Storage (8 decimals)
├── Timestamp Tracking
├── Operator Access Control
└── Staleness Validation (1 hour)
```

**Key Functions:**
- `updatePrice(uint256 newPrice)` - Update price (operator only)
- `getLatestPrice()` - Retrieve current price if not stale
- `name()` - Get pair name (e.g., "ETH/USD")
- `getPairInfo()` - Get base, quote, and registry address

### PairRegistry Contract

The `PairRegistry.sol` contract manages the creation and registry of all oracle pairs:

```
PairRegistry
├── Operator Management
├── Pair Creation Factory
├── Pair Information Storage
└── Subscriber Tracking
```

**Key Functions:**
- `requestPair(string base, string quote)` - Create new oracle pair

## Smart Contract Details

### Oracle.sol

Located at: `src/Oracle.sol`

**State Variables:**
- `base` - Base asset symbol (e.g., "ETH")
- `quote` - Quote asset symbol (e.g., "USD")
- `registry` - Parent registry contract address
- `operator` - Address authorized to update prices
- `price` - Current price value (8 decimals)
- `lastUpdate` - Timestamp of last update
- `decimals` - Fixed at 8

**Events:**
- `PriceUpdated(uint256 newPrice, uint256 timestamp)`

**Errors:**
- `Unauthorized()` - Caller is not the operator
- `StalePrice()` - Price is older than 1 hour

### PairRegistry.sol

Located at: `src/Registry.sol`

**State Variables:**
- `operator` - Global operator address for all oracles
- `pairs` - Mapping of pair IDs to pair information
- `subscribers` - Mapping of pair IDs to subscriber addresses

**Struct:**
```solidity
struct PairInfo {
    string base;        // Base asset
    string quote;       // Quote asset
    address oracle;     // Oracle contract address
    address creator;    // Pair creator address
    bool isActive;      // Active status
}
```

**Events:**
- `PairRequested(bytes32 pairId, string base, string quote, address requester)`

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) - Ethereum development toolkit
- [Git](https://git-scm.com/) - Version control
- [Node.js](https://nodejs.org/) (optional, for additional tooling)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd contract
```

2. Install dependencies (Foundry will handle this):
```bash
forge install
```

3. Update git submodules:
```bash
git submodule update --init --recursive
```

## Configuration

### Environment Variables

Create a `.env` file in the project root with the following variables:

```bash
# Deployer private key (without 0x prefix)
PRIVATE_KEY=your_private_key_here

# Base Sepolia RPC URL
BASE_SEPOLIA_RPC_URL=https://sepolia.base.org

# Etherscan API key for contract verification
ETHERSCAN_API_KEY=your_etherscan_api_key

# Operator address (authorized to update prices)
OPERATOR_ADDRESS=0x...
```

### Foundry Configuration

The project uses Solidity 0.8.30 with optimization enabled. Configuration is in `foundry.toml`:

```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc = "0.8.30"
optimizer = true
optimizer_runs = 200
```

## Usage

### Build

Compile the smart contracts:

```bash
forge build
```

### Test

Run the test suite:

```bash
# Run all tests
forge test

# Run with verbose output
forge test -vvv

# Run with gas report
forge test --gas-report
```

### Format

Check and format code:

```bash
# Check formatting
forge fmt --check

# Format code
forge fmt
```

### Deploy

Deploy to Base Sepolia testnet:

```bash
forge script script/Deploy.s.sol:DeployRegistryScript \
  --rpc-url base-sepolia-rpc \
  --broadcast \
  --verify
```

The deployment script will:
1. Deploy the `PairRegistry` contract
2. Create an initial IDRX/IDR oracle pair
3. Output deployment addresses

### Interact with Contracts

After deployment, you can interact with the contracts using cast:

```bash
# Update price (as operator)
cast send <ORACLE_ADDRESS> \
  "updatePrice(uint256)" <PRICE> \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# Get latest price
cast call <ORACLE_ADDRESS> \
  "getLatestPrice()" \
  --rpc-url $BASE_SEPOLIA_RPC_URL

# Get pair name
cast call <ORACLE_ADDRESS> \
  "name()" \
  --rpc-url $BASE_SEPOLIA_RPC_URL

# Create new pair
cast send <REGISTRY_ADDRESS> \
  "requestPair(string,string)" "ETH" "USD" \
  --rpc-url $BASE_SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

## Deployed Contracts

### Base Sepolia Testnet (Chain ID: 84532)

- **PairRegistry**: `0x778fa95781d12bb48ba77d8d0aac242923aa27c5`
- **IDRX/IDR Oracle**: `0xdb0efbfaa65095e0f9fbca83c99bcf02a9a1ac57`

## Development

### Project Structure

```
contract/
├── src/                    # Smart contract source files
│   ├── Oracle.sol         # Oracle contract
│   └── Registry.sol       # Registry contract
├── test/                  # Test files
│   ├── Oracle.t.sol       # Oracle tests
│   ├── Registry.t.sol     # Registry tests
│   └── Deploy.t.sol       # Deployment tests
├── script/                # Deployment scripts
│   └── Deploy.s.sol       # Main deployment script
├── lib/                   # Dependencies
│   ├── forge-std/         # Foundry standard library
│   └── openzeppelin-contracts/  # OpenZeppelin contracts
├── foundry.toml           # Foundry configuration
└── .env                   # Environment variables
```

### Testing Coverage

The project includes comprehensive tests:

- **Oracle Tests** (`test/Oracle.t.sol`):
  - Decimals validation
  - Constructor initialization
  - Pair name formatting
  - Price update functionality
  - Zero price rejection
  - Operator access control
  - Price staleness validation

- **Registry Tests** (`test/Registry.t.sol`):
  - Pair creation
  - Event emission
  - Duplicate pair prevention

- **Deployment Tests** (`test/Deploy.t.sol`):
  - Contract deployment validation

### Gas Optimization

The contracts use several gas optimization techniques:
- Custom errors instead of string revert messages
- Efficient storage layout
- Minimal external calls
- Optimized compiler settings (200 runs)

## Security Considerations

### Current Implementation

- Operator-only access control for price updates
- Price staleness protection (1-hour maximum)
- Zero price rejection
- Deterministic pair ID generation

### Limitations

- No upgradeable proxy pattern
- Single operator (no multi-sig)
- No pausable mechanism
- No price history tracking
- No fee mechanism for updates
- Subscriber functionality not implemented

### Recommendations for Production

1. **Multi-sig Governance**: Replace single operator with multi-sig wallet
2. **Upgradeable Proxies**: Implement proxy pattern for contract upgrades
3. **Emergency Pause**: Add pausable functionality for emergency situations
4. **Price Validation**: Add min/max price bounds and deviation checks
5. **Decentralized Updates**: Consider Chainlink or other decentralized oracle solutions
6. **Time-weighted Average**: Implement TWAP for manipulation resistance
7. **Comprehensive Audit**: Conduct professional security audit before mainnet deployment

## CI/CD

The project includes GitHub Actions workflow for automated testing:

```yaml
# .github/workflows/test.yml
- Format checking (forge fmt)
- Build with size report
- Run all tests with verbose output
```

## Dependencies

- **forge-std**: Foundry standard library for testing and scripting
- **openzeppelin-contracts**: OpenZeppelin contract libraries (available but not currently used)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `forge test`
5. Format code: `forge fmt`
6. Submit a pull request

## License

UNLICENSED - This project is unlicensed and proprietary.

## Resources

- [Foundry Book](https://book.getfoundry.sh/) - Foundry documentation
- [Solidity Docs](https://docs.soliditylang.org/) - Solidity documentation
- [Base Docs](https://docs.base.org/) - Base network documentation
- [OpenZeppelin](https://docs.openzeppelin.com/) - Smart contract libraries

---

Built with Foundry and deployed on Base Sepolia.
