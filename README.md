# Snapshot Frontrun Prevention

A blockchain-based system for tracking and mitigating potential frontrunning attacks in decentralized finance (DeFi) transactions using the Stacks blockchain. This solution provides traders and protocols with a mechanism to create transaction snapshots and detect malicious frontrunning attempts.

## Overview

The Snapshot Frontrun Prevention system creates an immutable record of transaction intentions on the Stacks blockchain. It addresses critical challenges in DeFi trading:

- Detect potential frontrunning attempts
- Create verifiable transaction snapshots
- Provide a deterrent mechanism against malicious trading strategies
- Enable transparent transaction verification

Key features:
- Transaction snapshot creation
- Frontrun attempt tracking
- Cryptographic verification of transaction details
- Transparent trading intent logging

## Architecture

The system consists of a single smart contract that manages transaction snapshots and frontrunning detection. The architecture follows a secure, trader-centric model where:

1. Traders create immutable transaction snapshots
2. Each snapshot is cryptographically verifiable
3. Potential frontrunning attempts are tracked and logged

```mermaid
graph TD
    A[Trader] -->|Creates| B[Transaction Snapshot]
    B -->|Generates| C[Verification Hash]
    C -->|Stored on| D[Blockchain]
    D -->|Monitors| E[Potential Frontrun Attempts]
    E -->|Alerts| A
```

## Contract Documentation

### snapshot-frontrun

The main contract handling transaction snapshot and frontrunning prevention.

#### Data Storage
- `transaction-snapshots`: Stores detailed transaction snapshots
- `frontrun-attempts`: Tracks potential malicious trading activities
- `trader-snapshots`: Manages snapshot count per trader

#### Access Control
- Traders can create their own transaction snapshots
- Snapshots are immutable once recorded
- Limited number of snapshots per trader
- Transparent tracking of potential frontrunning

## Getting Started

### Prerequisites
- Clarinet
- Stacks wallet
- NestNode system ID

### Installation

1. Clone the repository
2. Install dependencies with Clarinet
```bash
clarinet integrate
```

### Basic Usage

1. Register your NestNode:
```clarity
(contract-call? .home-iot-logger register-nest-node "your-nest-node-id")
```

2. Register an IoT device:
```clarity
(contract-call? .home-iot-logger register-device "device-id" "Living Room Camera" "security-camera")
```

3. Log device activity:
```clarity
(contract-call? .home-iot-logger log-device-activity "device-id" u1234567890 0x... 0x...)
```

## Function Reference

### Registration Functions

```clarity
(register-nest-node (nest-node-id (string-ascii 64)))
```
Registers a new NestNode system for the homeowner.

```clarity
(register-device (device-id (string-ascii 64)) (device-name (string-ascii 64)) (device-type (string-ascii 32)))
```
Registers a new IoT device to the homeowner's network.

### Logging Functions

```clarity
(log-device-activity (device-id (string-ascii 64)) (timestamp uint) (action-hash (buff 32)) (attestation-hash (buff 32)))
```
Records an activity attestation for a device.

### Query Functions

```clarity
(get-nest-node-info (owner principal))
(get-device-info (owner principal) (device-id (string-ascii 64)))
(get-owner-devices (owner principal))
(get-activity-log (owner principal) (device-id (string-ascii 64)) (timestamp uint))
```

### Verification Functions

```clarity
(verify-activity-attestation (owner principal) (device-id (string-ascii 64)) (timestamp uint) (provided-attestation-hash (buff 32)))
(was-device-active (owner principal) (device-id (string-ascii 64)) (timestamp uint))
```

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```bash
clarinet deploy
```

## Security Considerations

### Limitations
- Maximum 100 devices per owner
- Activity logs are permanent and cannot be deleted
- Only hash-based attestations are stored on-chain

### Best Practices
- Generate strong, unique device IDs
- Securely store off-chain activity details
- Regularly verify activity attestations
- Keep NestNode credentials secure
- Implement proper hash generation for attestations

### Privacy
- No sensitive device data is stored on-chain
- Only cryptographic hashes are recorded
- Device activities can only be verified with knowledge of the original data