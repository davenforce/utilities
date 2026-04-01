# Domain: Contractor Service

The Contractor service manages contractor information, contracts, assignments, and related operations within the Oforce Macro Services system.

## Table of Contents

- [Overview](#overview)
- [Service Responsibilities](#service-responsibilities)
- [Interfaces](#interfaces)
- [GraphQL Schema](#graphql-schema)
- [Configuration](#configuration)
- [Dependencies](#dependencies)

## Overview

**Port**: 7003 (Development), 8080 (Production)  
**Database**: ContractorService DB  
**Purpose**: Contractor management and operations

The Contractor service provides:
- Contractor profile management
- Contract lifecycle management
- Assignment tracking
- Contractor certification management
- Performance tracking

## Service Responsibilities

### Primary Functions

1. **Contractor Management**
   - Create and manage contractor profiles
   - Track contractor status and availability
   - Manage contractor classifications
   - Handle contractor onboarding/offboarding

2. **Contract Operations**
   - Contract creation and updates
   - Contract terms and conditions management
   - Contract renewal processing
   - Contract termination handling

3. **Assignment Management**
   - Assign contractors to projects
   - Track assignment status
   - Manage workload distribution
   - Handle reassignments

4. **Compliance & Certification**
   - Track contractor certifications
   - Manage compliance requirements
   - Monitor certification expiration
   - Handle certification renewals

## Interfaces

### IHttpService

**Namespace**: `Contractor.Interfaces.Services`

```csharp
namespace Contractor.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

### Additional Service Interfaces

- `IContractorService` - Core contractor operations
- `IContractService` - Contract lifecycle management
- `IAssignmentService` - Assignment operations
- `ICertificationService` - Certification tracking

## GraphQL Schema

### Queries

```graphql
query {
  # Get all contractors
  contractors(
    where: { status: { eq: ACTIVE } }
    order: { lastName: ASC }
  ) {
    id
    firstName
    lastName
    email
    phone
    status
    classification
    certifications {
      name
      expirationDate
    }
  }
  
  # Get specific contractor
  contractor(id: "guid-here") {
    id
    firstName
    lastName
    email
    contracts {
      id
      startDate
      endDate
      status
    }
    assignments {
      id
      projectName
      startDate
    }
  }
}
```

### Mutations

```graphql
mutation {
  # Create contractor
  createContractor(input: {
    firstName: "John"
    lastName: "Doe"
    email: "john.doe@contractor.com"
    classification: "1099"
  }) {
    id
    firstName
    lastName
  }
  
  # Create contract
  createContract(input: {
    contractorId: "guid-here"
    startDate: "2025-01-01"
    endDate: "2025-12-31"
    terms: "Standard terms"
  }) {
    id
    startDate
    endDate
  }
  
  # Assign contractor
  assignContractor(input: {
    contractorId: "guid-here"
    projectId: "guid-here"
    startDate: "2025-01-15"
  }) {
    id
    status
  }
}
```

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=ContractorService;...",
    "ReadOnlyConnection": "Server=localhost;Database=ContractorService;..."
  },
  "ContractorService": {
    "CertificationExpiryWarningDays": 30,
    "MaxActiveContracts": 5,
    "ContractorClassifications": ["1099", "W2", "Corp2Corp"]
  }
}
```

## Dependencies

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Shared Culturalization]] - i18n
- [[Shared Auditor]] - Audit logging

## Related Pages

- [[Architecture Overview]] - System architecture
- [[Domain Base Service]] - Base service pattern
- [[Domain User Service]] - User management

---

**Last Updated**: November 2025  
**Version**: 1.0
