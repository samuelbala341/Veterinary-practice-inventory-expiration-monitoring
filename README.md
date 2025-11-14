# Veterinary Practice Inventory Expiration Monitoring

## Overview

A blockchain-based supply management platform designed to track medication expiration dates, alert to outdated stock, and reduce waste in veterinary practices. This smart contract system ensures medication safety and inventory efficiency through automated expiration monitoring and stock rotation protocols.

## Purpose

Veterinary practices manage diverse medication inventories with varying expiration dates. Outdated medications pose safety risks to animal patients and represent financial waste. This system provides:

- **Real-time expiration tracking** for all medications and supplies
- **Automated alerts** for approaching expiration dates
- **Stock rotation management** using FIFO (First-In-First-Out) principles
- **Waste prevention** through proactive monitoring
- **Compliance documentation** for regulatory requirements
- **Inventory optimization** to minimize expired stock losses

## Features

### Core Functionality

- **Medication Registration**: Register new inventory items with complete details including expiration dates
- **Expiration Monitoring**: Continuous tracking of all items approaching expiration
- **Alert System**: Multi-tier warnings (30, 14, 7 days before expiration)
- **Stock Rotation**: Automated FIFO recommendations for medication dispensing
- **Disposal Tracking**: Document disposal of expired medications
- **Usage Recording**: Track medication usage and remaining quantities
- **Inventory Reports**: Generate comprehensive inventory status reports

### Security Features

- **Role-based access control** (Admin, Veterinarian, Technician roles)
- **Audit trails** for all inventory transactions
- **Immutable records** on blockchain
- **Authorization checks** for critical operations

## Smart Contract Architecture

### Contract: `inventory-expiration-monitor`

This contract manages the complete lifecycle of veterinary inventory items from registration through disposal.

**Key Functions:**

- `register-inventory-item`: Add new medication/supply to system
- `check-expiration-status`: Query items by expiration timeline
- `record-usage`: Update quantities when items are dispensed
- `mark-expired`: Flag items that have passed expiration
- `document-disposal`: Record proper disposal of expired items
- `rotate-stock`: Get FIFO recommendations for stock rotation
- `generate-alerts`: Retrieve items requiring attention

**Data Structures:**

- Inventory items with medication details, quantities, expiration dates
- Alert thresholds and notification settings
- Usage history and disposal records
- Stock rotation queues

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Node.js and npm (for testing)

### Setup

```bash
# Clone the repository
git clone <repository-url>
cd Veterinary-practice-inventory-expiration-monitoring

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Register New Medication

```clarity
(contract-call? .inventory-expiration-monitor register-inventory-item
  "Amoxicillin 500mg"
  "AB-500-2024"
  u100
  u1735689600) ;; Unix timestamp for expiration date
```

### Check Expiring Items

```clarity
(contract-call? .inventory-expiration-monitor check-expiration-status u30)
;; Returns all items expiring within 30 days
```

### Record Medication Usage

```clarity
(contract-call? .inventory-expiration-monitor record-usage
  "AB-500-2024"
  u10) ;; 10 units dispensed
```

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Standards**: SIP-009, SIP-010 compatible data structures
- **Testing**: Vitest framework
- **Deployment**: Mainnet and Testnet configurations included

## Benefits

### For Veterinary Practices

- **Reduced waste**: Minimize losses from expired medications
- **Improved safety**: Prevent dispensing of outdated medications
- **Cost savings**: Optimize inventory purchases and reduce overstocking
- **Compliance**: Maintain required records for regulatory audits
- **Efficiency**: Automate manual expiration checking processes

### For Animal Patients

- **Safety assurance**: Guarantee medications are within safe expiration windows
- **Treatment efficacy**: Ensure medications maintain full potency
- **Trust**: Transparent medication management practices

## Configuration

Edit `Clarinet.toml` to configure:

- Network settings (Mainnet/Testnet)
- Contract deployment addresses
- Alert threshold customization
- Role assignments

## Testing

```bash
# Run all tests
npm test

# Run specific test suite
npm test -- inventory-expiration-monitor

# Check contract syntax
clarinet check
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit pull request with detailed description

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review documentation at [project wiki]

## Roadmap

- [ ] Integration with veterinary practice management systems
- [ ] Mobile app for real-time alerts
- [ ] Automated purchase recommendations
- [ ] Multi-location inventory synchronization
- [ ] Advanced analytics and reporting dashboard

## Acknowledgments

Built for veterinary professionals committed to medication safety and inventory efficiency.
