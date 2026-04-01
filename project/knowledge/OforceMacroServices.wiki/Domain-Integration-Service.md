# Domain: Integration Service

The Integration service manages external system integrations, API connections, data synchronization, and related operations within the Oforce Macro Services system.

## Overview

**Port**: 7008 (Development), 8080 (Production)  
**Database**: IntegrationService DB  
**Purpose**: External system integration management

The Integration service provides:
- External API integration management
- Data synchronization between systems
- Webhook handling and processing
- Integration configuration management
- API rate limiting and throttling

## Service Responsibilities

### Primary Functions

1. **Integration Management**
   - Configure external system connections
   - Manage API credentials and authentication
   - Monitor integration health
   - Handle connection failures and retries

2. **Data Synchronization**
   - Sync data between systems
   - Handle data transformation
   - Manage sync schedules
   - Track sync status and history

3. **Webhook Processing**
   - Receive and process webhooks
   - Validate webhook signatures
   - Route webhook events
   - Handle webhook retries

4. **API Gateway Functions**
   - Proxy requests to external APIs
   - Apply rate limiting
   - Cache external responses
   - Transform API responses

## Interfaces

### IHttpService

**Namespace**: `Integration.Interfaces.Services`

```csharp
namespace Integration.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

### Additional Service Interfaces

- `IIntegrationService` - Core integration operations
- `ISyncService` - Data synchronization
- `IWebhookService` - Webhook handling
- `ITransformService` - Data transformation

## GraphQL Schema

```graphql
query {
  integrations(
    where: { status: { eq: ACTIVE } }
  ) {
    id
    name
    provider
    status
    lastSyncAt
    nextSyncAt
  }
  
  integration(id: "guid-here") {
    id
    name
    provider
    configuration {
      apiUrl
      authMethod
      rateLimit
    }
    syncHistory {
      syncedAt
      status
      recordsSynced
      errors
    }
  }
}

mutation {
  createIntegration(input: {
    name: "Payroll System"
    provider: "ADP"
    apiUrl: "https://api.adp.com"
    apiKey: "encrypted-key"
  }) {
    id
    status
  }
  
  triggerSync(
    integrationId: "guid-here"
    syncType: FULL
  ) {
    success
    jobId
  }
  
  testConnection(integrationId: "guid-here") {
    success
    message
    responseTime
  }
}
```

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=IntegrationService;..."
  },
  "IntegrationService": {
    "MaxRetryAttempts": 3,
    "RetryDelaySeconds": 30,
    "DefaultTimeout": 60,
    "EnableWebhooks": true
  },
  "ExternalApis": {
    "ADP": {
      "BaseUrl": "https://api.adp.com",
      "RateLimit": 100
    },
    "QuickBooks": {
      "BaseUrl": "https://api.quickbooks.com",
      "RateLimit": 500
    }
  }
}
```

## Dependencies

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access
- [[Shared UserAuth]] - Authentication
- [[Shared FeatureFlag]] - Feature flags
- [[Shared Caching]] - API response caching
- [[Shared Auditor]] - Integration audit logging

### Integration with Other Services

The Integration service acts as a bridge between Oforce Macro Services and external systems:

- Syncs contractor data from external HR systems
- Pushes settlement data to accounting systems
- Receives enrollment updates from partner systems
- Integrates with document management platforms

## Supported Integrations

### Payroll Systems
- ADP
- Paychex
- QuickBooks Payroll

### Accounting Systems
- QuickBooks
- Xero
- NetSuite

### HR Systems
- Workday
- BambooHR
- SAP SuccessFactors

### Document Management
- DocuSign
- Adobe Sign
- Box

## Webhook Endpoints

```
POST /webhooks/adp
POST /webhooks/quickbooks
POST /webhooks/docusign
```

### Webhook Security

- HMAC signature verification
- IP whitelist validation
- Payload encryption
- Replay attack prevention

## Best Practices

### ✅ DO

- Always validate external API responses
- Implement circuit breakers for failing integrations
- Log all integration attempts
- Use exponential backoff for retries
- Cache frequently accessed external data
- Monitor API rate limits

### ❌ DON'T

- Store API credentials in plain text
- Ignore rate limiting
- Skip error handling
- Make synchronous calls to slow external APIs
- Expose internal system details to external APIs

## Monitoring

### Health Checks

```graphql
query {
  integrationHealth {
    integrationName
    status
    lastSuccessfulSync
    errorCount
    averageResponseTime
  }
}
```

### Alerting

- Failed sync attempts
- API rate limit approaching
- Connection timeouts
- Authentication failures
- Data validation errors

## Related Pages

- [[Architecture Overview]]
- [[Domain Base Service]]
- [[Technology Stack]]

---

**Last Updated**: November 2025  
**Version**: 1.0
