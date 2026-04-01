# Domain: User Service

The User service manages user accounts, profiles, permissions, and authentication-related operations within the Oforce Macro Services system.

## Table of Contents

- [Overview](#overview)
- [Service Responsibilities](#service-responsibilities)
- [Interfaces](#interfaces)
- [GraphQL Schema](#graphql-schema)
- [Configuration](#configuration)
- [Dependencies](#dependencies)
- [Usage Examples](#usage-examples)

## Overview

**Port**: 7002 (Development), 8080 (Production)  
**Database**: UserService DB  
**Purpose**: User management and operations

The User service provides:
- User account management (CRUD operations)
- User profile management
- Permission and role management
- User authentication state
- User search and filtering

## Service Responsibilities

### Primary Functions

1. **User Account Management**
   - Create, read, update, delete user accounts
   - Manage user profiles and metadata
   - Handle user status (active, inactive, suspended)

2. **Permission Management**
   - Assign and revoke permissions
   - Manage role-based access control
   - Permission inheritance and groups

3. **User Search & Filtering**
   - Search users by various criteria
   - Filter and sort user lists
   - Advanced user queries

4. **Profile Operations**
   - Update user preferences
   - Manage user settings
   - Profile customization

## Interfaces

### IHttpService

**Namespace**: `User.Interfaces.Services`  
**Purpose**: HTTP client factory management (inherited pattern)

```csharp
namespace User.Interfaces.Services
{
    public interface IHttpService
    {
        IHttpClientFactory HttpClientFactory();
        HttpClient GetIntegrationsApiClient();
    }
}
```

### Additional Service Interfaces

The User service likely includes additional interfaces such as:

- `IUserService` - Core user management operations
- `IUserProfileService` - Profile-specific operations
- `IPermissionService` - Permission management
- `IUserSearchService` - Search and query operations

## GraphQL Schema

### Queries

```graphql
query {
  # Get all users with filtering and sorting
  users(
    where: { email: { contains: "@example.com" } }
    order: { createdAt: DESC }
    take: 10
  ) {
    id
    name
    email
    createdAt
    isActive
  }
  
  # Get specific user by ID
  user(id: "guid-here") {
    id
    name
    email
    phoneNumber
    roles
    permissions
    profile {
      avatar
      bio
      preferences
    }
  }
  
  # Search users
  searchUsers(query: "john", limit: 20) {
    id
    name
    email
    matchScore
  }
}
```

### Mutations

```graphql
mutation {
  # Create new user
  createUser(input: {
    name: "John Doe"
    email: "john.doe@example.com"
    phoneNumber: "+1234567890"
  }) {
    id
    name
    email
    createdAt
  }
  
  # Update user
  updateUser(
    id: "guid-here"
    input: {
      name: "John Smith"
      phoneNumber: "+0987654321"
    }
  ) {
    id
    name
    email
    updatedAt
  }
  
  # Assign permission
  assignPermission(
    userId: "guid-here"
    permission: "read:Documents"
  ) {
    success
    message
  }
  
  # Deactivate user
  deactivateUser(id: "guid-here") {
    success
    message
  }
}
```

### Authorization

All mutations and sensitive queries require appropriate permissions:

```csharp
[Authorize(Policy = "ReadUsers")]   // For queries
[Authorize(Policy = "WriteUsers")]  // For mutations
[Authorize(Policy = "DeleteUsers")] // For deletions
```

## Configuration

### appsettings.json

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=UserService;...",
    "ReadOnlyConnection": "Server=localhost;Database=UserService;..."
  },
  "Auth0": {
    "Domain": "your-tenant.auth0.com",
    "Audience": "https://your-api-identifier",
    "ManagementApiClientId": "your-management-client-id",
    "ManagementApiClientSecret": "your-management-secret"
  },
  "UserService": {
    "DefaultUserRole": "User",
    "PasswordResetExpiration": "24:00:00",
    "MaxLoginAttempts": 5
  }
}
```

## Dependencies

### Shared Library Dependencies

- [[Shared BaseShared]] - Data access and common DTOs
- [[Shared UserAuth]] - Authentication and authorization
- [[Shared FeatureFlag]] - Feature flag management
- [[Shared Culturalization]] - Internationalization
- [[Shared Caching]] - Caching user profiles and permissions
- [[Shared Auditor]] - Audit logging for user operations

## Usage Examples

### Query User Information

```csharp
public class Query
{
    [UseProjection]
    [UseFiltering]
    [UseSorting]
    [Authorize(Policy = "ReadUsers")]
    public IQueryable<User> GetUsers([Service] DataContext context)
    {
        return context.Users;
    }
    
    [Authorize(Policy = "ReadUsers")]
    public async Task<User?> GetUserById(
        Guid id,
        [Service] IUserService userService)
    {
        return await userService.GetUserByIdAsync(id);
    }
}
```

### Create User

```csharp
public class Mutation
{
    [Authorize(Policy = "WriteUsers")]
    public async Task<User> CreateUser(
        CreateUserInput input,
        [Service] IUserService userService,
        [Service] IAuditorService auditor)
    {
        var user = await userService.CreateUserAsync(input);
        
        await auditor.LogAsync(new AuditEntry
        {
            Action = "UserCreated",
            EntityType = "User",
            EntityId = user.Id.ToString(),
            Data = new { user.Email, user.Name }
        });
        
        return user;
    }
}
```

### Client-Side Query (Blazor)

```csharp
@inject IUserClient UserClient

<h3>User List</h3>

@if (users != null)
{
    <table>
        @foreach (var user in users)
        {
            <tr>
                <td>@user.Name</td>
                <td>@user.Email</td>
                <td>@user.CreatedAt.ToShortDateString()</td>
            </tr>
        }
    </table>
}

@code {
    private IReadOnlyList<UserDto>? users;
    
    protected override async Task OnInitializedAsync()
    {
        var result = await UserClient.GetUsers.ExecuteAsync();
        users = result.Data?.Users;
    }
}
```

## Best Practices

### ✅ DO

- Always validate user input
- Use Auth0 for authentication
- Cache user profiles appropriately
- Log all user modifications
- Implement soft deletes
- Use read-only contexts for queries
- Implement rate limiting for sensitive operations

### ❌ DON'T

- Store passwords in the database (use Auth0)
- Expose sensitive user data without authorization
- Skip input validation
- Allow direct user deletion without audit
- Cache sensitive information indefinitely

## Security Considerations

- All user operations are authenticated via Auth0 JWT
- Permissions enforced at GraphQL resolver level
- Sensitive data (SSN, financial info) encrypted at rest
- User deletions are soft deletes with audit trails
- PII handling complies with privacy regulations

## Related Pages

- [[Architecture Overview]] - System architecture
- [[Domain Base Service]] - Base service pattern
- [[Shared UserAuth]] - Authentication library
- [[Shared Auditor]] - Audit logging

---

**Last Updated**: November 2025  
**Version**: 1.0
