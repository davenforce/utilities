# Domain: Insurance Service

The Insurance service manages insurance policies, claims, coverage, and related operations within the Oforce Macro Services system.

## Overview

**Port**: 7006 (Development), 8080 (Production)  
**Database**: InsuranceService DB  
**Purpose**: Insurance policy and claims management

The Insurance service provides:
- Policy management and administration
- Claims processing and tracking
- Coverage verification
- Premium calculations
- Beneficiary management

## Service Responsibilities

### Primary Functions

1. **Policy Management**
   - Create and manage insurance policies
   - Track policy status and renewals
   - Manage policy types and coverage levels
   - Handle policy cancellations and modifications

2. **Claims Processing**
   - Submit and track insurance claims
   - Process claim approvals/denials
   - Manage claim documentation
   - Calculate claim payouts

3. **Coverage Verification**
   - Verify policy coverage
   - Check eligibility
   - Validate coverage dates
   - Determine coverage limits

4. **Premium Management**
   - Calculate premium amounts
   - Track premium payments
   - Manage payment schedules
   - Handle premium adjustments

## Interfaces

### IHttpService

**Namespace**: `Insurance.Interfaces.Services`

```csharp
namespace Insurance.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

## GraphQL Schema

```graphql
query {
  policies(
    where: { status: { eq: ACTIVE } }
    order: { startDate: DESC }
  ) {
    id
    policyNumber
    policyHolder {
      name
      email
    }
    coverageType
    premiumAmount
    startDate
    endDate
  }
  
  policy(id: "guid-here") {
    id
    policyNumber
    coverageDetails {
      type
      amount
      deductible
    }
    beneficiaries {
      name
      relationship
      percentage
    }
    claims {
      id
      status
      amount
      submittedAt
    }
  }
}

mutation {
  createPolicy(input: {
    policyHolderId: "guid-here"
    coverageType: "HEALTH"
    premiumAmount: 250.00
    startDate: "2025-01-01"
  }) {
    id
    policyNumber
  }
  
  submitClaim(input: {
    policyId: "guid-here"
    claimType: "MEDICAL"
    amount: 1500.00
    description: "Medical expense"
  }) {
    id
    status
    claimNumber
  }
}
```

## Configuration

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=InsuranceService;..."
  },
  "InsuranceService": {
    "MaxCoverageAmount": 1000000,
    "ClaimProcessingDays": 14,
    "PolicyTypes": ["Health", "Life", "Disability"]
  }
}
```

## Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Shared Auditor]] - Audit logging
- [[Domain User Service]] - Policy holder information

## Related Pages

- [[Architecture Overview]]
- [[Domain Base Service]]
- [[Domain Settlement Service]]

---

**Last Updated**: November 2025  
**Version**: 1.0
