# Research: GET /contractors/{contractor_id}/phones

## Jira: [ENG-24311](https://ictherightway.atlassian.net/browse/ENG-24311)

**Volume:** 825K requests/month
**Clients:** Diakon (733K/mo, 49.5% of their traffic), LaserShip (79K/mo), OnWay (13K/mo, 93.3% of their traffic)

---

## Legacy Implementation

### Controller
**File:** `api.contractors/src/Api.Contractors/ContractorsController.cs:305-326`

```csharp
[AllowAnonymous]
[HttpGet("{contractor_id}/phones")]
[ProducesResponseType(typeof(PhoneDto), 200)]
[ProducesResponseType(typeof(void), 404)]
public Task<IActionResult> GetPhonesByGuid(
    AttributeResponse attributeResponse,
    Guid contractor_id,
    [FromQuery] int? icmClientId = null)
```

- Class-level: `[Authorize(Policy = Security.Constants.PolicyApiAccess)]`
- Method-level: `[AllowAnonymous]` — **overrides class auth, endpoint is publicly accessible**

### Call Chain

```
Controller: GetPhonesByGuid (ContractorsController.cs:305)
  ↓
1. ContractorGuidsService.GetContractorGuidEntityByGuid(contractor_id)
   → Lookup GUID in contractor_guids table
   → Decrypt GovernmentId (SSN, Triple DES with PiiKey)
   → Returns null → 404

2. ContractorsService.GetIcIds(contractorGuidEntity, stmClientId)
   → Re-encrypts SSN
   → Queries Settlement DB (Settlement_tbl_ICS) by: CountryCode, DateOfBirth, LastName, SSN
   → Returns list of numeric IC IDs
   → Empty → 404

3. IcmService.GetPhoneNumbers(icIds)
   → Pass-through to IcmRepository.GetPhoneNumbers(icIds)

4. IcmRepository.GetPhoneNumbers(icIds) [IcmRepository.cs:20-48]
   → Raw SQL against ICM database
   → Returns List<PhoneDto>
```

### Service Layer
**File:** `api.contractors/src/Api.Contractors/IcmService.cs:33-34`

Simple pass-through — no business logic:
```csharp
public async Task<List<PhoneDto>> GetPhoneNumbers(IEnumerable<int> icIds) =>
    await _repo.GetPhoneNumbers(icIds);
```

### Repository / Data Access
**File:** `api.contractors/src/Api.Contractors/IcmRepository.cs:20-48`

```sql
SELECT DISTINCT p.number, p.extension, p.type
FROM Phones p
INNER JOIN Contacts c ON c.Id = p.ContactId
INNER JOIN UserContacts uc ON uc.ContactId = c.Id
INNER JOIN Users u ON u.Id = uc.UserId
INNER JOIN UserExternalSystemIds ue ON ue.UserId = u.Id AND ue.Type = 0
WHERE ue.ExternalId IN (<ic_ids>)
```

Note: Raw SQL with string interpolation of IC IDs — no parameterization (SQL injection risk in legacy code).

---

## Authorization

- **[AllowAnonymous]** at method level — no authentication required to call this endpoint
- Controller still calls `RequireSettlementClientId()` to resolve settlement client context, but AllowAnonymous bypasses the policy gate
- With no auth context, `stmClientId` resolves to `Constants.FullAccessToStmClientsId` (all clients visible)
- The `icmClientId` query param is accepted but unused in the phones flow

---

## Response DTO

**File:** `api.contractors/src/Api.Contractors/PhoneDto.cs`

```json
[
  {
    "Type": "Mobile",
    "Number": "5551234567",
    "Extension": null
  }
]
```

| Field | Type | Notes |
|-------|------|-------|
| `Type` | string | Enum→string: `Business` (0), `Mobile` (1), `Home` (2), `Fax` (3) |
| `Number` | string | Raw phone number string from ICM |
| `Extension` | string | Nullable — many records null or empty string |

**Phone types confirmed in UAT ICM DB:** 4 distinct type values (0, 1, 2, 3)

---

## Databases Involved (Legacy)

| Database | Connection | Tables Used |
|----------|-----------|-------------|
| API DB (contractor_guids) | `ContractorGuidsDbContext` | `contractor_guids` |
| Settlement DB | `ContractorsDbContext` | `Settlement_tbl_ICS` |
| ICM DB | `IcmDbContext` | `Phones`, `Contacts`, `UserContacts`, `Users`, `UserExternalSystemIds` |

---

## OMS Data Availability (Verified 2026-03-27)

### party_contact table

Phone data **has been migrated** to OMS PostgreSQL in the `party_contact` table:

| contact_type | count |
|-------------|-------|
| PHONE_MOBILE | 15,010 |
| PHONE_HOME | 7,304 |
| PHONE_WORK | 873 |
| PHONE_OTHER | 3 |

Schema:
```sql
party_contact (
  id           uuid NOT NULL,
  party_id     uuid NOT NULL,
  contact_type varchar NOT NULL,   -- PHONE_MOBILE, PHONE_HOME, PHONE_WORK, PHONE_OTHER
  value        varchar NOT NULL,   -- 10-digit phone number (no formatting)
  status       varchar NOT NULL,
  is_primary   boolean NOT NULL,
  created_at   timestamptz NOT NULL,
  updated_at   timestamptz NOT NULL
)
```

### GUID Lookup Chain in OMS

