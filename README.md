# RecycleChain

RecycleChain is a decentralized smart contract built on the Stacks blockchain that enables transparent tracking of materials through the recycling process, supporting circular economy principles by recording each step from waste collection to new product creation.

## Overview

The RecycleChain smart contract provides a comprehensive solution for supply chain transparency in the recycling industry. It tracks materials from initial collection through processing, recycling, and manufacturing stages, ensuring accountability and enabling verification of circular economy practices.

## Features

- **Material Tracking**: Complete lifecycle tracking from collection to final product
- **Participant Authorization**: Role-based access control for collectors, processors, and manufacturers
- **Batch Processing**: Efficient handling of multiple materials in processing batches
- **Status Management**: Five-stage status progression (Collected → Sorted → Processed → Recycled → Manufactured)
- **Metrics Recording**: Carbon footprint tracking and recycling efficiency metrics
- **Supply Chain Verification**: Built-in integrity checks for authorized participants
- **Immutable Records**: Blockchain-based permanent record keeping
- **Energy Tracking**: Processing energy consumption monitoring

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Name**: RecycleChain
- **Version**: 1.0.0

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js (v16 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd RecycleChain
```

2. Install dependencies:
```bash
cd RecycleChain_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Start development environment:
```bash
clarinet console
```

## Usage Examples

### 1. Register a Participant

Only the contract owner can register new participants:

```clarity
(contract-call? .RecycleChain register-participant
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "collector"
  "EcoWaste Solutions"
  u3)
```

### 2. Register New Material

Authorized participants can register collected materials:

```clarity
(contract-call? .RecycleChain register-material
  "plastic-bottles"
  u150  ;; weight in kg
  u75   ;; carbon footprint
  "PET bottles from residential collection")
```

### 3. Update Material Status

Track material through the recycling process:

```clarity
(contract-call? .RecycleChain update-material-status
  u1    ;; material-id
  u2    ;; new status (sorted)
  none) ;; processor (optional)
```

### 4. Create Processing Batch

Group materials for processing:

```clarity
(contract-call? .RecycleChain create-processing-batch
  (list u1 u2 u3)  ;; material IDs
  "mechanical-shredding"
  u500)  ;; energy consumed in kWh
```

### 5. Query Material Information

```clarity
(contract-call? .RecycleChain get-material-info u1)
```

## Contract Functions

### Public Functions

#### `register-participant`
Registers a new authorized participant in the supply chain.
- **Parameters**: `participant`, `role`, `company-name`, `certification-level`
- **Access**: Contract owner only
- **Returns**: Success confirmation

#### `register-material`
Records new material collection.
- **Parameters**: `material-type`, `weight-kg`, `carbon-footprint`, `metadata`
- **Access**: Authorized participants only
- **Returns**: Material ID

#### `update-material-status`
Updates material status through recycling stages.
- **Parameters**: `material-id`, `new-status`, `processor`
- **Access**: Authorized participants only
- **Returns**: Success confirmation

#### `create-processing-batch`
Creates a batch for processing multiple materials.
- **Parameters**: `material-ids`, `processing-method`, `energy-consumed`
- **Access**: Authorized participants only
- **Returns**: Batch ID

#### `complete-processing-batch`
Completes a processing batch with yield information.
- **Parameters**: `batch-id`, `yield-percentage`
- **Access**: Batch processor only
- **Returns**: Success confirmation

#### `update-recycling-metrics`
Updates aggregated recycling metrics for reporting.
- **Parameters**: `period`, `total-materials`, `total-weight`, `carbon-saved`, `recycling-rate`, `energy-efficiency`
- **Access**: Contract owner only
- **Returns**: Success confirmation

### Read-Only Functions

#### `get-material-info`
Retrieves complete information about a material.
- **Parameters**: `material-id`
- **Returns**: Material data or none

#### `get-batch-info`
Retrieves processing batch information.
- **Parameters**: `batch-id`
- **Returns**: Batch data or none

#### `get-participant-info`
Retrieves participant authorization details.
- **Parameters**: `participant`
- **Returns**: Participant data or none

#### `get-recycling-metrics`
Retrieves recycling metrics for a specific period.
- **Parameters**: `period`
- **Returns**: Metrics data or none

#### `get-material-status`
Gets the current status of a material.
- **Parameters**: `material-id`
- **Returns**: Status code or error

#### `verify-supply-chain`
Verifies the integrity of the supply chain for a material.
- **Parameters**: `material-id`
- **Returns**: Boolean verification result

## Material Status Codes

| Code | Status | Description |
|------|--------|-------------|
| 1 | Collected | Material has been collected from source |
| 2 | Sorted | Material has been sorted and categorized |
| 3 | Processed | Material has undergone initial processing |
| 4 | Recycled | Material has been recycled into raw material |
| 5 | Manufactured | Material has been used to create new products |

## Data Structures

### Material Record
- `material-type`: Type of material (string, max 50 chars)
- `current-status`: Current processing status (uint 1-5)
- `collector`: Principal address of collector
- `processor`: Optional processor principal
- `manufacturer`: Optional manufacturer principal
- `weight-kg`: Material weight in kilograms
- `carbon-footprint`: Associated carbon footprint
- `collection-timestamp`: Block height of collection
- `processing-timestamp`: Optional processing time
- `recycling-timestamp`: Optional recycling time
- `metadata`: Additional information (string, max 500 chars)

### Processing Batch
- `processor`: Principal address of processor
- `material-ids`: List of material IDs in batch (max 100)
- `batch-status`: Current batch status
- `processing-method`: Description of processing method
- `energy-consumed`: Energy used in processing
- `yield-percentage`: Efficiency of processing
- `created-timestamp`: Batch creation time
- `completed-timestamp`: Optional completion time

## Deployment Guide

### Testnet Deployment

1. Configure network settings:
```bash
# Edit settings/Testnet.toml with your configuration
```

2. Deploy contract:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Configure mainnet settings:
```bash
# Edit settings/Mainnet.toml with production configuration
```

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- Only the contract owner can register participants and update metrics
- All material operations require participant authorization
- Status updates must follow sequential progression
- Participants must be active to perform operations

### Data Integrity
- Material IDs are auto-incrementing and unique
- Status transitions are validated to prevent regression
- Timestamps use block height for immutability
- Supply chain integrity verification is built-in

### Best Practices
1. **Participant Verification**: Thoroughly verify participants before authorization
2. **Regular Audits**: Periodically review participant status and certifications
3. **Data Validation**: Validate all input data before contract calls
4. **Monitoring**: Implement monitoring for unusual activity patterns
5. **Backup**: Maintain off-chain backups of critical data for disaster recovery

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 401 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| 404 | ERR_NOT_FOUND | Requested resource does not exist |
| 400 | ERR_INVALID_STATUS | Invalid status or status transition |
| 409 | ERR_ALREADY_EXISTS | Resource already exists |

## Testing

Run the test suite to verify contract functionality:

```bash
npm test                    # Run all tests
npm run test:report        # Run tests with coverage report
npm run test:watch         # Watch for changes and re-run tests
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.

---

**Built for the circular economy. Powered by Stacks blockchain.**