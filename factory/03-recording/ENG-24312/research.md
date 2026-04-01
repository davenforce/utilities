# Research: GET /contractors/{contractor_id}/clients

## Endpoint

- **Method**: GET
- **Path**: `/contractors/{contractor_id}/clients`
- **Description**: Returns list of clients the contractor is associated with
- **Volume**: 621K requests/month (Zayzoon: 17.1% of their traffic)

## Legacy Code References

### Controller
**File**: `api.contractors/src/Api.Contractors/ContractorsController.cs` (Lines 367-394)

```csharp
[HttpGet("{contractor_id}/clients")]
[ProducesResponseType(typeof(List<ContractorClientDto>), 200)]
public async Task<IActionResult> GetClientsByContractorId(Guid contractor_id)
{
    var allowedClients = new[] { /* 12 specific Cognito client IDs */ };
    if (allowedClients.Contains(_oAuthClientId))
        return Ok(await _contractorsService.GetClientsByContractorId(contractor_id));
    return Unauthorized();
}
```

**Authorization**: OAuth client_id whitelist (12 Cognito clients including Zayzoon). No per-resource authz — just client_id check.

### Service
**File**: `api.contractors/src/Api.Contractors/ContractorsService.cs` (Lines 428-456)

Two-step query:
1. `GetContractsByContractorId(contractorId)` → EF Core query on `tbl_ICS` JOIN `tbl_clients`
2. `GetIcmClientIds(stmClientIds)` → Raw SQL on ICM tables to get numeric client IDs

```csharp
public async Task<List<ContractorClientDto>> GetClientsByContractorId(Guid contractorId)
{
    var clients = await _contractorsRepo
        .GetContractsByContractorId(contractorId)
        .Select(x => new ContractorClientDto
        {
            ClientId = x.Client.Id,
            ClientName = x.Client.Name,
            ContractedOn = x.ContractedOn,
            ExpectedTerminationDate = x.ExpectedTerminationDate,
            OfId = x.OfId,
            PayrollFrequency = x.Client.Frequency,
            Status = (IcStatus)x.Status,
            TerminationDate = x.TerminationDate,
        })
        .ToListAsync();

    // Second query: get ICM client IDs
    var stmClientIds = clients.Select(x => x.ClientId);
    var clientIdMap = await _contractorsRepo.GetIcmClientIds(stmClientIds);
    foreach (var client in clients)
    {
        if (clientIdMap.TryGetValue(client.ClientId, out var icmClientId))
            client.IcmClientId = icmClientId;
    }
    return clients;
}
```

### Repository
**File**: `api.contractors/src/Api.Contractors/ContractorsRepository.cs`

**Query 1** (Lines 427-434): EF Core
```sql
SELECT * FROM tbl_ICS ic
INNER JOIN tbl_CLIENTS c ON ic.CLIENTID = c.Id
WHERE ic.contractor_guid = @contractorId
```

**Query 2** (Lines 265-297): Raw SQL on ICM database
```sql
SELECT DISTINCT icm_c.numericid
FROM ICM_IndependentContractors icm_ic
INNER JOIN ICM_ClientLocations icm_cl ON icm_ic.ClientLocationId = icm_cl.Id
INNER JOIN ICM_Clients icm_c ON icm_c.Id = icm_cl.ClientId
WHERE icm_ic.externalid IN (@stmClientIds)
```

## Data Flow

```
Request: GET /contractors/{contractor_guid}/clients
    │
    ├─ Settlement (bbd_staging):
    │   tbl_ICS (WHERE contractor_guid = @guid)
    │   JOIN tbl_clients (client name, frequency)
    │
    └─ ICM (icm_uat):
        ICM_IndependentContractors → ICM_ClientLocations → ICM_Clients
        (maps settlement client IDs → ICM numeric client IDs)
```

## Response DTO

**File**: `api.contractors/src/Api.Contractors/ContractorClientDto.cs`

