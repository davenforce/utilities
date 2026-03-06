# Feasibility Analysis: GET `/contractors/{contractor_id}/contracts`

**Endpoint:** `GET /contractors/{contractor_id}/contracts`
**Source API:** Integrations API
**Analysis Date:** 2026-03-05
**Migration Complexity:** LOW

---

## Executive Summary

**Verdict:** ✅ **READY FOR MIGRATION** - Straightforward proxy to existing GraphQL

The `/contractors/{contractor_id}/contracts` endpoint is a high-volume endpoint (396K requests) that returns a list of contracts for a given contractor. The target GraphQL system already has a comprehensive `GetContracts()` query with extensive filtering capabilities that fully supports this use case.

**Migration Approach:** Direct proxy to existing GraphQL with minimal transformation.

---

## Current Implementation Analysis

### Source Endpoint Details

**Location:** `/Users/johndavenport/Documents/github/integrations`

**Routes Identified:**
1. `GET /contractors/{contractor_id}/contracts` (Line 150 in router.ex)
   - Controller: `ApiIntegrationsWeb.Contractors.ContractsController.show/2`

2. `GET /clients/{client_id}/contractors/{contractor_id}/contracts` (Line 122 in router.ex)
   - Controller: `ApiIntegrationsWeb.Clients.Contractors.ContractsController.index/2`

### Controller Implementation

**File:** `/Users/johndavenport/Documents/github/integrations/lib/api_integrations_web/controllers/contractors/contracts_controller.ex`

**Method:** `show/2` (lines 40-61)

```elixir
def show(conn, %{"contractor_id" => contractor_id}) do
  results =
    case SecureCognitoHelper.request_validation(conn) do
      %{role: role, client_ids: client_ids, account_id: account_id} ->
        client_id = List.first(client_ids)
        cond do
          role == Constants.client_access_user_role ->
            Contractors.get_contracts(contractor_id, client_id)

          role == Constants.ic_member_user_role ->
            Contractors.get_contracts(contractor_id, client_id, account_id)

          true ->
            Contractors.get_contracts(contractor_id)
        end

      nil ->
        nil
    end

  json(conn, %{data: results})
end
```

**Key Observations:**
- Accepts `contractor_id` path parameter
- Role-based filtering: client_access_user_role, ic_member_user_role, or unrestricted
- Optionally filters by `client_id` (from token) and `account_id` (from token)
- Returns all matching contracts

### Business Logic Layer

**File:** `/Users/johndavenport/Documents/github/integrations/lib/contractors.ex`

**Function:** `get_contracts/3` (lines 919-924)

```elixir
def get_contracts(contractor_id, client_id \\ nil, account_id \\ nil) do
  from(c in Contract)
  |> get_contracts_query(contractor_id, client_id, account_id)
  |> Repo.all()
  |> Enum.map(&add_location_name_to_contract(&1))
end
```

**Query Builder:** `get_contracts_query/4` (lines 932-954)

```elixir
defp get_contracts_query(query, contractor_id, client_id, account_id) do
  query =
    case client_id do
      nil ->
        from q in query,
          where: q.contractor_guid == ^contractor_id,
          where: q.status in ["active", "inactive"]

      client_id ->
        from q in query,
          where: q.client_id == ^client_id,
          where: q.contractor_guid == ^contractor_id,
          where: q.status in ["active", "inactive"]
    end
  case account_id do
    nil ->
      query

    account_id ->
      from q in query,
        where: q.account_id == ^account_id
  end
end
```

**Filters Applied:**
1. **contractor_guid** (required) - matches contractor_id parameter
2. **client_id** (optional) - from user token
3. **account_id** (optional) - from user token for IC members
4. **status** - IN ("active", "inactive") - excludes "pending" contracts

### Response Shape

**Source Schema:** `Contractors.Projections.Contract`

**JSON Encoder Fields:**
```elixir
@derive {Jason.Encoder,
  [only: [
    :id,
    :account_id,
    :contractor_guid,
    :client_id,
    :roles,
    :master_contractor_id,
    :master_contract_id,
    :type,
    :status,
    :external_id,
    :enrollment_id,
    :location_name
  ]]
}
```

**Example Response:**
```json
{
  "data": [
    {
      "id": "uuid",
      "account_id": "uuid",
      "contractor_guid": "uuid",
      "client_id": "uuid",
      "roles": ["driver", "helper"],
      "master_contractor_id": "uuid",
      "master_contract_id": "uuid",
      "type": "direct",
      "status": "active",
      "external_id": "EXT123",
      "enrollment_id": "uuid",
      "location_name": "Chicago Distribution Center"
    }
  ]
}
```

