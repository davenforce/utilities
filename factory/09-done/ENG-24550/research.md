# Research: ENG-24550 — GET /contractors/{contractor_id}/deposit-options

**Status:** Complete — Ready to Advance
**Researcher:** Claude (automated)
**Date:** 2026-03-30
**Ticket:** ENG-24550
**Priority Rank:** 5 (Tier 1 Mission Critical — 39,113 req/month, 100% Client A)

---

## 1. Legacy Code References

### Controller
**File:** `api.contractors/src/Api.Contractors/ContractorsController.cs`
**Lines:** 328–360

```csharp
[AllowAnonymous]
[HttpGet("{contractor_id}/deposit-options")]
[ProducesResponseType(typeof(DepositOptionsDto), 200)]
[ProducesResponseType(typeof(void), 404)]
public Task<IActionResult> GetDepositOptionsByGuid(
    AttributeResponse attributeResponse,
    Guid contractor_id,
    [FromQuery] int? icmClientId = null)
{
    return RequireSettlementClientId(Optional(icmClientId), attributeResponse, async stmClientId =>
    {
        var contractorGuidEntity =
            await _contractorGuidsService.GetContractorGuidEntityByGuid(contractor_id);
        if (contractorGuidEntity == null) return NotFound();

        var icIds = await _contractorsService.GetIcIds(contractorGuidEntity, stmClientId);
        var results = await _contractorsService.GetDepositOptions(icIds);
        return Ok(results);
    });
}
```

Notable: The controller class carries `[Authorize(Policy = Security.Constants.PolicyApiAccess)]` at class level (line 28), but this specific endpoint overrides it with `[AllowAnonymous]`. Auth is **entirely delegated** to the `OAuthClientValidationAttribute` action filter and the `RequireSettlementClientId` helper.

### Service Layer
**File:** `api.contractors/src/Api.Contractors/ContractorsService.cs`
**Lines:** 464–468, 502–503

- `GetIcIds(ContractorGuidEntity, int stmClientId)` — encrypts `GovernmentId` via TripleDES-2K before passing to repository (line 466)
- `GetDepositOptions(List<int> icIds)` — thin pass-through to repository (line 502–503)

### Repository Layer
**File:** `api.contractors/src/Api.Contractors/ContractorsRepository.cs`
**Lines:** 238–249 (GetIcIds), 449–464 (GetDepositOptions)

`GetIcIds` with STM filtering:
```csharp
var query = from ic in _dbContext.IndependentContractors
            where ic.Client.CountryCode == contractorGuidEntity.CountryCode &&
                  ic.DateOfBirth == contractorGuidEntity.DateOfBirth &&
                  ic.LastName == contractorGuidEntity.LastName &&
                  ic.SocialSecurityNumber == contractorGuidEntity.GovernmentId &&
                  (stmClientId == Constants.FullAccessToStmClientsId || ic.StmClientId == stmClientId)
            select ic.Id;
```

`GetDepositOptions` — parallel stored procedure calls per IC ID:
```csharp
var tasks = icIds.Select(async icId =>
{
    using (var connection = new SqlConnection(_apiConnectionString))
    {
        return await connection.QueryFirstOrDefaultAsync<DepositOptionsDto>(
            "exec sp_ICM_GetContractorBankingInfoById @icId",
            new { icId }
        );
    }
});
var results = await Task.WhenAll(tasks);
return results.Where(x => x != null).ToList();
```

### ContractorGuidsService
**File:** `api.contractors/src/Api.Contractors/ContractorGuids/ContractorGuidsService.cs`
**Lines:** 44–54

`GetContractorGuidEntityByGuid` fetches from `contractor_guids` table and decrypts `GovernmentId` (TripleDES-2K) before returning.

---

## 2. Database Tables and Queries

### Primary Data Sources

| Database | Table / Object | Purpose |
|---|---|---|
| `contractors` DB | `contractor_guids` | Maps contractor GUID → demographics (encrypted SSN, DOB, last name, country code) |
| ICM DB (`tbl_ICS`) | `tbl_ICS` | Maps demographics back to integer IC IDs; holds `CLIENTID` (StmClientId) for multi-tenant filtering |
| ICM DB | `sp_ICM_GetContractorBankingInfoById` | Stored procedure: given an IC ID, returns full banking/payment data |

