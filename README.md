## Overview

An immutable on-chain philanthropy reputation system that creates verifiable donation records tied to user identities on the Stacks blockchain. This smart contract enables individuals and organizations to build transparent giving histories that persist permanently on-chain.

## Core Concept

The Proof-of-Donation Social Profile creates a permanent, tamper-proof record of charitable contributions. Each donation generates cryptographic proof that becomes part of a user's philanthropic identity, establishing credibility and trust in the charitable ecosystem.

## Key Features

### Donation Recording
- Record donations with recipient details, amounts, and timestamps
- Attach optional metadata (campaign descriptions, categories, notes)
- Generate unique donation IDs for each contribution
- Support multiple donations per user profile

### Profile Management
- Create and update donor profiles with display names and bio information
- Accumulate lifetime donation statistics automatically
- Track total contributions and donation counts per user
- Public visibility of all donation records

### Verification System
- Immutable on-chain proof of every contribution
- Query donations by donor, recipient, or donation ID
- Retrieve complete donation histories
- Verify specific donation claims

### Reputation Metrics
- Automatic calculation of total donated amounts
- Count of verified donations per profile
- Chronological donation history
- Category-based contribution tracking

## Technical Architecture

### Data Structures

**Profile Registry**
- Maps principal addresses to donor profiles
- Stores display name, bio, creation timestamp
- Maintains aggregate statistics (total donated, donation count)

**Donation Records**
- Unique donation ID system
- Links to donor and recipient addresses
- Stores STX amount, timestamp, metadata
- Immutable once recorded

**Category System**
- Predefined donation categories (education, healthcare, environment, etc.)
- Enable filtered queries and specialized analytics

### Smart Contract Functions

**Profile Operations**
- Initialize new donor profile
- Update profile information
- Retrieve profile by principal

**Donation Recording**
- Submit new donation proof
- Validate donation data
- Update aggregate statistics
- Emit donation event

**Query Functions**
- Get donations by donor
- Get donations by recipient
- Get specific donation by ID
- Retrieve total donation count
- Check if user has profile

## Use Cases

### Individual Donors
Build a verifiable track record of charitable giving to establish reputation in decentralized communities and access donor-exclusive benefits.

### Charitable Organizations
Verify donor claims and provide transparent proof of received contributions, increasing trust and accountability.

### Grant Programs
Use donation history as criteria for eligibility, rewarding consistent philanthropists with additional opportunities.

### Social Impact DAOs
Create voting weight or governance rights based on verified donation histories.

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd proof-of-donation-profile

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Interaction

### Creating a Profile

```clarity
(contract-call? .donation-profile create-profile "Alice Johnson" "Passionate about education and environmental causes")
```

### Recording a Donation

```clarity
(contract-call? .donation-profile record-donation 
  'ST1RECIPIENT123 
  u1000000 
  "education" 
  "Scholarship fund for underprivileged students")
```

### Querying Donations

```clarity
(contract-call? .donation-profile get-user-donations tx-sender)
```

## Security Considerations

- All donations are publicly visible on-chain
- Profiles are tied to Stacks principal addresses
- No mechanism for deletion or modification of donation records
- Users should verify recipient addresses before recording

## Future Enhancements

- Integration with verified charity registries
- Support for SIP-010 fungible token donations
- Badge system for milestone achievements
- Multi-sig support for organizational profiles
- Privacy features using zero-knowledge proofs

## License

MIT License

## Contributing

Contributions are welcome. Please submit pull requests with clear descriptions of changes and ensure all tests pass.

## Contact

For questions or support, please open an issue in the repository.
