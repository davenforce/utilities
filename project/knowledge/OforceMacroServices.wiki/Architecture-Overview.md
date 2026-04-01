# Architecture Overview

This page provides a comprehensive overview of the Oforce Macro Services architecture, including key principles, patterns, and design decisions.

## Table of Contents

- [System Architecture](#system-architecture)
- [Core Architectural Principles](#core-architectural-principles)
- [Clean Architecture Layers](#clean-architecture-layers)
- [Microservices Boundaries](#microservices-boundaries)
- [Communication Patterns](#communication-patterns)
- [Why This Architecture](#why-this-architecture)

## System Architecture

Oforce Macro Services is a **microservices-based system** built on .NET 8, following **Clean Architecture** and **Domain-Driven Design** principles. The system is designed for:

- **Scalability**: Individual services can scale independently based on load
- **Maintainability**: Clear separation of concerns and bounded contexts
- **Testability**: Interface-driven design enables comprehensive testing
- **Reliability**: Fault isolation prevents cascading failures

### High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        Client Layer                              │
│  ┌──────────────────┐         ┌──────────────────┐             │
│  │  BaseClient      │         │   DAPClient      │             │
│  │  (Blazor WASM)   │         │   (Blazor WASM)  │             │
│  └──────────────────┘         └──────────────────┘             │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                     API Gateway / GraphQL                        │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Microservices Layer                           │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │   Base   │  │   User   │  │Contractor│  │ Document │       │
│  │  Service │  │  Service │  │ Service  │  │  Service │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │Enrollment│  │Insurance │  │Settlement│  │Integration│      │
│  │ Service  │  │  Service │  │  Service │  │  Service │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
│                                                                  │
│  ┌──────────┐                                                   │
│  │Scheduler │                                                   │
│  │ Service  │                                                   │
│  └──────────┘                                                   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Shared Libraries Layer                        │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ UserAuth │  │  Culture │  │  Feature │  │  Caching │       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │   Base   │  │ DWHProxy │  │  Auditor │  │  Shared  │       │
│  │  Shared  │  │          │  │          │  │Components│       │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    Infrastructure Layer                          │
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │   SQL    │  │  Auth0   │  │Flagsmith │  │   OTLP   │       │
│  │  Server  │  │          │  │          │  │ (Telemetry)│      │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────────────────────────────────────────────────┘
```

## Core Architectural Principles

### 1. Microservices Architecture

Each service represents a **distinct business domain** with:
- **Independent Database**: Each service manages its own data
- **Autonomous Deployment**: Services deploy independently
- **Isolated Failures**: Failures don't cascade across services
- **Technology Freedom**: Services can use different technologies if needed

### 2. GraphQL-First API Design

All services expose **GraphQL endpoints** providing:
- **Precise Data Fetching**: Clients request exactly what they need
- **Single Endpoint**: No need for multiple REST endpoints
- **Strong Typing**: Type-safe client code generation
- **Efficient Queries**: Built-in filtering, sorting, and pagination
- **Real-time Support**: GraphQL subscriptions (when needed)

### 3. Shared Kernel Pattern

Common concerns centralized in **Shared Libraries**:
- Authentication & Authorization
- Internationalization (i18n)
- Feature Flag Management
- Caching Services
- Audit Logging
- Reusable UI Components

### 4. Dependency Injection

- **Constructor Injection**: All dependencies injected via constructors
- **Interface-Based**: Services depend on abstractions, not implementations
- **.NET DI Container**: Using built-in dependency injection
- **Service Lifetimes**: Appropriate lifetimes (Scoped, Singleton, Transient)

### 5. Environment-Aware Configuration

Different settings for each environment:
- **Development**: `appsettings.Development.json`
- **DEV**: `appsettings.DEV.json`
- **QA**: `appsettings.QA.json`
- **UAT**: `appsettings.UAT.json`
- **Production**: Environment variables

## Clean Architecture Layers

The system follows **Clean Architecture** principles with clear layer boundaries:

### Dependency Flow

```
┌─────────────────────────────────────────┐
│     Presentation Layer                   │
│  (GraphQL Queries, Mutations,           │
│   Controllers)                           │
└─────────────────────────────────────────┘
             ↓ depends on
┌─────────────────────────────────────────┐
│     Application Layer                    │
│  (Services, Business Logic,              │
│   Use Cases)                             │
└─────────────────────────────────────────┘
             ↓ depends on
┌─────────────────────────────────────────┐
│     Domain Layer                         │
│  (Entities, Interfaces,                  │
│   Domain Logic)                          │
└─────────────────────────────────────────┘
             ↓ depends on
┌─────────────────────────────────────────┐
│     Infrastructure Layer                 │
│  (EF Core, External APIs,                │
│   Database Access)                       │
└─────────────────────────────────────────┘
```

### The Dependency Rule

**Dependencies point inward** - outer layers depend on inner layers, never the reverse:

✅ **Allowed Dependencies**:
- Presentation → Application
- Application → Domain
- Infrastructure → Domain
- GraphQL → Services → Interfaces

❌ **Forbidden Dependencies**:
- Domain → Infrastructure
- Domain → Application
- Entities → EF Core
- Interfaces → Implementations

### Layer Responsibilities

**Presentation Layer** (GraphQL/Controllers):
- Expose APIs to clients
- Handle HTTP/GraphQL requests
- Input validation
- Response formatting
- Authorization enforcement

**Application Layer** (Services):
- Business logic implementation
- Use case orchestration
- Transaction management
- Service coordination
- Business rule enforcement

**Domain Layer** (Entities/Interfaces):
- Domain entities (pure models)
- Business interfaces
- Domain rules and validations
- Core business concepts
- No framework dependencies

**Infrastructure Layer** (EF Core/APIs):
- Database access (Entity Framework)
- External API integrations
- File system operations
- Infrastructure services
- Framework-specific code

## Microservices Boundaries

Each microservice is a **bounded context** with clear responsibilities:

### Service Characteristics

Every microservice:
1. **Owns Its Data**: Has its own database/schema
2. **Independent API**: Exposes its own GraphQL endpoint
3. **Autonomous Deployment**: Can be deployed independently
4. **Self-Contained**: Contains all necessary business logic
5. **Loosely Coupled**: Minimal dependencies on other services

### Domain Service List

| Service | Domain Responsibility | Key Entities |
|---------|----------------------|--------------|
| **Base** | Core/foundational services | Configuration, Health |
| **User** | User management | User, Profile, Permissions |
| **Contractor** | Contractor operations | Contractor, Contract |
| **Document** | Document management | Document, File, Metadata |
| **Enrollment** | Enrollment processes | Enrollment, Application |
| **Insurance** | Insurance operations | Policy, Claim, Coverage |
| **Settlement** | Settlement processing | Settlement, Payment |
| **Integration** | External integrations | Integration Config, Sync |
| **Scheduler** | Scheduled jobs | Job, Schedule, Execution |

### Service Independence

**Each service includes**:
```
Servers/[ServiceName]/
├── GraphQL/              # GraphQL schema and resolvers
├── Services/             # Business logic
├── Interfaces/           # Service contracts
├── Integrations/         # External API clients
├── Models/               # DTOs and domain models
└── Program.cs            # Service configuration
```

## Communication Patterns

### Inter-Service Communication

**Current Pattern**: HTTP/GraphQL
- Services expose GraphQL APIs
- Other services consume via HTTP
- Synchronous request/response

**Future Patterns** (when needed):
- **Event-Driven**: Asynchronous messaging
- **GraphQL Federation**: Unified API gateway
- **Service Mesh**: Advanced routing and resilience

### Client-Service Communication

**Blazor WebAssembly → GraphQL**:
1. Client uses StrawberryShake GraphQL client
2. Type-safe, generated client code
3. Automatic serialization/deserialization
4. Built-in error handling

**Authentication Flow**:
1. Client authenticates with Auth0
2. Receives JWT access token
3. Includes token in GraphQL requests
4. Server validates token and permissions

## Why This Architecture?

### Microservices Benefits

**Independent Deployment**:
- Deploy services separately
- Reduce deployment risk
- Faster release cycles
- Independent scaling

**Team Autonomy**:
- Teams own services end-to-end
- Reduced coordination overhead
- Parallel development
- Clear ownership

**Technology Flexibility**:
- Choose best tool for each service
- Incremental technology adoption
- Different databases per service
- Service-specific optimizations

**Fault Isolation**:
- Failures contained to services
- Graceful degradation
- Better error boundaries
- Improved system reliability

### GraphQL Benefits

**Efficient Data Fetching**:
- Clients request exact data needed
- No over-fetching or under-fetching
- Single request for multiple resources
- Reduced network overhead

**Type Safety**:
- Strong schema definition
- Generated client types
- Compile-time validation
- Better developer experience

**Developer Productivity**:
- Self-documenting API
- GraphQL Playground for testing
- Introspection capabilities
- Rapid iteration

### Clean Architecture Benefits

**Maintainability**:
- Clear separation of concerns
- Easy to locate code
- Predictable structure
- Reduced cognitive load

**Testability**:
- Interface-based design
- Easy to mock dependencies
- Unit test isolation
- Comprehensive test coverage

**Flexibility**:
- Swap implementations easily
- Change frameworks without rewriting
- Adapt to new requirements
- Technology-agnostic core

## Related Pages

- [[Technology Stack]] - Detailed technology information
- [[Project Structure]] - Repository organization
- [[Domain Base Service]] - Example domain service
- [[Development Setup]] - Getting started guide

---

**Last Updated**: November 2025  
**Version**: 1.0