```
contractor_guid (from request)
  → party WHERE party_attributes->'legacy_ids'->>'contractor_guid' = '<guid>'
  → party_contact WHERE party_id = party.id AND contact_type LIKE 'PHONE%'
```

- `party.external_id` = numeric `ic_id` for DIRECT contractors
- `party.party_attributes.legacy_ids.contractor_guid` = the api.contractors GUID
- 14,929 of 15,500 PERSON parties have `contractor_guid` populated (96.3%)
- 14,927 of 14,929 GUID-linked parties have phone records (**99.99% coverage**)

### Type Mapping: ICM → OMS

| ICM Type (int) | ICM String | OMS contact_type |
|---------------|-----------|-----------------|
| 0 | `Business` | `PHONE_WORK` |
| 1 | `Mobile` | `PHONE_MOBILE` |
| 2 | `Home` | `PHONE_HOME` |
| 3 | `Fax` | *(no PHONE_FAX — possibly PHONE_OTHER or dropped)* |

---

## Data Gaps Found During Research

### 1. Extension field not migrated
`party_contact` has no `extension` column. The ICM `Phones.Extension` value was **not carried over** to OMS.

**Impact:** The legacy response includes `Extension` (usually null, but occasionally populated). OMS will always return `null` for Extension. This is likely acceptable since extensions are rarely populated, but needs verification with fixture data.

**Action:** During fixture recording, check how many UAT responses contain non-null extensions. If > 0, flag as data gap.

### 2. Fax type has no direct mapping
ICM type 3 = `Fax`. OMS has no `PHONE_FAX` contact_type. There are only 3 `PHONE_OTHER` records in OMS.

**Impact:** If any contractors have Fax numbers in the legacy system that clients rely on, those would be lost or mistyped in OMS.

**Action:** During fixture recording, check if any UAT responses return `"Type": "Fax"`. If > 0, investigate whether they map to `PHONE_OTHER` or were dropped.

### 3. ICM_ONLY contractors (571 parties) have no contractor_guid
Contractors that exist only in ICM (never enrolled via ICP/Settlement) do not have a `contractor_guid` in OMS. However, since these contractors also don't exist in the `contractor_guids` table in api.contractors, they cannot be requested via `contractor_id` GUID anyway — this is not a regression.

---

## Feasibility Analysis

### Checklist

- [x] **Data available**: Phone data migrated to OMS `party_contact` table (23K records)
- [x] **No PII blockers**: Phone numbers are not SSNs. Fixtures can use real UAT data.
- [x] **GUID lookup works**: `party_attributes.legacy_ids.contractor_guid` links directly to contractor GUIDs (14,929 parties)
- [x] **Phone coverage**: 99.99% of GUID-linked parties have phones in OMS
- [x] **Authorization understood**: AllowAnonymous — no auth to implement in OMS proxy
- [x] **Dependencies met**: Party contact data is present. Listed Jira dependencies are **already satisfied in UAT**.
- [ ] **Extension gap**: `extension` field not in OMS — will always return null (verify impact with fixtures)
- [ ] **Fax type gap**: No PHONE_FAX in OMS — verify if any clients use Fax numbers

### Decision

**Status: FEASIBLE — proceed to `03-recording`**

The data migration dependencies listed in ENG-24311 are satisfied in UAT. The `party_contact` table has phones with GUID-linkable party records at 99.99% coverage. The endpoint logic is simple.

The two data gaps (extensions, fax type) need to be characterized during fixture recording, not before. They are unlikely to be breaking for these clients.

---

## Migration Strategy

**Approach:**
1. OMS REST proxy: `GET /contractors/{id}/phones` → query PostgreSQL `party_contact`
2. Lookup: `party.party_attributes.legacy_ids.contractor_guid = $id` → JOIN `party_contact` WHERE `contact_type LIKE 'PHONE%'`
3. Map OMS contact_type → legacy Type string:
   - `PHONE_MOBILE` → `"Mobile"`
   - `PHONE_HOME` → `"Home"`
   - `PHONE_WORK` → `"Business"`
   - `PHONE_OTHER` → `"Fax"` (tentative — verify with fixture data)
4. Return `{ Type, Number, Extension: null }` array — backwards compatible shape
5. 404 if no party found for GUID

**Estimated complexity:** Low
- Simple read, no writes
- No authentication to implement
- Response shape is a flat array of 3 fields
- One JSONB attribute lookup + join

**Risks:**
- **Extension data loss**: Legacy returns extension from ICM; OMS will return null. If any active clients pass extensions downstream, this breaks silently.
- **Fax type mapping**: Only 3 PHONE_OTHER records in OMS — confirm these are fax numbers or identify if fax was simply dropped during migration.
- **Phone number format**: Legacy ICM stores raw strings (possibly with formatting); OMS stores 10-digit clean numbers. Verify during fixture recording that formats match.
- **Type string casing**: Legacy returns PascalCase (`"Mobile"`, `"Business"`) — OMS response must match exactly.
- **JSONB lookup performance**: ~~Querying `party_attributes` without index~~ — **confirmed `idx_party_attributes_gin` (GIN) exists on `party.party_attributes`**. JSONB lookups are indexed.

---

## Next Steps

1. **Move to `03-recording`**
2. During recording: capture fixtures for contractors with Mobile, Home, Business, and (if any) Fax phones
3. Verify extension null rate in UAT responses
4. Verify phone number format consistency (raw vs. formatted)
5. Check GIN index on `party.party_attributes` before implementation