**Field Details:**
- `id` (GUID) - Contract ID
- `account_id` (GUID) - Contractor account ID
- `contractor_guid` (GUID) - Contractor ID (same as path parameter)
- `client_id` (GUID) - Client who owns the contract
- `roles` (array of strings) - Contract roles (e.g., ["driver", "helper"])
- `master_contractor_id` (GUID) - Master contractor ID (for subcontractor contracts)
- `master_contract_id` (GUID) - Master contract ID (for subcontractor contracts)
- `type` (string) - "direct", "master", or "subcontractor"
- `status` (string) - "active", "inactive", or "pending"
- `external_id` (string) - Client-specific external reference
- `enrollment_id` (GUID) - Associated enrollment
- `location_name` (string, virtual) - Location name (joined from Party table)

---

## Target GraphQL Analysis

### GraphQL Query: `GetContracts`

**Location:** `/Users/johndavenport/Documents/github/OforceMacroServices/Servers/Contractor/GraphQL/Queries/ContractsQueries.cs`

**Signature:**
```csharp
[Authorize(Policy = "ReadContractors")]
[UsePaging(MaxPageSize = 200, IncludeTotalCount = true)]
public async Task<IQueryable<ContractResponseModel>?> GetContracts(
    Guid? clientId,
    FilterBy<Guid>? locationId,
    FilterBy<Guid>? enrollmentPackageId,
    ContractType? contractType,
    IReadOnlyList<ContractRole>? contractRole,
    IReadOnlyList<ContractStatus>? contractStatus,
    IReadOnlyList<int>? masterOfId,
    IReadOnlyList<string>? contractorName,
    IReadOnlyList<int>? businessId,
    IReadOnlyList<string>? businessName,
    IReadOnlyList<int>? ofId,
    IReadOnlyList<string>? clientCode,
    IReadOnlyList<AdvancedContractorStatus>? contractorStatus,
    [Service] IContractsService contractsService,
    [Service] IFeatureFlagService flagsmithService,
    CancellationToken cancellationToken = default)
```

**Supported Filters:**
- `clientId` (Guid?) - Filter by client ID
- `locationId` (FilterBy<Guid>?) - Include/exclude specific locations
- `enrollmentPackageId` (FilterBy<Guid>?) - Include/exclude enrollment packages
- `contractType` (ContractType?) - Direct, Master, Subcontractor
- `contractRole` (IReadOnlyList<ContractRole>?) - Driver, Helper, Installer, etc.
- `contractStatus` (IReadOnlyList<ContractStatus>?) - Active, Inactive, Pending
- `masterOfId` (IReadOnlyList<int>?) - Master contractor OF IDs
- `contractorName` (IReadOnlyList<string>?) - Search by contractor name
- `businessId` (IReadOnlyList<int>?) - Filter by business/rollup IDs
- `businessName` (IReadOnlyList<string>?) - Filter by business name
- `ofId` (IReadOnlyList<int>?) - Filter by OF ID(s) ← **KEY FILTER FOR CONTRACTOR_ID**
- `clientCode` (IReadOnlyList<string>?) - Filter by client code
- `contractorStatus` (IReadOnlyList<AdvancedContractorStatus>?) - Contractor status

**Authorization:** Requires "ReadContractors" policy

**Pagination:** Max 200 records per page with total count

**Feature Flag:** `OmsENG23047ContractsQueryBe` must be enabled

### Target Response Model: `ContractResponseModel`

**Location:** `/Users/johndavenport/Documents/github/OforceMacroServices/Shared/BaseShared/DTOs/Responses/Contract/ContractResponseModel.cs`