### Entity Model: `contractor_guids` table
**File:** `ContractorGuids/ContractorGuidEntity.cs`

| Column | Type | Notes |
|---|---|---|
| `id` | `Guid` | The contractor GUID (request path param) |
| `last_name` | `string` | Plaintext |
| `date_of_birth` | `DateTime?` | Plaintext |
| `government_id` | `string` | **TripleDES-2K encrypted SSN** |
| `country_code` | `string` | e.g., "US", "CA" |
| `created_on` | `DateTime` | — |
| `profile_photo_uri` | `string` | — |

### Entity Model: `tbl_ICS` table
**File:** `IcEntity.cs`

Key columns used in IC ID resolution:
- `Id` → integer IC ID (primary key)
- `CLIENTID` → `StmClientId` (multi-tenant client scope)
- `SSN` → encrypted SSN for demographic matching
- `DOB` → date of birth
- `LNAME` → last name
- `DDCountry` → country code (via `Client` navigation property)

### Stored Procedure: `sp_ICM_GetContractorBankingInfoById`
**Database:** ICM
**Input:** `@icId INT`
**Output:** All fields of `DepositOptionsDto` (see §5)
**Note:** Procedure definition could not be retrieved via MCP tools (connection hook error). Definition is assumed to be a single-row SELECT joining ICM banking tables on `IC_ID`. The output columns map 1:1 to `DepositOptionsDto` via Dapper `QueryFirstOrDefaultAsync`.

---

## 3. Complete Request / Data Flow

```
GET /contractors/{contractor_id}/deposit-options?icmClientId={optional}
         │
         ▼
[OAuthClientValidationAttribute] (async action filter)
  - Extract Bearer token → client_id claim
  - Lookup client in CognitoClientLookup table
  - If internal/vendor client → role = ADMINISTRATOR_USER_ROLE
  - If public client → call GraphQL API for viewer role + assigned clientIds
  - Populate AttributeResponse
         │
         ▼
[RequireSettlementClientId] helper (ContractorsController.cs:396–431)
  - Priority order for resolving STM client ID:
    1. isViewerData && role=CLIENTADMIN_USER_ROLE → GetSettlementClientIdByICMClientId(clientIds[0])
    2. icmClientId provided + API key → GetSettlementClientIdByApiKey(apiKey, icmClientId)
    3. API key only → GetSettlementClientIdByApiKey(apiKey)
    4. icmClientId only → GetSettlementClientId(icmClientId)
    5. Fallback → GetSettlementClientId(oAuthClientId)
  - If id == Constants.InvalidStmClientId → 403 Forbidden
         │
         ▼
ContractorGuidsService.GetContractorGuidEntityByGuid(contractor_id)
  → SELECT * FROM contractor_guids WHERE id = @contractor_id
  → Decrypt GovernmentId (TripleDES-2K with PiiKey)
  → Returns null → 404 Not Found
         │
         ▼
ContractorsService.GetIcIds(contractorGuidEntity, stmClientId)
  → Re-encrypt GovernmentId (TripleDES-2K)
  → SELECT ic.Id FROM tbl_ICS ic
    JOIN tbl_CLIENTS c ON ic.CLIENTID = c.Id
    WHERE c.CountryCode = @country
      AND ic.DOB = @dob
      AND ic.LNAME = @lastName
      AND ic.SSN = @encryptedSsn
      AND (stmClientId == FULL_ACCESS_ID OR ic.CLIENTID = stmClientId)
  → Returns List<int> icIds
         │
         ▼
ContractorsRepository.GetDepositOptions(icIds)
  → For each icId (parallel):
      exec sp_ICM_GetContractorBankingInfoById @icId
  → Filter nulls
  → Returns List<DepositOptionsDto>
         │
         ▼
200 OK  →  List<DepositOptionsDto>
```

---

## 4. Authorization Logic

### Authentication
- Carried by `[AllowAnonymous]` + `OAuthClientValidationAttribute` action filter
- Bearer JWT required; `client_id` claim extracted
- `X-API-KEY` header optionally provided (Guid)

### Authorization Decision
**File:** `Attribute/OAuthClientValidationAttribute.cs`

| Client Type | Auth Path |
|---|---|
| Internal / vendor client | Role set to `ADMINISTRATOR_USER_ROLE` in-process (no external call) |
| Public client | `GqlAuthorization` header required; GraphQL API called to fetch `viewer` role + assigned `clientIds` |

