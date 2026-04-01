# Project Structure

This page documents the repository organization, folder conventions, and structural patterns used throughout the Oforce Macro Services codebase.

## Table of Contents

- [Repository Overview](#repository-overview)
- [Top-Level Structure](#top-level-structure)
- [Microservice Structure](#microservice-structure)
- [Shared Library Structure](#shared-library-structure)
- [Client Application Structure](#client-application-structure)
- [Naming Conventions](#naming-conventions)
- [Configuration Files](#configuration-files)

## Repository Overview

The Oforce Macro Services repository follows a **monorepo** structure where all microservices, shared libraries, clients, and tests reside in a single repository. This approach provides:

- **Code Sharing**: Easy to share code between services
- **Atomic Commits**: Changes across multiple services in a single commit
- **Consistent Versioning**: All services versioned together
- **Simplified Dependencies**: No complex package management between services
- **Unified Build**: Single build pipeline for all services

## Top-Level Structure

```
OforceMacroServices/
├── Clients/                    # Frontend Blazor applications
├── Servers/                    # Backend microservices
├── Shared/                     # Cross-cutting concern libraries
├── Tests/                      # Test projects (one per service)
├── .gitattributes             # Git attributes configuration
├── .gitignore                 # Git ignore patterns
├── OforceMacroServices.sln    # Solution file
├── README.md                  # Main documentation
├── DEVELOPER_EXPECTATIONS.md   # Development standards
├── DEVELOPER_ONBOARDING.md     # Onboarding guide
├── DEVELOPER_SCENARIOS.md      # Common scenarios
└── DEVELOPER_HANDS_ON_TASKS.md # Practical exercises
```

### Key Directories

| Directory | Purpose | Count |
|-----------|---------|-------|
| `Clients/` | Blazor WebAssembly applications | 2 |
| `Servers/` | Backend microservices | 9 |
| `Shared/` | Shared libraries | 8 |
| `Tests/` | Test projects | 9 |

## Microservice Structure

Every microservice in the `Servers/` directory follows a **consistent structure** to ensure maintainability and predictability.

### Standard Microservice Layout

```
Servers/[ServiceName]/
├── Controllers/              # REST API controllers (optional)
│   └── HomeController.cs
│
├── GraphQL/                 # GraphQL schema and resolvers
│   ├── Query.cs            # Query operations
│   ├── Mutation.cs         # Mutation operations
│   └── Types/              # Custom GraphQL types
│
├── Services/               # Business logic implementation
│   └── Implementation/
│       └── [ServiceName]Service.cs
│
├── Interfaces/             # Service contracts
│   └── Services/
│       └── I[ServiceName]Service.cs
│
├── Integrations/           # External API clients
│   └── [Integration]Client.cs
│
├── Models/                 # DTOs and domain models (optional)
│   ├── DTOs/
│   └── Entities/
│
├── Properties/             # Project properties
│   └── launchSettings.json
│
├── bin/                    # Build output (git ignored)
├── obj/                    # Build artifacts (git ignored)
│
├── appsettings.json        # Base configuration
├── appsettings.Development.json
├── appsettings.DEV.json
├── appsettings.QA.json
├── appsettings.UAT.json
├── [ServiceName].csproj    # Project file
├── [ServiceName].http      # HTTP test file
├── Program.cs              # Service entry point
└── WeatherForecast.cs      # Example model (to remove)
```

### Service Configuration Files

Each service includes multiple environment-specific configuration files:

| File | Environment | Purpose |
|------|-------------|---------|
| `appsettings.json` | All | Base settings |
| `appsettings.Development.json` | Local Dev | Developer machine settings |
| `appsettings.DEV.json` | DEV Server | Development server |
| `appsettings.QA.json` | QA | Quality assurance testing |
| `appsettings.UAT.json` | UAT | User acceptance testing |
| Environment Variables | Production | Secure production configuration |

### Example: Base Service Structure

```
Servers/Base/
├── Controllers/
│   └── HomeController.cs
├── GraphQL/
│   ├── Query.cs
│   ├── Mutation.cs
│   └── Types/
├── Services/
│   └── Implementation/
│       └── HttpService.cs
├── Interfaces/
│   └── Services/
│       └── IHttpService.cs
├── Integrations/
│   └── IntegrationApiClient.cs
└── Program.cs
```

### Current Microservices

| Service | Port (Dev) | Purpose |
|---------|-----------|---------|
| **Base** | 7001 | Core/foundational service |
| **User** | 7002 | User management |
| **Contractor** | 7003 | Contractor operations |
| **Document** | 7004 | Document management |
| **Enrollment** | 7005 | Enrollment processes |
| **Insurance** | 7006 | Insurance operations |
| **Settlement** | 7007 | Settlement processing |
| **Integration** | 7008 | External integrations |
| **Authorization** | 7009 | Authorization service |

> **Note**: In production, all services run on port 8080 within their containers.

## Shared Library Structure

Shared libraries in the `Shared/` directory provide cross-cutting functionality used across multiple services.

### Standard Shared Library Layout

```
Shared/[LibraryName]/
├── Interfaces/              # Service contracts
│   └── I[Service]Service.cs
│
├── Services/               # Service implementations
│   └── [Service]Service.cs
│
├── Extensions/             # DI registration extensions
│   └── [LibraryName]ServiceCollectionExtensions.cs
│
├── Models/                 # DTOs and configuration
│   ├── [Model].cs
│   └── [LibraryName]Options.cs
│
├── bin/                    # Build output (git ignored)
├── obj/                    # Build artifacts (git ignored)
│
├── [LibraryName].csproj   # Project file
└── README.md              # Library documentation (REQUIRED)
```

### Shared Library Pattern

All shared libraries follow this pattern:

1. **Interfaces** - Define service contracts
2. **Implementations** - Concrete implementations
3. **Extensions** - `AddXXX()` methods for DI registration
4. **Models** - DTOs and configuration classes
5. **README.md** - Complete usage documentation

### Example: UserAuth Library

```
Shared/UserAuth/
├── Interfaces/
│   ├── IUserProfileService.cs
│   └── ITokenValidationService.cs
├── Services/
│   ├── UserProfileService.cs
│   └── TokenValidationService.cs
├── Extensions/
│   └── UserAuthServiceCollectionExtensions.cs
├── Models/
│   ├── UserProfile.cs
│   └── Auth0Options.cs
└── README.md
```

### Current Shared Libraries

| Library | Purpose |
|---------|---------|
| **BaseShared** | Common DTOs, EF Core setup |
| **UserAuth** | Authentication & authorization |
| **Culturalization** | Internationalization (i18n) |
| **FeatureFlag** | Feature flag management |
| **Caching** | Caching services |
| **DWHProxy** | Data warehouse proxy |
| **Auditor** | Audit logging |
| **SharedComponents** | Reusable Blazor components |

## Client Application Structure

Blazor WebAssembly applications in the `Clients/` directory follow standard Blazor conventions.

### Standard Client Layout

```
Clients/[ClientName]/
├── wwwroot/                # Static assets
│   ├── css/               # Stylesheets
│   ├── js/                # JavaScript files
│   ├── images/            # Images
│   ├── appsettings.json   # Client configuration
│   └── index.html         # HTML host page
│
├── Pages/                 # Routable pages
│   ├── Home.razor
│   ├── Counter.razor
│   └── FetchData.razor
│
├── Layout/                # Layout components
│   ├── MainLayout.razor
│   └── NavMenu.razor
│
├── Component/             # Reusable components
│   └── [Component].razor
│
├── Services/              # Client-side services
│   └── [Service].cs
│
├── Properties/            # Project properties
│   └── launchSettings.json
│
├── bin/                   # Build output (git ignored)
├── obj/                   # Build artifacts (git ignored)
│
├── _Imports.razor         # Global using statements
├── App.razor              # Root component
├── [ClientName].csproj    # Project file
└── Program.cs             # Client entry point
```

### Current Client Applications

| Client | Purpose | Port (Dev) |
|--------|---------|-----------|
| **BaseClient** | Main application | 7002 |
| **DAPClient** | DAP-specific application | 7003 |

## Naming Conventions

### Project Naming

- **Servers**: `[ServiceName]` (e.g., `Base`, `User`, `Contractor`)
- **Shared**: `[LibraryName]` (e.g., `UserAuth`, `FeatureFlag`)
- **Clients**: `[ClientName]Client` (e.g., `BaseClient`, `DAPClient`)
- **Tests**: `[ServiceName]Test` (e.g., `BaseTest`, `UserTest`)

### File Naming

- **Classes**: Match class name (e.g., `UserService.cs` for `class UserService`)
- **Interfaces**: Match interface name (e.g., `IUserService.cs` for `interface IUserService`)
- **Razor Components**: PascalCase (e.g., `UserProfile.razor`)
- **Configuration**: Standard names (e.g., `appsettings.json`, `Program.cs`)

### Namespace Conventions

```csharp
// Servers
namespace OforceMacroServices.Servers.[ServiceName];
namespace OforceMacroServices.Servers.[ServiceName].Services;
namespace OforceMacroServices.Servers.[ServiceName].Interfaces;

// Shared
namespace OforceMacroServices.Shared.[LibraryName];
namespace OforceMacroServices.Shared.[LibraryName].Services;
namespace OforceMacroServices.Shared.[LibraryName].Interfaces;

// Clients
namespace OforceMacroServices.Clients.[ClientName];
namespace OforceMacroServices.Clients.[ClientName].Pages;
namespace OforceMacroServices.Clients.[ClientName].Services;
```

## Configuration Files

### Solution File

**OforceMacroServices.sln**:
- Contains all projects (services, shared libraries, clients, tests)
- Organized by solution folders
- Enables building entire solution at once

### Git Configuration

**.gitignore**:
```
bin/
obj/
*.user
*.suo
.vs/
appsettings.Development.json  # If it contains secrets
```

**.gitattributes**:
```
* text=auto
*.cs text diff=csharp
*.razor text
*.json text
```

### EditorConfig (Recommended)

**.editorconfig** (if present):
- Defines coding style
- Enforced by IDE
- Ensures consistency across team

## Project References

### Typical Dependency Graph

```
┌─────────────────┐
│   Microservice  │
└────────┬────────┘
         │ references
         ↓
┌─────────────────┐
│ Shared Libraries│
└────────┬────────┘
         │ references
         ↓
┌─────────────────┐
│  BaseShared     │
└─────────────────┘
```

### Example Project References

**Server → Shared**:
```xml
<ItemGroup>
  <ProjectReference Include="..\..\Shared\BaseShared\BaseShared.csproj" />
  <ProjectReference Include="..\..\Shared\UserAuth\UserAuth.csproj" />
  <ProjectReference Include="..\..\Shared\FeatureFlag\FeatureFlag.csproj" />
  <ProjectReference Include="..\..\Shared\Culturalization\Culturalization.csproj" />
</ItemGroup>
```

**Client → Shared**:
```xml
<ItemGroup>
  <ProjectReference Include="..\..\Shared\SharedComponents\SharedComponents.csproj" />
  <ProjectReference Include="..\..\Shared\Culturalization\Culturalization.csproj" />
</ItemGroup>
```

## Test Project Structure

Test projects mirror the service structure:

```
Tests/[ServiceName]Test/
├── Services/
│   └── [ServiceName]ServiceTests.cs
├── GraphQL/
│   ├── QueryTests.cs
│   └── MutationTests.cs
├── Integration/
│   └── IntegrationTests.cs
└── [ServiceName]Test.csproj
```

### Test Naming Convention

```
[MethodName]_[StateUnderTest]_[ExpectedBehavior]

Examples:
- GetUserById_WhenUserExists_ReturnsUser
- CreateUser_WithInvalidEmail_ThrowsValidationException
```

## Build and Output

### Build Output Structure

```
bin/
├── Debug/
│   └── net8.0/
│       ├── [ProjectName].dll
│       ├── [ProjectName].pdb
│       └── appsettings.json (copied)
└── Release/
    └── net8.0/
        └── (similar structure)
```

### Publish Output

```
publish/
└── [ServiceName]/
    ├── [ServiceName].dll
    ├── appsettings.json
    ├── wwwroot/ (for web projects)
    └── (all dependencies)
```

## Best Practices

### ✅ DO

- Follow the standard directory structure for new services
- Create README.md for all shared libraries
- Use consistent naming conventions
- Keep configuration in appsettings files
- Organize code by feature/layer
- Include XML documentation

### ❌ DON'T

- Mix different concerns in same directory
- Create deeply nested folder structures
- Use generic names like "Helpers" or "Utilities"
- Put business logic in Program.cs
- Commit bin/ or obj/ directories
- Hardcode configuration values

## Related Pages

- [[Architecture Overview]] - System architecture principles
- [[Domain Base Service]] - Example service structure
- [[Shared UserAuth]] - Example shared library
- [[Development Setup]] - Setting up the development environment

---

**Last Updated**: November 2025  
**Version**: 1.0
