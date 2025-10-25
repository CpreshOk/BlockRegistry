# BlockRegistry

A decentralized record management and verification smart contract built on Stacks, secured by Bitcoin.

## Overview

BlockRegistry provides an immutable, transparent infrastructure for managing and verifying records throughout their lifecycle. By leveraging blockchain technology, it creates a trustless record-keeping ecosystem where submitters, managers, and collaborators can authenticate records, track management transitions, and maintain comprehensive action histories.

## Features

- **Record Submission**: Register new records with complete source and destination node metadata
- **Stage Management**: Track records through submission, approval, delegation, and completion stages
- **Management Delegation**: Securely delegate records between certified collaborators
- **Action Logging**: Comprehensive, immutable audit trail of all record activities
- **Collaborator Certification**: Submitters can certify trusted collaborators to manage their records
- **Bitcoin-Backed Security**: All transactions are secured by Bitcoin's proof-of-work

## Record Stages

| Stage | Code | Description |
|-------|------|-------------|
| Submitted | `u0` | Record registered and logged at source node |
| Approved | `u1` | Record reviewed and approved for processing |
| Delegated | `u2` | Record management delegated to new manager |
| Completed | `u3` | Record processing fully completed |

## Core Functions

### Public Functions

#### `submit-record`
Registers a new record on the blockchain and returns its unique identifier.
```clarity
(submit-record 
    (record-content (string-ascii 100))
    (source-node (string-ascii 100))
    (destination-node (string-ascii 100)))
```

#### `advance-record-stage`
Advances the record to a new stage in its processing lifecycle.
```clarity
(advance-record-stage 
    (record-id uint)
    (next-stage uint)
    (node (string-ascii 100))
    (note (string-ascii 256)))
```

#### `delegate-record`
Transfers record management to a different manager.
```clarity
(delegate-record 
    (record-id uint)
    (new-manager principal)
    (node (string-ascii 100))
    (note (string-ascii 256)))
```

#### `certify-collaborator`
Certifies a collaborator to manage your records.
```clarity
(certify-collaborator (collaborator principal))
```

#### `decertify-collaborator`
Revokes a collaborator's management privileges.
```clarity
(decertify-collaborator (collaborator principal))
```

### Read-Only Functions

- `retrieve-record`: Retrieve complete record information by ID
- `retrieve-action`: Access specific entry in record's action log
- `retrieve-action-count`: Get total number of actions for a record
- `verify-collaborator-certification`: Check if a collaborator is certified by a submitter

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-administrator-only` | Operation restricted to contract administrator |
| `u101` | `err-record-not-found` | Record ID does not exist in store |
| `u102` | `err-access-forbidden` | Caller lacks necessary authorization |
| `u103` | `err-record-exists` | Record already exists in system |
| `u104` | `err-invalid-stage` | Invalid stage code provided |

## Use Cases

- **Healthcare Records**: Track patient data with verifiable chain of custody
- **Supply Chain**: Manage inventory and shipment records across networks
- **Academic Records**: Track student transcripts and certifications
- **Financial Transactions**: Record and verify transaction histories
- **Legal Proceedings**: Document case files and legal proceedings
- **Government Records**: Manage citizen records and official documents
- **HR Systems**: Track employee records and performance reviews
- **Quality Control**: Document inspection and quality assurance records
- **Audit Trails**: Maintain regulatory compliance records
- **Project Management**: Track project milestones and deliverables

## Security Features

- Only active managers or certified collaborators can update records
- All action log entries are permanently immutable
- Complete management chain documented on-chain
- Submitter-controlled collaborator certification system
- Bitcoin-level security through Stacks blockchain

## Record Workflow

1. **Submitter** creates record at source node
2. **Manager** approves and validates record
3. **Collaborator** receives record via delegation with action entry
4. **Manager** progresses record through stages
5. **Completer** finalizes record processing
6. **Stakeholders** can verify complete record history on-chain

## Getting Started

### For Record Submitters
1. Deploy contract or connect to existing deployment
2. Submit records using `submit-record`
3. Certify trusted collaborators with `certify-collaborator`
4. Monitor records throughout their lifecycle

### For Record Managers
1. Receive record management via `delegate-record`
2. Advance record stage as needed
3. Delegate to next manager when required

### For Verifiers
1. Obtain record ID (via reference number or system integration)
2. Use `retrieve-record` to view current status
3. Use `retrieve-action` to examine complete history
4. Verify authenticity by checking submitter address

## Integration Methods

Records can be tracked using:
- **API Integration**: RESTful API for system-to-system communication
- **Web Dashboard**: Online management portal
- **Mobile Apps**: Dedicated mobile applications
- **Database Connectors**: Direct integration with existing databases
- **Webhook Notifications**: Real-time updates for stage changes
- **Email Alerts**: Automatic notifications for record events
- **QR Codes**: Quick access to record details

## Benefits

✅ **Immutable Records**: Cannot be altered, forged, or deleted  
✅ **Instant Access**: Real-time record retrieval worldwide  
✅ **Trustless System**: No central authority or intermediary needed  
✅ **Bitcoin Security**: Protected by world's most secure blockchain  
✅ **Cost Effective**: Lower costs than traditional record systems  
✅ **Global Accessibility**: Access records from anywhere  
✅ **Perpetual Storage**: Records survive organizational changes  
✅ **Complete Audit Trail**: Full history of all record activities  

## Implementation Example

```clarity
;; Submit a patient record
(submit-record 
    "Patient Medical History - ID #54321"
    "Emergency Dept - General Hospital"
    "Medical Records - Archive System")

;; Approve the record
(advance-record-stage 
    u1 
    STAGE-APPROVED 
    "Medical Records Dept"
    "Record reviewed and approved by medical records officer")

;; Delegate to specialist
(delegate-record 
    u1 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Cardiology Dept"
    "Record delegated to cardiology specialist for review")
```

## Best Practices

1. **Comprehensive Content**: Include all relevant details in record content field
2. **Detailed Notes**: Use descriptive notes for all stage changes
3. **Collaborator Vetting**: Only certify trusted and verified collaborators
4. **Node Accuracy**: Record precise nodes for audit purposes
5. **Immediate Submission**: Submit records promptly upon creation
6. **Regular Monitoring**: Track record status and actions regularly

## Real-World Applications

### Healthcare Systems
- Track patient records across departments
- Maintain medication administration logs
- Document treatment histories
- Manage consent forms

### Supply Chain Networks
- Record shipment movements
- Track inventory transfers
- Document quality inspections
- Manage supplier records

### Educational Institutions
- Track student records
- Manage academic transcripts
- Document certifications
- Record disciplinary actions

### Financial Services
- Record transaction histories
- Track loan applications
- Document compliance activities
- Manage audit records
