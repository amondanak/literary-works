# Literary Works

An IP registry smart contract for book and literary work copyright registration and protection on the Stacks blockchain.

## Overview

Literary Works is a decentralized intellectual property registry that enables authors and content creators to register their literary works, establish verifiable copyright ownership, manage collaborations, and track ownership transfers on the blockchain. The contract provides immutable proof of authorship and creation timestamp while maintaining a complete provenance history.

## Features

- **Work Registration**: Register literary works with comprehensive metadata including title, description, content hash, ISBN, publication date, and work type
- **Content Hash Verification**: SHA256 content hashing prevents duplicate registrations and provides cryptographic proof of work integrity
- **Ownership Management**: Transfer full or partial rights with complete transfer history tracking
- **Collaboration Support**: Add co-authors and collaborators with customizable ownership percentages and approval workflows
- **Provenance Tracking**: Immutable record of all ownership transfers with transfer type classification
- **Multi-format Support**: Support for various literary work types including novels, poems, articles, screenplays, and more
- **Author Portfolio**: Track all works registered by a specific author with indexed retrieval
- **Flexible Updates**: Update work descriptions while preserving immutable core attributes
- **Work Deactivation**: Soft delete functionality for managing work lifecycle

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: literary-works

### Data Structures

#### Literary Work Record
```clarity
{
    title: (string-ascii 256),
    author: principal,
    description: (string-utf8 1024),
    content-hash: (buff 32),
    isbn: (optional (string-ascii 17)),
    publication-date: (optional uint),
    registration-date: uint,
    work-type: (string-ascii 50),
    is-active: bool
}
```

#### Collaborator Record
```clarity
{
    percentage: uint,
    approved: bool
}
```

#### Transfer History Record
```clarity
{
    from: principal,
    to: principal,
    transfer-date: uint,
    transfer-type: (string-ascii 50)
}
```

### Error Codes

- `u100`: Owner-only operation
- `u101`: Work not found
- `u102`: Unauthorized action
- `u103`: Work already registered (duplicate content hash)
- `u104`: Invalid input parameters
- `u105`: Transfer failed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd literary-works
```

2. Navigate to the contract directory:
```bash
cd literary-works_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Start local development environment:
```bash
clarinet integrate
```

## Usage Examples

### Registering a Literary Work

```clarity
(contract-call? .literary-works register-work
    "The Digital Frontier"
    u"A comprehensive exploration of blockchain technology and its impact on creative industries"
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    (some "978-3-16-148410-0")
    (some u1704067200)
    "novel"
)
```

### Verifying Content Registration

