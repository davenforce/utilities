# Domain: Base Service

The Base service serves as the core/foundational microservice in the Oforce Macro Services architecture, providing essential HTTP client management and serving as a reference implementation for other services.

## Table of Contents

- [Overview](#overview)
- [Service Responsibilities](#service-responsibilities)
- [Interfaces](#interfaces)
- [Implementations](#implementations)
- [GraphQL Schema](#graphql-schema)
- [Configuration](#configuration)
- [Dependencies](#dependencies)
- [Usage Examples](#usage-examples)

## Overview

**Port**: 7001 (Development), 8080 (Production)  
**Database**: BaseService DB (or shared database schema)  
**Purpose**: Core foundational service

The Base service provides:
- HTTP client factory management
- Integration API client configuration
- Example GraphQL endpoints
- Reference implementation for other services

## Service Responsibilities

### Primary Functions

1. **HTTP Client Management**
   - Provides configured HTTP clients
   - Manages HTTP client factory
   - Configures integration API clients

2. **Foundation Service**
   - Serves as template for other services
   - Demonstrates best practices
   - Provides reusable patterns

3. **Health Monitoring**
   - Service health checks
   - Dependency status monitoring
   - Readiness probes

## Interfaces

The Base service defines the following service contracts:

### IHttpService

**Namespace**: `Base.Interfaces.Services`  
**Purpose**: HTTP client factory management

```csharp
namespace Base.Interfaces.Services
{
    /// <summary>
    /// Service for managing HTTP client instances and integration API clients.
    /// </summary>
    public interface IHttpService
    {
        /// <summary>
        /// Gets the HTTP client factory instance.
        /// </summary>
        /// <returns>The HTTP client factory</returns>
        IHttpClientFactory HttpClientFactory();
        
        /// <summary>
        /// Gets a configured HTTP client for the Integrations API.
        /// </summary>
        /// <returns>Configured HTTP client for integration calls</returns>
        HttpClient GetIntegrationsApiClient();
    }
}
```

**Key Methods**:

| Method | Return Type | Purpose |
|--------|-------------|---------|
| `HttpClientFactory()` | `IHttpClientFactory` | Access to HTTP client factory |
| `GetIntegrationsApiClient()` | `HttpClient` | Pre-configured client for integrations |

## Implementations

### HttpService

**Location**: `Servers/Base/Services/Implementation/HttpService.cs`

**Description**: Concrete implementation of `IHttpService` that manages HTTP client instances.

**Key Features**:
- Leverages .NET's IHttpClientFactory for connection pooling
- Configures base addresses for integration APIs
- Handles HTTP client lifecycle management
- Implements retry policies and circuit breakers (if configured)

**Registration** (in `Program.cs`):
```csharp
builder.Services.AddScoped<IHttpService, HttpService>();
```

## GraphQL Schema

### Queries

The Base service exposes GraphQL queries for demonstration purposes. Standard queries include:

```graphql
query {
  # Example health check query
  health {
    status
    timestamp
  }
}
```

### Mutations

Example mutations for administrative operations:

```graphql
mutation {
  # Example configuration update
  updateConfiguration(input: {
    key: "settingName"
    value: "newValue"
  }) {
    success
    message
  }
}
```

### GraphQL Endpoint

**Development**: `https://localhost:7001/graphql/`  
**GraphQL Playground**: `https://localhost:7001/graphql/` (Development only)

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=BaseService;...",
    "ReadOnlyConnection": "Server=localhost;Database=BaseService;..."
  },
  "Auth0": {
    "Domain": "your-tenant.auth0.com",
    "Audience": "https://your-api-identifier"
  },
  "Flagsmith": {
    "EnvironmentKey": "your-environment-key",
    "ApiUrl": "https://edge.api.flagsmith.com/api/v1/"
  },
  "IntegrationsApi": {
    "BaseUrl": "https://integrations.example.com"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

### Environment-Specific Configuration

| Environment | Configuration File | Purpose |
|-------------|-------------------|---------|
| Development | `appsettings.Development.json` | Local development |
| DEV | `appsettings.DEV.json` | Development server |
| QA | `appsettings.QA.json` | Quality assurance |
| UAT | `appsettings.UAT.json` | User acceptance testing |
| Production | Environment variables | Secure production config |

### Required Environment Variables (Production)

```bash
DEFAULT_CONNECTION_STRING="Server=...;Database=BaseService;..."
READONLY_CONNECTION_STRING="Server=...;Database=BaseService;..."
AUTH0_DOMAIN="your-tenant.auth0.com"
AUTH0_AUDIENCE="https://your-api-identifier"
FLAGSMITH_ENVIRONMENT_KEY="your-key"
INTEGRATIONS_API_BASE_URL="https://integrations.production.com"
```

## Dependencies

### NuGet Packages

```xml
<ItemGroup>
  <!-- GraphQL -->
  <PackageReference Include="HotChocolate.AspNetCore" />
  <PackageReference Include="HotChocolate.Data" />
  
  <!-- Entity Framework -->
  <PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" />
  
  <!-- Authentication -->
  <PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" />
  
  <!-- Telemetry -->
  <PackageReference Include="OpenTelemetry.Extensions.Hosting" />
  <PackageReference Include="OpenTelemetry.Instrumentation.AspNetCore" />
</ItemGroup>
```

### Project References

```xml
<ItemGroup>
  <ProjectReference Include="..\..\Shared\BaseShared\BaseShared.csproj" />
  <ProjectReference Include="..\..\Shared\UserAuth\UserAuth.csproj" />
  <ProjectReference Include="..\..\Shared\FeatureFlag\FeatureFlag.csproj" />
  <ProjectReference Include="..\..\Shared\Culturalization\Culturalization.csproj" />
  <ProjectReference Include="..\..\Shared\Caching\Caching.csproj" />
</ItemGroup>
```

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access and common DTOs
- [[Shared UserAuth]] - Authentication and authorization
- [[Shared FeatureFlag]] - Feature flag management
- [[Shared Culturalization]] - Internationalization
- [[Shared Caching]] - Caching services

## Usage Examples

### Using IHttpService

**In a GraphQL Query**:
```csharp
public class Query
{
    public async Task<IntegrationData> GetIntegrationData(
        [Service] IHttpService httpService)
    {
        var client = httpService.GetIntegrationsApiClient();
        var response = await client.GetAsync("/api/data");
        
        if (response.IsSuccessStatusCode)
        {
            return await response.Content.ReadFromJsonAsync<IntegrationData>();
        }
        
        throw new Exception("Failed to fetch integration data");
    }
}
```

**In a Service Class**:
```csharp
public class DataSyncService
{
    private readonly IHttpService _httpService;
    private readonly ILogger<DataSyncService> _logger;
    
    public DataSyncService(
        IHttpService httpService,
        ILogger<DataSyncService> logger)
    {
        _httpService = httpService;
        _logger = logger;
    }
    
    public async Task SyncDataAsync()
    {
        var client = _httpService.GetIntegrationsApiClient();
        
        try
        {
            var response = await client.PostAsJsonAsync("/api/sync", new { });
            response.EnsureSuccessStatusCode();
            
            _logger.LogInformation("Data sync completed successfully");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Data sync failed");
            throw;
        }
    }
}
```

### GraphQL Query Examples

**Health Check**:
```graphql
query {
  health {
    status
    timestamp
    version
  }
}
```

**With Authorization**:
```graphql
# Include Authorization header
# Authorization: Bearer <your-jwt-token>

query {
  protectedData {
    id
    value
  }
}
```

## Running the Service

### Local Development

```bash
cd Servers/Base
dotnet run
```

The service will start at `https://localhost:7001`.

### Using Docker

```bash
docker build -t base-service .
docker run -p 8080:8080 base-service
```

### Testing GraphQL

1. Navigate to `https://localhost:7001/graphql/` in your browser
2. Use the GraphQL Playground to test queries
3. Add authentication headers when required

## Service Communication

### Calling Other Services

```csharp
// Example: Calling User Service from Base Service
public async Task<UserData> GetUserFromUserService(string userId)
{
    var client = _httpService.HttpClientFactory().CreateClient();
    client.BaseAddress = new Uri("https://localhost:7002");
    
    var response = await client.PostAsync("/graphql", new StringContent(
        @"{""query"": ""query { user(id: \""" + userId + @"\"") { id name email } }""}"
    ));
    
    return await response.Content.ReadFromJsonAsync<UserData>();
}
```

## Best Practices

### ✅ DO

- Use `IHttpService` for all HTTP client creation
- Implement proper error handling
- Log important operations
- Use dependency injection
- Follow the interface-first pattern
- Add XML documentation to public methods

### ❌ DON'T

- Create HttpClient instances directly with `new HttpClient()`
- Hardcode URLs or configuration values
- Expose implementation details in interfaces
- Skip error handling
- Ignore logging

## Troubleshooting

### Common Issues

**Issue**: Cannot connect to Integrations API  
**Solution**: Verify `IntegrationsApi:BaseUrl` in configuration

**Issue**: GraphQL endpoint returns 404  
**Solution**: Ensure you're accessing `/graphql/` with trailing slash

**Issue**: Authentication fails  
**Solution**: Check Auth0 configuration and ensure valid JWT token

## Related Pages

- [[Architecture Overview]] - System architecture
- [[Technology Stack]] - Technologies used
- [[Project Structure]] - Code organization
- [[Shared BaseShared]] - Shared data access library
- [[Development Setup]] - Getting started guide

## See Also

- [[Domain User Service]] - User management service
- [[Domain Contractor Service]] - Contractor operations
- [[Domain Integration Service]] - Integration patterns

---

**Last Updated**: November 2025  
**Version**: 1.0