| Field | Type | Source | OMS Equivalent |
|-------|------|--------|----------------|
| `of_id` | int | tbl_ICS.OfId (settlement IC ID) | xwalk_bridge (IC_ID) ✅ |
| `client_name` | string | tbl_clients.Name | party.legal_name (client) ✅ |
| `client_id` | int | tbl_clients.Id | party.external_id (client) ✅ |
| `icm_client_id` | int | ICM_Clients.numericid | **NOT IN OMS** ⚠️ |
| `payroll_frequency` | enum (string) | tbl_clients.Frequency | **NOT IN OMS** ⚠️ |
| `status` | enum (string) | tbl_ICS.Status (1=Active, 2=Inactive) | party_relationship.relationship_details.ic_status ✅ |
| `termination_date` | datetime? | tbl_ICS.TerminationDate | party_relationship.end_date ✅ |
| `expected_termination_date` | datetime? | tbl_ICS.ExpectedTerminationDate | **NOT VERIFIED** ⚠️ |
| `contracted_on` | datetime? | tbl_ICS.ContractedOn | party_relationship.effective_date ✅ |

**Note**: Response is snake_case JSON (e.g. `of_id`, `client_name`). Status and PayrollFrequency serialized as strings via `[JsonConverter(typeof(StringEnumConverter))]`.

## Business Rules

1. **Authorization**: OAuth client_id whitelist — 12 specific Cognito client IDs allowed. No per-contractor auth.
2. **Multi-client**: A contractor can belong to multiple clients. Returns a list of all.
3. **No role filtering**: Service calls repo without `attributeResponse`, so admin path used (no client scoping).
4. **ICM enrichment**: After getting settlement data, enriches with ICM client numeric IDs.

## OMS Data Verification

### Available in OMS
- `party_relationship` (type `CONTRACTED_BY_CLIENT`): 15,627 records
  - `from_party_id` = contractor, `to_party_id` = client
  - `status`: "ACTIVE" / "INACTIVE"
  - `effective_date`: maps to ContractedOn
  - `end_date`: maps to TerminationDate
  - `relationship_details`: JSONB with `ic_status` (int), `contractor_type`, etc.
- `party` (ORGANIZATION): client name via `legal_name`, settlement ID via `external_id`
- `xwalk_bridge` (IC_ID): maps to OfId (14,974 records)
- `xwalk_bridge` (CONTRACTOR_GUID): GUID translation (14,974 records)

### NOT in OMS (requires Settlement/ICM fallback)
- **PayrollFrequency**: `tbl_clients.Frequency` — not migrated to OMS
- **IcmClientId**: `ICM_Clients.numericid` — requires ICM database query
- **ExpectedTerminationDate**: Not found in party_relationship; may be in relationship_details or not migrated

## Feasibility Assessment

| Criterion | Status | Notes |
|-----------|--------|-------|
| Core data in OMS | ✅ | party_relationship has contractor-client links |
| GUID mapping | ✅ | xwalk_bridge CONTRACTOR_GUID (14,974 records) |
| Client identity | ✅ | party table has client name + external_id |
| PayrollFrequency | ⚠️ | Not in OMS — needs Settlement fallback |
| IcmClientId | ⚠️ | Not in OMS — needs ICM fallback |
| ExpectedTerminationDate | ⚠️ | Unverified — may need Settlement |
| No PII blockers | ✅ | No PII in this endpoint's response |
| Authorization | ✅ | Policy-based auth (ReadContractors) |

**Verdict: FEASIBLE** — Core relationship data is in OMS. Two fields require Settlement/ICM fallback (PayrollFrequency, IcmClientId), following the same pattern as deposit-options.

## Migration Strategy

1. **GUID Translation**: Accept OLD UAT GUID → xwalk_bridge → NEW OMS party_id
2. **Primary data from OMS**: party_relationship (CONTRACTED_BY_CLIENT) + party (client)
3. **OfId from xwalk_bridge**: IC_ID type maps to legacy OfId
4. **Settlement fallback**: Query tbl_clients.Frequency for PayrollFrequency
5. **ICM fallback**: Query ICM tables for IcmClientId (same raw SQL pattern as legacy)
6. **Status mapping**: Map OMS "ACTIVE"/"INACTIVE" string to IcStatus enum, or use relationship_details.ic_status int
7. **Response format**: snake_case JSON, enum values as strings
