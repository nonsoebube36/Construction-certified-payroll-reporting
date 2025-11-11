# Construction Certified Payroll Reporting

## Overview

Construction Certified Payroll Reporting is a blockchain-based public works compliance platform designed to verify prevailing wage payments, manage certified payroll submissions, and ensure labor standards compliance on government-funded construction projects.

## Purpose

This platform provides a decentralized, transparent, and immutable system for managing certified payroll reporting requirements on public works projects. By leveraging blockchain technology, the system ensures:

- **Compliance**: Automated prevailing wage verification
- **Transparency**: Public visibility into wage compliance
- **Accountability**: Immutable audit trails for enforcement
- **Efficiency**: Streamlined submission and review processes

## Key Features

### Certified Payroll Management
- Submit weekly certified payroll reports
- Document worker classifications and wage rates
- Track overtime and fringe benefits
- Maintain contractor and subcontractor records

### Prevailing Wage Verification
- Validate wage rates against applicable prevailing wage determinations
- Verify classification accuracy for each worker
- Track wage adjustments and corrections
- Flag potential violations for investigation

### Worker Classification Tracking
- Record worker names, classifications, and hours
- Track apprenticeship ratios where applicable
- Document specialty trade classifications
- Maintain workforce demographics

### Compliance Reporting
- Generate compliance status reports
- Submit reports to awarding agencies
- Track correction and restitution actions
- Maintain historical records for audits

## Smart Contract Architecture

The platform consists of one primary smart contract:

### certified-payroll-manager
Manages the complete certified payroll lifecycle including report submissions, wage verification, worker classification tracking, compliance monitoring, and enforcement actions.

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet testing framework

## Use Cases

1. **Prime Contractors**: Submit certified payroll for workforce and subcontractors
2. **Subcontractors**: Report payroll independently for verification
3. **Awarding Agencies**: Monitor compliance across projects
4. **Labor Standards Agencies**: Enforce prevailing wage laws
5. **Worker Advocates**: Verify proper wage payment to workers

## Regulatory Compliance

The platform supports compliance with:
- Davis-Bacon Act (federal prevailing wage)
- State prevailing wage laws (Little Davis-Bacon Acts)
- Copeland Anti-Kickback Act
- Contract Work Hours and Safety Standards Act
- DOL prevailing wage determination requirements

## Data Integrity and Transparency

The platform maintains:
- Immutable submission records
- Timestamped payroll data
- Contractor certifications under penalty of perjury
- Transparent wage rate verification
- Public access to compliance status

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/nonsoebube36/Construction-certified-payroll-reporting.git

# Navigate to project directory
cd Construction-certified-payroll-reporting

# Install dependencies
npm install

# Run tests
clarinet test

# Check contracts
clarinet check
```

## Development

### Project Structure
```
Construction-certified-payroll-reporting/
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configuration
├── Clarinet.toml      # Clarinet configuration
└── README.md          # Project documentation
```

### Running Tests
```bash
clarinet test
```

### Deploying Contracts
```bash
clarinet deploy
```

## Prevailing Wage Concepts

### What is Prevailing Wage?
Prevailing wage is the hourly wage, usual benefits, and overtime paid to the majority of workers in a particular trade or occupation in a specific geographic area. On public works projects, contractors must pay at least the prevailing wage rate.

### Certified Payroll Requirements
Contractors must submit weekly payroll reports that include:
- Worker names and classifications
- Hours worked (regular and overtime)
- Wage rates and amounts paid
- Fringe benefits provided
- Deductions taken
- Contractor certification statement

### Common Violations
- Misclassification of workers to pay lower rates
- Failure to pay proper overtime rates
- Inadequate fringe benefit contributions
- Apprentice ratio violations
- Recordkeeping deficiencies

## Security

The smart contracts implement multiple security measures:
- Role-based access controls for contractors and agencies
- Input validation for wage and hour data
- State consistency checks
- Immutable audit trails
- Public verification capabilities

## Contributing

Contributions are welcome. Please ensure:
- All tests pass with `clarinet test`
- Code follows existing patterns
- Documentation is updated
- Compliance implications are considered

## License

This project is licensed under the MIT License.

## Support

For questions, issues, or contributions, please open an issue on the GitHub repository.

## Disclaimer

This platform is designed to support certified payroll compliance but does not replace legal counsel or compliance expertise. Contractors and agencies should consult with labor law professionals to ensure proper implementation within their specific regulatory environment.

## Resources

- [U.S. Department of Labor: Davis-Bacon Act](https://www.dol.gov/agencies/whd/government-contracts/construction)
- [Prevailing Wage Resource Book](https://www.dol.gov/agencies/whd/government-contracts/construction/wage-determinations)
- [State Prevailing Wage Laws](https://www.dol.gov/agencies/whd/state/prevailing-wages)