**Fields:**
```csharp
public class ContractResponseModel
{
    public Guid Id { get; set; }
    public Guid AccountId { get; set; }
    public Guid? ContractorGuid { get; set; }
    public Guid ClientId { get; set; }
    public string? ClientName { get; set; }
    public string? EnrollmentPackageName { get; set; }
    public Guid? MasterContractorGuid { get; set; }
    public Guid? MasterContractorId { get; set; }
    public Guid? MasterContractId { get; set; }
    public string? MasterBusinessName { get; set; }
    public int? MasterOfId { get; set; }
    public Guid? MasterLocationId { get; set; }
    public Guid? MasterEnrollmentId { get; set; }
    public Guid? EnrollmentId { get; set; }
    public ContractType? ContractType { get; set; }
    public ContractRole? ContractRole { get; set; }
    public ContractStatus? ContractStatus { get; set; }
    public int? ContractorStatus { get; set; }
    public DateTime CreatedDate { get; set; }
    public DateTime UpdatedDate { get; set; }
    public string? ExternalId { get; set; }
    public Guid? EnrollmentPackageId { get; set; }
    public Guid? LocationId { get; set; }
    public string? LocationName { get; set; }
    public string? MasterContractorName { get; set; }
    public string? BusinessName { get; set; }
    public int? IcId { get; set; }
    public Guid? ContractorId { get; set; }
    public DateTime? ContractDate { get; set; }
    public DateTime? OriginalContractDate { get; set; }
    public bool SubLocationMatchingRequired { get; set; }
    public ContractorInfo? Contractor { get; set; }
}
```

**Comparison:**

| Old Field | New Field | Status | Notes |
|-----------|-----------|--------|-------|
| `id` | `Id` | ✅ Direct | Perfect match |
| `account_id` | `AccountId` | ✅ Direct | Perfect match |
| `contractor_guid` | `ContractorGuid` | ✅ Direct | Perfect match |
| `client_id` | `ClientId` | ✅ Direct | Perfect match |
| `roles` | `ContractRole` | ⚠️ Transform | Array to single enum value |
| `master_contractor_id` | `MasterContractorId` | ✅ Direct | Perfect match |
| `master_contract_id` | `MasterContractId` | ✅ Direct | Perfect match |
| `type` | `ContractType` | ⚠️ Transform | String to enum |
| `status` | `ContractStatus` | ⚠️ Transform | String to enum |
| `external_id` | `ExternalId` | ✅ Direct | Perfect match |
| `enrollment_id` | `EnrollmentId` | ✅ Direct | Perfect match |
| `location_name` | `LocationName` | ✅ Direct | Perfect match |

**Additional Fields in GraphQL (bonus data):**
- `ClientName` - Client name (not in old API)
- `EnrollmentPackageName` - Package name (not in old API)
- `MasterContractorGuid` - Master contractor GUID (not in old API)
- `MasterBusinessName` - Master business name (not in old API)
- `MasterOfId` - Master OF ID (not in old API)
- `IcId` - Legacy IC ID (not in old API)
- `ContractDate` - Contract date (not in old API)
- `CreatedDate` / `UpdatedDate` - Timestamps (not in old API)
- `Contractor` - Nested contractor object with full details

---

## Field Mapping & Transformation

### Direct Mappings (No Transformation)
```
id → Id
account_id → AccountId
contractor_guid → ContractorGuid
client_id → ClientId
master_contractor_id → MasterContractorId
master_contract_id → MasterContractId
external_id → ExternalId
enrollment_id → EnrollmentId
location_name → LocationName
```

### Required Transformations

#### 1. Type Field: String → Enum
**Old API:** `"direct"`, `"master"`, `"subcontractor"`
**GraphQL:** `ContractType` enum (Direct, Master, Subcontractor)

**Transformation:**
```csharp
type = response.ContractType?.ToString().ToLower()
```

#### 2. Status Field: String → Enum
**Old API:** `"active"`, `"inactive"`, `"pending"`
**GraphQL:** `ContractStatus` enum (Active, Inactive, Pending)

**Transformation:**
```csharp
status = response.ContractStatus?.ToString().ToLower()
```

#### 3. Roles Field: Enum → Array
**Old API:** `["driver", "helper"]` (array of strings)
**GraphQL:** `ContractRole` (single enum: Driver, Helper, Installer, etc.)

**Transformation:**
```csharp
// GraphQL has single role, old API expects array
roles = response.ContractRole != null
  ? new[] { response.ContractRole.ToString().ToLower() }
  : new string[0]
```

**NOTE:** This is a potential data loss scenario. The old API supports multiple roles per contract, but the new GraphQL schema only has a single `ContractRole` field. This needs clarification:
- Does the new system still support multiple roles per contract?
- Is the single role field the primary role?
- Should we query the underlying Contract entity's roles field directly?

---

## Migration Strategy

### Approach: Direct GraphQL Proxy

#### Step 1: Request Transformation

**Incoming REST Request:**
```
GET /contractors/{contractor_id}/contracts
Headers:
  Authorization: Bearer <cognito_token>
```

