
## Overview

This smart contract provides a decentralized platform for medical institutions to track student rotations through various departments, assign supervisors, record evaluations, and maintain a transparent, immutable record of student performance throughout their medical training journey.

## Core Features

### Student Management
- Register medical students with unique identifiers
- Store student profiles including name, medical school, and program year
- Track cumulative performance metrics and rotation history
- Maintain student status (active, suspended, graduated)

### Rotation Management
- Create rotation assignments with specific departments and timeframes
- Define rotation requirements including minimum hours and evaluation criteria
- Track rotation status (scheduled, active, completed, cancelled)
- Record start and end dates for each rotation period

### Supervisor Assignment
- Assign qualified supervisors to student rotations
- Track supervisor credentials and specialties
- Maintain supervisor-student relationships per rotation
- Allow supervisor reassignment when necessary

### Performance Evaluation
- Record detailed performance assessments from supervisors
- Score students across multiple competency areas
- Add qualitative feedback and improvement recommendations
- Generate performance summaries and reports

### Verification System
- Verify rotation completion based on hours and evaluations
- Validate supervisor credentials before assignments
- Ensure rotation requirements are met before completion
- Maintain audit trail for all actions

## Contract Functions

### Administrative Functions
- `initialize-contract`: Set up contract owner and initial parameters
- `register-student`: Add new medical student to the system
- `register-supervisor`: Add new supervisor with credentials
- `update-student-status`: Modify student active status

### Rotation Functions
- `create-rotation`: Establish new rotation assignment for student
- `assign-supervisor`: Link supervisor to specific rotation
- `start-rotation`: Mark rotation as active and record start time
- `complete-rotation`: Finalize rotation and update records
- `cancel-rotation`: Cancel scheduled rotation with reason

### Evaluation Functions
- `submit-evaluation`: Supervisor submits performance assessment
- `update-evaluation`: Modify existing evaluation (within timeframe)
- `add-supervisor-notes`: Append additional feedback to rotation

### Query Functions
- `get-student-profile`: Retrieve complete student information
- `get-rotation-details`: Fetch rotation data by ID
- `get-supervisor-info`: Access supervisor credentials and history
- `get-student-rotations`: List all rotations for a student
- `get-evaluation`: Retrieve performance evaluation data

## Data Structures

### Student Record
- Student ID (principal)
- Full name
- Medical school affiliation
- Program year (1-4 or beyond)
- Total completed rotations
- Average performance score
- Account status

### Rotation Record
- Unique rotation ID
- Student principal
- Department/specialty name
- Assigned supervisor
- Scheduled start and end dates
- Required hours
- Actual hours completed
- Rotation status
- Performance scores

### Supervisor Record
- Supervisor ID (principal)
- Name and credentials
- Medical specialty
- Years of experience
- Total students supervised
- Average student rating
- Active status

### Evaluation Record
- Evaluation ID
- Rotation reference
- Clinical skills score (0-100)
- Medical knowledge score (0-100)
- Professionalism score (0-100)
- Communication score (0-100)
- Overall score (calculated average)
- Written feedback
- Recommendations
- Submission timestamp

## Access Control

- **Contract Owner**: Can register students/supervisors, modify system settings
- **Supervisors**: Can evaluate assigned students, update rotation status
- **Students**: Can view their own records and evaluations
- **Public**: Can verify rotation completion and credentials (read-only)

## Security Features

- Principal-based authentication for all transactions
- Role-based permissions for sensitive operations
- Immutable evaluation records after submission deadline
- Validation checks on all data inputs
- Protection against unauthorized access

## Usage Example

1. Administrator registers student and supervisor
2. Create rotation assignment for student in specific department
3. Assign qualified supervisor to the rotation
4. Student begins rotation (status changes to active)
5. Supervisor monitors progress and logs hours
6. Upon completion, supervisor submits comprehensive evaluation
7. System verifies requirements met and updates student record
8. Rotation marked as completed with permanent record on blockchain

## Benefits

- **Transparency**: All stakeholders can verify rotation history and performance
- **Accountability**: Immutable records prevent tampering or disputes
- **Efficiency**: Automated tracking reduces administrative overhead
- **Portability**: Students can share verified credentials across institutions
- **Analytics**: Aggregated data helps improve training programs

## Technical Requirements

- Stacks blockchain node
- Clarinet development environment
- Understanding of Clarity smart contract language

## Future Enhancements

- Multi-institution support with federated records
- Integration with electronic health record systems
- Automated scheduling algorithms
- Student peer evaluations
- Competency milestone tracking
- Certificate generation upon program completion

## License

This smart contract is provided as-is for educational and institutional use.