```clarity
(contract-call? .literary-works is-content-registered
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Retrieving Work Details

```clarity
(contract-call? .literary-works get-work u1)
```

### Transferring Ownership

```clarity
(contract-call? .literary-works transfer-work
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    "full-rights"
)
```

### Adding a Collaborator

```clarity
(contract-call? .literary-works add-collaborator
    u1
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    u25
)
```

### Approving Collaboration

```clarity
(contract-call? .literary-works approve-collaboration u1)
```

### Updating Work Description

```clarity
(contract-call? .literary-works update-work-description
    u1
    u"Updated description with additional context"
)
```

### Checking Author's Work Count

```clarity
(contract-call? .literary-works get-author-work-count
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

## Contract Functions Documentation

### Public Functions

#### register-work
Registers a new literary work on the blockchain.

**Parameters:**
- `title` (string-ascii 256): Title of the work
- `description` (string-utf8 1024): Detailed description
- `content-hash` (buff 32): SHA256 hash of the work content
- `isbn` (optional string-ascii 17): ISBN number if applicable
- `publication-date` (optional uint): Publication timestamp
- `work-type` (string-ascii 50): Type of work (novel, poem, article, etc.)

**Returns:** `(ok uint)` - The newly assigned work ID

**Errors:**
- `err-invalid-input`: Empty title or work-type
- `err-already-registered`: Content hash already exists

#### transfer-work
Transfers ownership of a literary work to a new owner.

**Parameters:**
- `work-id` (uint): ID of the work to transfer
- `new-owner` (principal): Address of the new owner
- `transfer-type` (string-ascii 50): Type of transfer (full-rights, license, partial)

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found`: Work does not exist
- `err-unauthorized`: Caller is not the current owner
- `err-transfer-failed`: Work is not active

#### add-collaborator
Adds a collaborator to an existing work with specified ownership percentage.

**Parameters:**
- `work-id` (uint): ID of the work
- `collaborator` (principal): Address of the collaborator
- `percentage` (uint): Ownership percentage (0-100)

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found`: Work does not exist
- `err-unauthorized`: Caller is not the author
- `err-invalid-input`: Percentage exceeds 100

#### approve-collaboration
Allows a collaborator to approve their participation in a work.

**Parameters:**
- `work-id` (uint): ID of the work

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found`: Collaboration record not found

#### update-work-description
Updates the description of an existing work.

**Parameters:**
- `work-id` (uint): ID of the work
- `new-description` (string-utf8 1024): New description text

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found`: Work does not exist
- `err-unauthorized`: Caller is not the author

#### deactivate-work
Deactivates a work (soft delete).

**Parameters:**
- `work-id` (uint): ID of the work to deactivate

**Returns:** `(ok bool)`

**Errors:**
- `err-not-found`: Work does not exist
- `err-unauthorized`: Caller is not the author

### Read-Only Functions

#### get-work
Retrieves complete details of a literary work by ID.

**Parameters:**
- `work-id` (uint): ID of the work

**Returns:** `(ok (optional work-record))`

#### get-work-by-hash
Retrieves work details using content hash for verification purposes.

**Parameters:**
- `content-hash` (buff 32): SHA256 hash of the content

**Returns:** `(ok (optional work-record))`

#### get-author-work-count
Returns the total number of works registered by an author.

**Parameters:**
- `author` (principal): Author's address

**Returns:** `(ok uint)`

#### get-author-work-by-index
Retrieves a specific work ID from an author's portfolio by index.

**Parameters:**
- `author` (principal): Author's address
- `index` (uint): Index position (0-based)

**Returns:** `(ok (optional {work-id: uint}))`

#### is-content-registered
Checks if a content hash is already registered in the system.

**Parameters:**
- `content-hash` (buff 32): SHA256 hash to check

**Returns:** `(ok bool)`

#### get-collaborator
Retrieves collaborator information for a specific work.

**Parameters:**
- `work-id` (uint): ID of the work
- `collaborator` (principal): Collaborator's address

**Returns:** `(ok (optional {percentage: uint, approved: bool}))`

#### get-transfer
Retrieves details of a specific transfer from the history.

**Parameters:**
- `work-id` (uint): ID of the work
- `transfer-id` (uint): Transfer sequence number

**Returns:** `(ok (optional transfer-record))`

#### get-transfer-count
Returns the total number of transfers for a work.

**Parameters:**
- `work-id` (uint): ID of the work

**Returns:** `(ok uint)`

#### get-current-work-id
Returns the current work ID nonce (highest registered work ID).

**Returns:** `(ok uint)`

#### verify-ownership
Verifies if a principal is the current owner of a work.

**Parameters:**
- `work-id` (uint): ID of the work
- `claimed-owner` (principal): Address to verify

**Returns:** `(ok bool)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update configuration in `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Record the deployed contract address for future reference

### Post-Deployment Verification

After deployment, verify the contract:

1. Check contract is callable:
```bash
clarinet call get-current-work-id
```

2. Test registration with a sample work

3. Verify read functions are accessible

## Security Notes

### Best Practices

1. **Content Hash Generation**: Always generate SHA256 hashes locally before submitting to the contract to ensure content integrity

2. **Private Key Management**: Never expose private keys. Use hardware wallets for mainnet deployments

3. **Ownership Verification**: Always verify ownership using `verify-ownership` before initiating transfers

4. **Collaboration Approval**: Ensure all collaborators explicitly approve their participation before considering rights distribution

5. **Transfer Types**: Clearly specify transfer types (full-rights, license, partial) to maintain clear provenance records

### Security Considerations

- **Immutable Core Data**: Title, content hash, ISBN, publication date, and registration date cannot be changed after registration
- **Authorization Checks**: All write operations verify caller authorization against the current work owner
- **Duplicate Prevention**: Content hash registry prevents the same work from being registered multiple times
- **Soft Deletion**: Deactivation prevents further transfers while preserving historical records
- **Block Height Timestamps**: Registration and transfer dates use block height for tamper-proof timestamping

### Limitations

- Collaborator percentages are not enforced for total sum validation across all collaborators
- Transfer history is append-only; previous transfers cannot be modified or removed
- Work metadata (except description) is immutable after registration
- Maximum title length: 256 ASCII characters
- Maximum description length: 1024 UTF-8 characters
- Work type string limited to 50 ASCII characters

## License

This project is available for use under standard open source licensing terms. Please consult with legal counsel regarding intellectual property rights and copyright law applicability in your jurisdiction.

## Support

For issues, questions, or contributions, please refer to the project's issue tracker or contact the development team.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Leverages Bitcoin's security through Stacks' Proof of Transfer consensus mechanism.
