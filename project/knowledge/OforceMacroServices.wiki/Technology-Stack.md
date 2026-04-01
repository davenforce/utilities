# Technology Stack

This page provides detailed information about all technologies, frameworks, libraries, and tools used in the Oforce Macro Services system.

## Table of Contents

- [Core Framework](#core-framework)
- [Frontend Technologies](#frontend-technologies)
- [Backend Technologies](#backend-technologies)
- [Data & Storage](#data--storage)
- [Authentication & Authorization](#authentication--authorization)
- [Observability & Monitoring](#observability--monitoring)
- [Development Tools](#development-tools)
- [External Services](#external-services)

## Core Framework

### .NET 8

**Version**: 8.0 (LTS)  
**Purpose**: Primary runtime and framework for all services

**Key Features Used**:
- Modern C# 12 language features
- Minimal APIs
- Improved performance
- Native AOT compilation support
- Enhanced JSON serialization
- Built-in dependency injection

**Why .NET 8**:
- Long-term support (LTS) with 3 years of support
- Cross-platform (Windows, Linux, macOS)
- High performance and low latency
- Rich ecosystem and tooling
- Strong typing and compile-time safety

## Frontend Technologies

### Blazor WebAssembly

**Version**: .NET 8  
**Purpose**: Client-side single-page applications (SPAs)

**Architecture**:
- Runs entirely in the browser
- C# code compiled to WebAssembly
- No server-side rendering required
- Progressive Web App (PWA) capable

**Key Features**:
- Component-based architecture
- Two-way data binding
- Dependency injection
- Routing
- State management
- JavaScript interop

**Why Blazor WebAssembly**:
- Full-stack C# development
- Code sharing between client and server
- Type safety across the stack
- Rich component ecosystem
- Strong tooling support in Visual Studio

### StrawberryShake

**Version**: Latest (13.x)  
**Purpose**: GraphQL client for Blazor applications

**Features**:
- Code generation from GraphQL schemas
- Type-safe queries and mutations
- Automatic serialization/deserialization
- Built-in caching
- Observable queries
- Error handling

**Benefits**:
- Compile-time validation of GraphQL queries
- IntelliSense support in IDE
- Reduced boilerplate code
- Automatic updates on schema changes

## Backend Technologies

### HotChocolate GraphQL

**Version**: 13.x (Latest)  
**Purpose**: GraphQL server implementation

**Features**:
- Schema-first or code-first approach
- Query optimization
- DataLoader for batching
- Filtering and sorting
- Pagination
- Subscriptions (real-time)
- Authorization directives
- Custom middleware

**Integrated Tools**:
- `[UseProjection]` - Entity Framework projection
- `[UseFiltering]` - Dynamic filtering
- `[UseSorting]` - Dynamic sorting
- `[Authorize]` - Authorization policies

**Why HotChocolate**:
- Native .NET GraphQL server
- Best performance in .NET ecosystem
- Rich feature set
- Active development and community
- Excellent documentation

### ASP.NET Core

**Version**: 8.0  
**Purpose**: Web framework for hosting services

**Features Used**:
- Minimal APIs
- Middleware pipeline
- CORS configuration
- Authentication/Authorization
- Health checks
- Logging infrastructure

### Entity Framework Core

**Version**: 8.0  
**Purpose**: Object-Relational Mapping (ORM)

**Features**:
- Code-first migrations
- LINQ queries
- Change tracking
- Lazy/eager loading
- Query optimization
- Connection resiliency

**Patterns Used**:
- Repository pattern
- Unit of Work
- Read/Write separation
- Read-only contexts for queries

**Why EF Core 8**:
- JSON column support
- Improved performance
- Better LINQ translation
- Temporal tables support
- Better bulk operations

## Data & Storage

### SQL Server

**Version**: 2019+  
**Purpose**: Primary relational database

**Features Used**:
- Transactions
- Stored procedures (minimal)
- Indexes and query optimization
- Full-text search
- Temporal tables
- JSON support

**Database per Service**:
- Each microservice has its own database
- Logical or physical separation
- Independent schema evolution
- Service data ownership

### Caching Strategy

**In-Memory Cache** (IMemoryCache):
- User profiles
- Feature flags
- Configuration data
- Session data

**Distributed Cache** (Future):
- Redis for distributed scenarios
- Session state
- Output caching

## Authentication & Authorization

### Auth0

**Type**: Cloud-based identity platform  
**Purpose**: Authentication and user management

**Features Used**:
- OAuth 2.0 / OpenID Connect
- JWT token management
- Social login providers
- Multi-factor authentication (MFA)
- User management API
- Role-based access control (RBAC)

**Integration**:
- `Microsoft.AspNetCore.Authentication.JwtBearer` for API
- `Auth0.AspNetCore.Authentication` for web apps
- Custom `IUserProfileService` for profile management

**Configuration**:
```json
{
  "Auth0": {
    "Domain": "your-tenant.auth0.com",
    "Audience": "https://your-api-identifier",
    "ClientId": "your-client-id"
  }
}
```

### Permission-Based Authorization

**Permissions** (Auth0 Claims):
- `read:Users`
- `write:Users`
- `delete:Users`
- `read:Documents`
- `write:Documents`
- etc.

**Policy-Based Authorization**:
```csharp
[Authorize(Policy = "ReadUsers")]
public async Task<User> GetUserAsync(Guid id)
```

## Observability & Monitoring

### OpenTelemetry

**Version**: Latest  
**Purpose**: Distributed tracing, metrics, and logging

**Components**:
- **Tracing**: Distributed request tracing
- **Metrics**: Performance counters and gauges
- **Logging**: Structured log aggregation

**Instrumentation**:
- Automatic ASP.NET Core instrumentation
- Custom activity sources
- HTTP client instrumentation
- Database instrumentation

**Exporters**:
- OTLP (OpenTelemetry Protocol)
- Compatible with Jaeger, Prometheus, Grafana
- Application Insights (Azure)

**Configuration**:
```csharp
builder.Services.AddOpenTelemetry()
    .ConfigureResource(resource => resource
        .AddService(serviceName))
    .WithTracing(tracing => tracing
        .AddAspNetCoreInstrumentation()
        .AddOtlpExporter())
    .WithMetrics(metrics => metrics
        .AddAspNetCoreInstrumentation()
        .AddOtlpExporter());
```

### Logging

**Providers**:
- Console (Development)
- Debug (Development)
- OpenTelemetry (Production)
- Application Insights (Azure)

**Structured Logging**:
```csharp
_logger.LogInformation("User {UserId} performed {Action}", userId, action);
```

## Development Tools

### Visual Studio 2022

**Purpose**: Primary IDE for development

**Key Extensions**:
- ReSharper (optional)
- GitHub Copilot
- Web Essentials
- GraphQL extension

### Visual Studio Code

**Purpose**: Lightweight alternative IDE

**Key Extensions**:
- C# Dev Kit
- GraphQL extension
- ESLint (for any JS)
- Prettier

### Git

**Version Control**: Git with GitHub  
**Workflow**: Feature branches, Pull Requests

### .NET CLI

**Commands Used**:
```bash
dotnet build
dotnet run
dotnet test
dotnet ef migrations add
dotnet ef database update
dotnet restore
dotnet publish
```

### Docker

**Purpose**: Containerization (production deployment)

**Container Strategy**:
- Each service runs in its own container
- Multi-stage builds for optimization
- Alpine-based images for smaller size
- Port 8080 for all services

## External Services

### Flagsmith

**Type**: Feature flag management platform  
**Purpose**: Feature toggles and A/B testing

**Features Used**:
- Feature flags (boolean)
- Remote configuration (key-value)
- User segmentation
- Environment management

**Integration**:
- Custom `IFeatureFlagService`
- `IFlagsmithService` for API access
- Caching for performance

**Benefits**:
- Deploy features without code changes
- Gradual rollouts
- A/B testing capabilities
- Kill switches for incidents

### NuGet Packages

**Key Dependencies**:

```xml
<!-- GraphQL -->
<PackageReference Include="HotChocolate.AspNetCore" />
<PackageReference Include="HotChocolate.Data" />
<PackageReference Include="HotChocolate.Data.EntityFramework" />
<PackageReference Include="StrawberryShake.Blazor" />

<!-- Entity Framework -->
<PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Design" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Tools" />

<!-- Authentication -->
<PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" />
<PackageReference Include="Auth0.AspNetCore.Authentication" />

<!-- Telemetry -->
<PackageReference Include="OpenTelemetry.Extensions.Hosting" />
<PackageReference Include="OpenTelemetry.Instrumentation.AspNetCore" />
<PackageReference Include="OpenTelemetry.Exporter.OpenTelemetryProtocol" />

<!-- Testing -->
<PackageReference Include="xUnit" />
<PackageReference Include="Moq" />
<PackageReference Include="FluentAssertions" />
```

## Environment & Deployment

### Development Environment

**Operating Systems**: Windows, macOS, Linux  
**Minimum Requirements**:
- .NET 8 SDK
- SQL Server (LocalDB or Express)
- 8GB RAM minimum (16GB recommended)
- Visual Studio 2022 or VS Code

### Production Environment

**Container Platform**: Docker + Kubernetes (or similar)  
**Database**: SQL Server 2019+  
**Configuration**: Environment variables  
**Monitoring**: OpenTelemetry-compatible backend

### CI/CD

**Build Pipeline**:
1. Restore dependencies
2. Build solution
3. Run tests
4. Run linters
5. Build Docker images
6. Push to container registry

**Deployment Strategy**:
- Blue-green deployments
- Rolling updates
- Automatic rollback on failure

## Version Matrix

| Technology | Version | Release Date | Support End |
|------------|---------|--------------|-------------|
| .NET | 8.0 | Nov 2023 | Nov 2026 |
| C# | 12 | Nov 2023 | - |
| Entity Framework Core | 8.0 | Nov 2023 | Nov 2026 |
| HotChocolate | 13.x | 2023 | Active |
| SQL Server | 2019+ | 2019 | 2030 |
| Auth0 | Cloud | - | - |
| Flagsmith | Cloud | - | - |

## Related Pages

- [[Architecture Overview]] - System architecture
- [[Project Structure]] - Repository organization
- [[Development Setup]] - Setting up development environment
- [[Deployment Guide]] - Production deployment information

---

**Last Updated**: November 2025  
**Version**: 1.0