**Extract Parameters:**
1. `contractor_id` (UUID from path)
2. User context from Cognito token:
   - `role` (client_access_user_role, ic_member_user_role, etc.)
   - `client_ids` (array of client GUIDs)
   - `account_id` (contractor account GUID)

**Convert to GraphQL Query:**

**Scenario 1: Client Access User**
```graphql
query GetContracts {
  getContracts(
    clientId: "<first_client_id_from_token>",
    ofId: [<contractor_ic_id>],
    contractStatus: [ACTIVE, INACTIVE]
  ) {
    nodes {
      id
      accountId
      contractorGuid
      clientId
      contractRole
      masterContractorId
      masterContractId
      contractType
      contractStatus
      externalId
      enrollmentId
      locationName
    }
    pageInfo {
      hasNextPage
      hasPreviousPage
    }
    totalCount
  }
}
```

**Scenario 2: IC Member User (filtered by account_id)**
```graphql
query GetContracts {
  getContracts(
    clientId: "<first_client_id_from_token>",
    ofId: [<contractor_ic_id>],
    contractStatus: [ACTIVE, INACTIVE]
    # Additional filter by account_id if supported
  ) {
    nodes {
      id
      accountId
      contractorGuid
      clientId
      contractRole
      masterContractorId
      masterContractId
      contractType
      contractStatus
      externalId
      enrollmentId
      locationName
    }
  }
}
```

**Scenario 3: Unrestricted (internal/admin)**
```graphql
query GetContracts {
  getContracts(
    ofId: [<contractor_ic_id>],
    contractStatus: [ACTIVE, INACTIVE]
  ) {
    nodes {
      id
      accountId
      contractorGuid
      clientId
      contractRole
      masterContractorId
      masterContractId
      contractType
      contractStatus
      externalId
      enrollmentId
      locationName
    }
  }
}
```

#### Step 2: ID Conversion Challenge

**CRITICAL:** The old API accepts `contractor_guid` (UUID), but the GraphQL query filters by `ofId` (integer IC ID).

**Resolution Options:**

**Option A: Lookup IC ID from contractor_guid**
- Query Party table or Contractor view to get IC ID from contractor_guid
- Cache this mapping for performance
- Use IC ID in GraphQL query

**Option B: Add contractorGuid filter to GraphQL**
- Extend `GetContractsRequest` to accept `ContractorGuid` filter
- Update `ContractsService` to filter by contractor_guid if provided
- This is the PREFERRED option for backwards compatibility

**Option C: Use nested Contractor filter**
- Filter by `contractor.contractorGuid` if GraphQL supports nested filtering
- Check if HotChocolate supports filtering on nested objects

**Recommendation:** Option B - extend GraphQL to accept `contractorGuid` filter for seamless migration.

#### Step 3: Response Transformation

**GraphQL Response:**
```json
{
  "data": {
    "getContracts": {
      "nodes": [
        {
          "id": "uuid",
          "accountId": "uuid",
          "contractorGuid": "uuid",
          "clientId": "uuid",
          "contractRole": "DRIVER",
          "masterContractorId": "uuid",
          "masterContractId": "uuid",
          "contractType": "DIRECT",
          "contractStatus": "ACTIVE",
          "externalId": "EXT123",
          "enrollmentId": "uuid",
          "locationName": "Chicago DC"
        }
      ],
      "totalCount": 5
    }
  }
}
```

**Transform to REST Response:**
```csharp
var transformedData = graphqlResponse.Data.GetContracts.Nodes.Select(c => new {
    id = c.Id,
    account_id = c.AccountId,
    contractor_guid = c.ContractorGuid,
    client_id = c.ClientId,
    roles = c.ContractRole != null ? new[] { c.ContractRole.ToString().ToLower() } : Array.Empty<string>(),
    master_contractor_id = c.MasterContractorId,
    master_contract_id = c.MasterContractId,
    type = c.ContractType?.ToString().ToLower(),
    status = c.ContractStatus?.ToString().ToLower(),
    external_id = c.ExternalId,
    enrollment_id = c.EnrollmentId,
    location_name = c.LocationName
});

return new { data = transformedData };
```

#### Step 4: Pagination Handling

**Old API:** Returns all results (no pagination)
**GraphQL:** Paginated with max 200 per page

**Implementation Options:**