**STM Client Scoping** (`RequireSettlementClientId`):
- Resolves the numeric settlement client ID from OAuth client ID, API key, or ICM client ID
- All queries to `tbl_ICS` are filtered by this STM client ID (unless `Constants.FullAccessToStmClientsId`)
- Returns 403 if no valid STM client ID can be resolved

### External Auth Dependency
- **GraphQL API** — called for public clients to validate viewer role and assigned client IDs
- **CognitoClientLookup table** — consulted for every request to classify the calling client

---

## 5. Response DTO Structure

**File:** `api.contractors/src/Api.Contractors/DepositOptionsDto.cs` (lines 4–31)

```csharp
public class DepositOptionsDto
{
    // Client context
    public int    ClientId              { get; set; }
    public string ClientName            { get; set; }

    // Business entity
    public bool   HasBusiness           { get; set; }
    public int?   BusinessId            { get; set; }
    public string BusinessName          { get; set; }

    // Payment method summary
    public int    PaymentOption         { get; set; }
    public string PaymentOptionName     { get; set; }
    public bool   HasHeldFunds          { get; set; }

    // Direct deposit / ACH  ⚠️ PII
    public bool   HasDirectDeposit      { get; set; }
    public int    DirectDepositType     { get; set; }
    public string DirectDepositTypeName { get; set; }
    public string DirectDepositRouting  { get; set; }  // ⚠️ ABA routing number
    public string DirectDepositAccount  { get; set; }  // ⚠️ Bank account number
    public string DirectDepositCountry  { get; set; }

    // Payment card  ⚠️ PII
    public bool   HasPaymentCard        { get; set; }
    public int    PaymentCardOption     { get; set; }
    public string PaymentCardCustomerId { get; set; }  // ⚠️ Payment processor customer ID
    public string PaymentCardNumber     { get; set; }  // ⚠️ Full card number
    public string PaymentCardNumberMask { get; set; }  // Masked (e.g., ****1234)
    public string PaymentCardStatus     { get; set; }

    // Check
    public bool   HasCheck              { get; set; }
}
```

Response is `List<DepositOptionsDto>` — one entry per IC ID resolved from the GUID.

---

## 6. External Service Dependencies

| Service | Used By | Notes |
|---|---|---|
| **ICM SQL Server DB** | `sp_ICM_GetContractorBankingInfoById` | Primary data source for banking info |
| **Contractors SQL Server DB** | `contractor_guids` table lookup | GUID→demographics resolution |
| **GraphQL API** | `OAuthClientValidationAttribute` | Public-client auth only — needed to resolve viewer role/clientIds |
| **OpenForce API** | Other endpoints in same controller | **NOT called** by deposit-options |
| **CognitoClientLookup table** | `OAuthClientValidationAttribute` | In-DB client classification (no external HTTP) |

---

## 7. Business Rules

