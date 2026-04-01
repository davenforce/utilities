# Authorization Pattern (ENG-24310)

## Implementation

Following ENG-23861 pattern: Policy-based authorization until OpenFGA ReBAC is wired.

## Configuration

**File**: `OforceMacroServices/Servers/API/Program.cs`

```csharp
// Configure authorization policies (ENG-24310 - following ENG-23861 pattern)
builder.Services.AddAuthorization(options =>
{
    // Contractor permissions
    options.AddPolicy("ReadContractors", policy =>
        policy.RequireClaim("permissions", "read:Contractors"));

    options.AddPolicy("WriteContractors", policy =>
        policy.RequireClaim("permissions", "write:Contractors"));

    // TODO (ENG-XXXXX): Replace policy-based auth with OpenFGA ReBAC
    // - Inject IFgaAuthzService from FgaClient
    // - Check fine-grained permissions per resource
    // - See Contractor.GraphQL.Queries.ContractorGridQueries for pattern
});

// Add middleware
app.UseAuthentication();
app.UseAuthorization();
```

## Controller Pattern

**File**: `Servers/API/Controllers/ContractorsController.cs`

```csharp
[ApiController]
[Route("contractors")]
[Authorize(Policy = "ReadContractors")]  // ENG-24310: Policy-based auth (like ENG-23861)
public class ContractorsController : ControllerBase
{
    [HttpGet("{contractor_id}")]
    public async Task<IActionResult> GetContractor(
        [FromServices] Contractors.GetContractor handler,
        Guid contractor_id)
    {
        // Policy enforced at controller level
        // JWT must have claim: "permissions" = "read:Contractors"

        var result = await handler.ExecuteAsync(contractor_id);
        return result == null ? NotFound() : Ok(result);
    }
}
```

## How It Works

### Current Implementation (Policy-Based)

1. **Client sends JWT** with Auth0 permissions:
   ```
   Authorization: Bearer <jwt-token>

   JWT payload:
   {
     "permissions": ["read:Contractors", "write:Contractors"],
     "client_id": "abc123..."
   }
   ```

2. **ASP.NET Core validates JWT** and extracts claims

3. **Authorization middleware checks policy**:
   - `[Authorize(Policy = "ReadContractors")]`
   - Requires claim: `"permissions"` contains `"read:Contractors"`
   - If missing: Returns 403 Forbidden

4. **Handler executes** if authorized

### Future Implementation (OpenFGA ReBAC)

Will replace policy-based auth with fine-grained permissions:

```csharp
public class GetContractor
{
    private readonly IPartyContext _partyContext;
    private readonly IFgaAuthzService _fga;  // FGA client

    public async Task<ContractorOutDto?> ExecuteAsync(Guid contractorId, Guid currentUserId)
    {
        // Fine-grained authorization check
        var actorId = ActorId.User(currentUserId);
        var allowed = await _fga.CanViewContractorAsync(actorId, new ContractorId(contractorId));

        if (!allowed)
            throw new ForbiddenException("Not authorized to view this contractor");

        // Query party schema...
    }
}
```

## Related Files

- **FgaClient**: `Shared/FgaClient` - Client library for FGA Gateway
- **FGA Docs**: `docs/Shared/FgaClient/openfga-authorization-model.md`
- **ENG-23861**: Contractor Grid - Reference implementation
- **Authorization Model**: `Authz/openfga-model.fga`

## Migration Path

### Phase 1: Policy-Based Auth (Current - ENG-24310)
- ✅ Uses `[Authorize(Policy = "...")]` attributes
- ✅ Checks JWT claims from Auth0
- ✅ Coarse-grained: "Can this user access any contractors?"
- ⚠️ No per-resource authorization yet

### Phase 2: OpenFGA Integration (Future - ENG-XXXXX)
- Add FgaClient dependency to API server
- Inject `IFgaAuthzService` into handlers
- Check fine-grained permissions: `CanViewContractorAsync(userId, contractorId)`
- Supports: "Can this specific user access this specific contractor?"

## Testing Authorization

### With Policy-Based Auth (Current)

**Test without JWT**:
```bash
curl -X GET "https://api-dev.oforce.com/contractors/8890386a-c471-4359-4437-08dcc8ffcfff"

# Expected: 401 Unauthorized
```

**Test with valid JWT**:
```bash
curl -X GET "https://api-dev.oforce.com/contractors/8890386a-c471-4359-4437-08dcc8ffcfff" \
  -H "Authorization: Bearer $JWT_WITH_READ_CONTRACTORS"

# Expected: 200 OK (if contractor exists)
```

**Test with invalid JWT** (missing permission):
```bash
curl -X GET "https://api-dev.oforce.com/contractors/8890386a-c471-4359-4437-08dcc8ffcfff" \
  -H "Authorization: Bearer $JWT_WITHOUT_READ_CONTRACTORS"

# Expected: 403 Forbidden
```

### Integration Tests

Integration tests bypass authorization by default (uses `WebApplicationFactory` without auth middleware).

To test with auth:
```csharp
_factory = factory.WithWebHostBuilder(builder =>
{
    builder.ConfigureServices(services =>
    {
        // Mock IHttpContextAccessor with test JWT claims
        var claims = new List<Claim>
        {
            new Claim("permissions", "read:Contractors")
        };
        // Configure test authentication...
    });
});
```

## Comparison with Legacy

### Legacy (api.contractors UAT)

```csharp
[Authorize(Policy = Security.Constants.PolicyApiAccess)]
public class ContractorsController : Controller
{
    [HttpGet]
    [AllowAnonymous]
    public async Task<IActionResult> Get(AttributeResponse attributeResponse, ...)
    {
        // Custom authorization via RequireSettlementClientId()
        return await RequireSettlementClientId(icmClientId, attributeResponse, async stmClientId =>
        {
            // Query contractors filtered by client access
        });
    }
}
```

**Problems**:
- `RequireSettlementClientId()` is complex custom logic
- Mixes authorization with business logic
- Hard to test
- No fine-grained permissions

### OMS (Current - ENG-24310)

```csharp
[Authorize(Policy = "ReadContractors")]
public class ContractorsController : ControllerBase
{
    [HttpGet("{contractor_id}")]
    public async Task<IActionResult> GetContractor(
        [FromServices] Contractors.GetContractor handler, ...)
    {
        // Authorization enforced by middleware
        var result = await handler.ExecuteAsync(contractor_id);
        return result == null ? NotFound() : Ok(result);
    }
}
```

**Benefits**:
- Standard ASP.NET Core authorization
- Separation of concerns (auth vs business logic)
- Easy to test
- Clear upgrade path to OpenFGA

## Key Insights

1. **Follow ENG-23861 pattern** - Use policy-based auth until OpenFGA is ready
2. **JWT claims drive authorization** - Auth0 manages permissions
3. **Controller-level enforcement** - `[Authorize]` attribute on controller
4. **Handler stays pure** - No auth logic in business code
5. **OpenFGA is the future** - Fine-grained per-resource permissions coming

## Next Steps

1. ✅ **ENG-24310**: Policy-based auth implemented
2. **ENG-XXXXX** (Future): OpenFGA ReBAC integration
   - Add `FgaClient` to API server dependencies
   - Define contractor authorization rules in `openfga-model.fga`
   - Implement `CanViewContractorAsync()` checks in handlers
   - Replace policy-based auth with FGA calls