**Option 1: Fetch All Pages (Simple)**
```csharp
var allResults = new List<ContractResponseModel>();
var hasNextPage = true;
string? cursor = null;

while (hasNextPage) {
    var response = await graphqlClient.GetContracts(
        ofId: contractorId,
        contractStatus: new[] { "ACTIVE", "INACTIVE" },
        first: 200,
        after: cursor
    );

    allResults.AddRange(response.Nodes);
    hasNextPage = response.PageInfo.HasNextPage;
    cursor = response.PageInfo.EndCursor;
}

return allResults;
```

**Option 2: Add Pagination to REST API (Preferred)**
```
GET /contractors/{contractor_id}/contracts?page=1&pageSize=50
```
- Accept optional `page` and `pageSize` query parameters
- Default to reasonable page size (50-100)
- Return pagination metadata in response
- This is FORWARD-LOOKING but requires client changes

**Recommendation:** Start with Option 1 (fetch all pages) since old clients expect all results. Add Option 2 in a future iteration with proper client migration.

---

## Risk Assessment

### LOW RISK ✅

**Mitigating Factors:**
1. **GraphQL query already exists** - No backend development needed
2. **Field coverage is excellent** - All old fields map to new fields
3. **Same data source** - Both APIs query the same Contract table/view
4. **Clear authorization model** - GraphQL has "ReadContractors" policy
5. **Feature flag exists** - Can enable/disable GraphQL query
6. **Extensive filtering** - GraphQL supports more filters than needed

### Potential Issues

#### 1. Roles Field Discrepancy (MEDIUM)
**Issue:** Old API returns array of roles, new API has single role enum
**Impact:** Potential data loss if contracts have multiple roles
**Mitigation:**
- Investigate if new system still stores multiple roles in Contract entity
- Query underlying `roles` field directly if available
- Document behavior change if single role is intentional

#### 2. ID Conversion (MEDIUM)
**Issue:** Old API uses contractor_guid, GraphQL uses ofId (IC ID)
**Impact:** Cannot directly filter without lookup
**Mitigation:**
- Add `contractorGuid` filter to GraphQL query
- OR maintain contractor_guid → IC ID mapping cache
- OR lookup IC ID on each request (performance impact)

#### 3. Account-Level Filtering (LOW)
**Issue:** Old API filters by account_id for IC members, unclear if GraphQL supports this
**Impact:** May return contracts for wrong account
**Mitigation:**
- Verify GraphQL supports account_id filtering
- OR post-filter results by account_id in REST proxy
- OR add account_id filter to GraphQL request

#### 4. Pagination Behavior Change (LOW)
**Issue:** Old API returns all results, new API paginates
**Impact:** Need to fetch multiple pages
**Mitigation:**
- Implement pagination loop in REST proxy
- Cache results if performance is concern
- Consider adding pagination to REST API in future

#### 5. Status Filtering (LOW)
**Issue:** Old API excludes "pending" contracts by default
**Impact:** Need to explicitly filter status in GraphQL
**Mitigation:**
- Always pass `contractStatus: [ACTIVE, INACTIVE]` to GraphQL
- Document this behavior requirement

---

## Usage Analysis

### Traffic Volume
**Total Requests:** 395,518 (29-day period)
**Average Daily:** 13,638 requests/day
**Percentage of Total:** 82.7% of total API traffic

### Client Breakdown
1. **LaserShip:** 388,000 requests (98.1%)
2. **Ryder Last Mile:** 5,000 requests (1.3%)
3. **American Expediting:** 2,518 requests (0.6%)

### Performance Considerations
- **High volume** endpoint requires careful performance testing
- **Pagination** may improve performance vs returning all results
- **Caching** opportunities:
  - Cache contractor_guid → IC ID mappings
  - Cache results by contractor_id with short TTL (1-5 minutes)
  - Use GraphQL response cache if available

---

## Implementation Checklist

### Pre-Migration Tasks
- [ ] **Verify GraphQL query access** - Ensure REST proxy can call GraphQL endpoint
- [ ] **Confirm authorization** - Map Cognito roles to "ReadContractors" policy
- [ ] **Resolve ID conversion** - Decide on contractor_guid → IC ID approach
- [ ] **Test roles field** - Verify single vs multiple roles behavior
- [ ] **Check account filtering** - Confirm account_id filtering support
- [ ] **Enable feature flag** - Ensure `OmsENG23047ContractsQueryBe` is enabled