1. **One GUID → many IC IDs**: A contractor GUID may map to multiple IC records (one per client). The endpoint returns a list.
2. **STM client scoping**: Results are filtered to a single settlement client's data unless the caller has `FullAccessToStmClientsId` privileges.
3. **CLIENTADMIN override**: If the GraphQL viewer has role `CLIENTADMIN_USER_ROLE`, its assigned `clientIds[0]` is used to determine the settlement scope (bypasses caller's own OAuth client mapping).
4. **Null filtering**: If `sp_ICM_GetContractorBankingInfoById` returns no row for an IC ID, that entry is silently dropped from the response.
5. **SSN encryption in-flight**: `GovernmentId` is decrypted to plaintext during GUID lookup, then re-encrypted before the `tbl_ICS` demographic match. The stored procedure receives only the integer `icId`, not any PII.
6. **USA/Canada fallback**: `ContractorGuidsService.GetContractorGuid` falls back from US to CA country code if no matching GUID is found — relevant to GUID creation, not this lookup.

---

## 8. PII Assessment

### PII Present: YES — Financial Sensitivity

| Field | Classification | Notes |
|---|---|---|
| `DirectDepositRouting` | PII / Financial | ABA routing number (9-digit, bank-specific) |
| `DirectDepositAccount` | PII / Financial | Full bank account number |
| `PaymentCardNumber` | PII / Financial | Full payment card number |
| `PaymentCardNumberMask` | Low-risk | Masked version only |
| `PaymentCardCustomerId` | PII-adjacent | Payment processor external reference |

### Fixture Scrubbing Strategy
Synthetic replacements are **well-established and feasible**:
- Routing numbers: Use valid-format ABA test routing numbers (e.g., `021000021` — JPMorgan Chase, widely used in test environments)
- Account numbers: Use synthetic 10-digit numbers (no checksum constraint)
- Payment card numbers: Use Luhn-valid test PANs (e.g., `4111111111111111` Visa, `5500005555555559` Mastercard)
- `PaymentCardCustomerId`: Any opaque string (e.g., `cus_test_abc123`)
- `PaymentCardNumberMask`: Derived from synthetic card number

**Conclusion:** PII does not block this migration. Synthetic financial data is standard practice. Fixtures must be scrubbed before recording — this is a **recording-stage action item**, not a research-stage blocker.

---

## 9. Feasibility Assessment

| Criterion | Status | Notes |
|---|---|---|
| Data available in OMS | ⚠️ Unverified | MCP database tools had connection hook errors; OMS schema not queried. ICM banking data must either be accessible from OMS or migrated. Verify at recording stage. |
| No PII blockers | ✅ Feasible | Synthetic financial data exists; fixtures can be scrubbed |
| Dependencies clear | ✅ Clear | Auth (GraphQL + Cognito table), ICM SP, contractor_guids table |
| Authorization understood | ✅ Understood | OAuthClientValidationAttribute + RequireSettlementClientId fully traced |
| No external service in hot path | ✅ | OpenForce API not involved; GraphQL only for public-client auth |
| Stored procedure definition | ⚠️ Unverified | `sp_ICM_GetContractorBankingInfoById` definition not retrieved (MCP hook error); I/O contract is clear from DTO, but internal table joins are unknown |

---

## 10. Migration Strategy

### Approach
OMS needs to implement an equivalent endpoint that:
1. Accepts `contractor_id` (GUID) + optional `icmClientId` query param
2. Resolves the GUID to internal contractor record(s) — OMS likely has a `contractors` or `contractor_guids` equivalent
3. Applies STM/client scoping
4. Returns the banking/deposit fields for each matched record

### ICM Stored Procedure Dependency
The core data (`sp_ICM_GetContractorBankingInfoById`) lives in the ICM SQL Server database. For OMS migration, two options:
- **Option A**: OMS queries the ICM database directly (federated query / read replica)
- **Option B**: Banking data is migrated/replicated into OMS's own schema

This decision must be confirmed during recording setup. If ICM data is not yet available from OMS, this would become a data-availability blocker at that stage.

### Auth Migration
- `RequireSettlementClientId` logic must be replicated or replaced with an OMS-equivalent auth model
- GraphQL viewer validation for public clients must be preserved or replaced with an OMS-native RBAC check

### Recording Stage Checklist
- [ ] Confirm OMS has access to banking data (directly or via ICM)
- [ ] Confirm stored procedure definition (`sp_ICM_GetContractorBankingInfoById`) — query ICM DB when MCP tools are available
- [ ] Create synthetic contractor GUID fixture with known IC ID resolution
- [ ] Scrub all financial fields in recorded fixtures (routing, account, card numbers)
- [ ] Verify STM client scoping is preserved in OMS response

---

## 11. File Summary

| File | Role | Key Lines |
|---|---|---|
| `ContractorsController.cs` | HTTP endpoint, auth wiring | 328–360, 396–431 |
| `ContractorsService.cs` | PII encryption, thin dispatch | 464–468, 502–503 |
| `ContractorsRepository.cs` | IC ID resolution, SP execution | 238–249, 449–464 |
| `DepositOptionsDto.cs` | Response model | 4–31 |
| `ContractorGuidEntity.cs` | contractor_guids table model | 1–34 |
| `IcEntity.cs` | tbl_ICS table model | 1–178 |
| `ContractorGuids/ContractorGuidsService.cs` | GUID→entity lookup + decrypt | 44–54 |
| `Attribute/OAuthClientValidationAttribute.cs` | Auth filter (JWT + GraphQL) | 23–138 |
| `Startup.cs` | DI / connection strings | 37–117 |
| `Constants.cs` | OAuth client mappings, FullAccessToStmClientsId | entire file |
