# Domain: Settlement Service

The Settlement service manages payment settlements, financial transactions, and related operations within the Oforce Macro Services system.

## Overview

**Port**: 7007 (Development), 8080 (Production)  
**Database**: SettlementService DB  
**Purpose**: Settlement and payment processing

The Settlement service provides:
- Settlement calculation and processing
- Payment disbursement management
- Transaction tracking
- Financial reconciliation
- Settlement reporting

## Service Responsibilities

### Primary Functions

1. **Settlement Calculation**
   - Calculate settlement amounts
   - Apply rates and formulas
   - Handle overtime calculations
   - Process bonuses and deductions
   - Tax withholding calculations

2. **Payment Processing**
   - Generate payment instructions
   - Track payment status
   - Handle payment methods
   - Process batch payments
   - Manage payment schedules

3. **Transaction Management**
   - Record all financial transactions
   - Track transaction history
   - Handle transaction reversals
   - Manage transaction reconciliation

4. **Reporting & Audit**
   - Generate settlement reports
   - Financial audit trails
   - Payment summaries
   - Compliance reporting

## Interfaces

### IHttpService

**Namespace**: `Settlement.Interfaces.Services`

```csharp
namespace Settlement.Interfaces.Services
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
  settlements(
    where: { status: { eq: PENDING } }
    order: { createdAt: DESC }
  ) {
    id
    contractorId
    amount
    period {
      startDate
      endDate
    }
    status
    calculatedAt
  }
  
  settlement(id: "guid-here") {
    id
    contractor {
      name
      email
    }
    baseAmount
    overtime
    bonuses
    deductions
    taxes
    netAmount
    breakdown {
      hours
      rate
      description
    }
  }
}

mutation {
  calculateSettlement(input: {
    contractorId: "guid-here"
    startDate: "2025-01-01"
    endDate: "2025-01-31"
  }) {
    id
    amount
    breakdown {
      category
      amount
    }
  }
  
  approveSettlement(
    settlementId: "guid-here"
    approverId: "guid-here"
  ) {
    success
    paymentScheduledFor
  }
}
```

## Configuration

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=SettlementService;..."
  },
  "SettlementService": {
    "OvertimeMultiplier": 1.5,
    "TaxRate": 0.22,
    "PaymentCycle": "Biweekly",
    "MinimumSettlementAmount": 10.00
  }
}
```

## Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared Auditor]] - Audit logging
- [[Domain Contractor Service]] - Contractor information
- [[Domain Insurance Service]] - Deduction calculations

## Related Pages

- [[Architecture Overview]]
- [[Domain Base Service]]
- [[Domain Contractor Service]]

---

**Last Updated**: November 2025  
**Version**: 1.0