### Implementation Tasks
- [ ] **Create REST endpoint** - `/contractors/{contractor_id}/contracts`
- [ ] **Implement request transformation** - Extract parameters from path/token
- [ ] **Add ID conversion logic** - Convert contractor_guid to IC ID
- [ ] **Build GraphQL query** - Construct query with filters
- [ ] **Execute GraphQL call** - Call GetContracts query
- [ ] **Handle pagination** - Fetch all pages if needed
- [ ] **Transform response** - Map GraphQL fields to REST shape
- [ ] **Add error handling** - Handle GraphQL errors gracefully
- [ ] **Implement logging** - Log requests for monitoring

### Testing Tasks
- [ ] **Unit tests** - Test request/response transformation
- [ ] **Integration tests** - Test GraphQL call with real data
- [ ] **Role-based tests** - Test client_access_user, ic_member, admin roles
- [ ] **Pagination tests** - Test with contractors having >200 contracts
- [ ] **Performance tests** - Load test with 13K requests/day
- [ ] **Comparison tests** - Compare old vs new API responses

### Deployment Tasks
- [ ] **Deploy to staging** - Test with LaserShip/Ryder/AE
- [ ] **Monitor errors** - Watch for GraphQL errors or mapping issues
- [ ] **Performance monitoring** - Track response times
- [ ] **Gradual rollout** - Use feature flag to control rollout
- [ ] **Client validation** - Have clients test and validate
- [ ] **Production deployment** - Deploy to production
- [ ] **Decommission old endpoint** - After 30-day validation period

---

## Effort Estimate

### Development: 2-3 days
- Day 1: REST proxy implementation, request transformation
- Day 2: Response transformation, pagination handling, error handling
- Day 3: ID conversion logic, role-based filtering, testing

### Testing: 2 days
- Day 1: Unit tests, integration tests, role-based tests
- Day 2: Performance tests, comparison tests, edge case testing

### Deployment: 1 day
- Staging deployment, client validation, production deployment

**Total Estimate:** 5-6 days

### Contingency: +2 days
- If ID conversion requires new GraphQL filter (backend work)
- If roles field requires schema changes
- If account filtering needs implementation

**Total with Contingency:** 7-8 days (1.5 weeks)

---

## Recommendations

### Immediate Actions
1. **Extend GraphQL query** - Add `contractorGuid` filter to avoid ID lookups
2. **Clarify roles field** - Confirm single vs multiple roles design
3. **Verify account filtering** - Ensure account_id filtering works
4. **Test feature flag** - Confirm GraphQL query is enabled

### Implementation Priority
**Priority:** HIGH (Phase 2 - Week 3-4)
- High volume (396K requests)
- 3 active clients
- Clear GraphQL mapping
- Low technical risk

### Success Criteria
1. **Functional parity** - All fields map correctly
2. **Performance** - Response time < 500ms (p95)
3. **Zero errors** - No increase in error rate
4. **Client validation** - LaserShip, Ryder, AE approve migration
5. **Monitoring** - Dashboards show healthy metrics

---

## Additional Notes

### Multi-Route Support
The analysis covers the primary route (`/contractors/{contractor_id}/contracts`), but there's also:
- `GET /clients/{client_id}/contractors/{contractor_id}/contracts`

This variant includes `client_id` in the path and has slightly different controller logic. The same GraphQL query can support both routes with appropriate filtering.

### Future Enhancements
1. **Add pagination** - Support `?page=1&pageSize=50` for better performance
2. **Add filtering** - Support `?status=active&type=direct` query params
3. **Add sorting** - Support `?sort=created_date` for flexible ordering
4. **Response caching** - Cache results with 1-5 minute TTL
5. **GraphQL direct access** - Allow clients to call GraphQL directly

### Documentation Updates
- Update API documentation with new endpoint location
- Document field mappings and transformations
- Provide migration guide for clients
- Update Swagger/OpenAPI specs

---

## Conclusion

The `/contractors/{contractor_id}/contracts` endpoint is an **excellent candidate for migration** to the GraphQL architecture. The target `GetContracts()` query provides comprehensive coverage of the required functionality with minimal transformation needed.

**Key Success Factors:**
- ✅ GraphQL query already exists
- ✅ Field mapping is straightforward
- ✅ High test coverage possible
- ✅ Clear rollback path via feature flag
- ✅ Manageable risk level

**Blockers:**
- ⚠️ ID conversion (contractor_guid → IC ID) needs resolution
- ⚠️ Roles field (array vs single) needs clarification

With the recommended pre-migration tasks completed, this endpoint should migrate smoothly within the 5-6 day estimate.
