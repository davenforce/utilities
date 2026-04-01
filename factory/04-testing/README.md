# 04 - Testing

## Purpose
Write integration tests that validate OMS responses match UAT fixtures.

## Philosophy: Finding Busted Data IS The Point

**DO NOT swap out failing contractors or paper over data issues.** When a test fails:

1. **Investigate the root cause** - Is it a comparison strategy issue or actual data mismatch?
2. **Research the legacy API** - How does `api.contractors` determine the field value?
3. **Document the migration bug** - Create a Jira ticket with SQL queries and expected behavior
4. **Keep the failing fixture** - It proves the migration needs fixing

Fixtures exist to **surface data migration issues**. A failing test means either:
- The comparison strategy needs adjustment (our code problem)
- The migration has a bug (data team problem)

Both are valuable discoveries. Never delete a fixture just because it fails.

## Configuration: appsettings.Development.json

**Use `appsettings.Development.json` instead of `.envrc`** - it's the standard .NET pattern.

### Test Project Configuration

Create `Tests/APITest/appsettings.Development.json` (gitignored):

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Warning"
    }
  },
  "PII_DECRYPTION_KEY": "your-3des-decryption-key-here",
  "ConnectionStrings": {
    "DefaultConnection": "Server=uat-e1-db-1.cmsprod.local,1433;Database=icm_uat;...",
    "SettlementConnection": "Server=uat-e1-db-1.cmsprod.local,1433;Database=bbd_staging;...",
    "ReadOnlyConnection": "Server=uat-e1-db-1.cmsprod.local,1433;Database=icm_uat;...",
    "SettlementReadOnlyConnection": "Server=uat-e1-db-1.cmsprod.local,1433;Database=bbd_staging;...",
    "PartyContext": "Host=dev-oms-db-pg17.xxx.rds.amazonaws.com;Port=5432;Database=oms_core;..."
  }
}
```

### API Project Configuration

Create `Servers/API/appsettings.Development.json` (gitignored):

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning",
      "Microsoft.EntityFrameworkCore": "Warning"
    }
  },
  "PII_DECRYPTION_KEY": "your-3des-decryption-key-here",
  "ConnectionStrings": {
    "DefaultConnection": "...",
    "SettlementConnection": "...",
    "ReadOnlyConnection": "...",
    "SettlementReadOnlyConnection": "...",
    "PartyContext": "..."
  }
}
```

**Important**: Update `Program.cs` to read `PII_DECRYPTION_KEY` from config in Development mode:
```csharp
var decryptionKey = builder.Environment.IsDevelopment()
    ? builder.Configuration["PII_DECRYPTION_KEY"]
    : Environment.GetEnvironmentVariable("PII_DECRYPTION_KEY");
```

## The Only Test Pattern

There is exactly one kind of integration test in this codebase: **fixture comparison tests**.

We have recorded real UAT responses. We call OMS with the same inputs and verify the responses match. That's it. There is no other test to write.

**Do not write:**
- Hand-crafted assertion tests
- Tests that construct expected values in code
- Tests that verify behavior not present in the fixtures

**The canonical template is `GetContractorTests.cs`.** Copy it. Adapt the fixture path, the endpoint path, and the comparison strategy. Change nothing else about the structure.

### What the template does

1. Checks for fixtures on disk — skips gracefully in CI if absent
2. Loads each fixture file as a `JsonDocument`
3. Extracts `metadata.entityId` to build the request path
4. Applies `headers` from the fixture (e.g. `x-api-key`)
5. Calls the OMS endpoint via `HttpClient`
6. Compares the response to `expectedResponse` using a `ComparisonStrategy`
7. Writes a detailed failure report if mismatches are found

### What you need to create

1. **`Get{Endpoint}Tests.cs`** — copy `GetContractorTests.cs`, update:
   - Class name
   - Fixtures path (`Fixtures/Data/<endpoint-dir>`)
   - Endpoint path template (`/contractors/{id}/phones` etc.)
   - Comparison strategy class name

2. **`{Endpoint}ComparisonStrategy.cs`** — field-by-field comparison rules (see existing strategies for PII redaction, date truncation, GUID case-insensitivity patterns)

3. **`{Endpoint}TestFailureReport.cs`** — copy `ContractorTestFailureReport.cs`, update class name and output subdirectory (e.g. `test-failures/deposit-options/`)

4. **Mock model in `ContractorMockModels.cs`** — add a `{Endpoint}MockData` class matching the fixture's `databaseState` shape, so unit tests can deserialize fixtures

5. **`Get{Endpoint}UnitTests.cs`** — seeds in-memory SQLite from fixture `databaseState`, calls the service directly. Skips until service is implemented (05-implementation phase).

That is the entire scope of this phase.

### OMS Skills Available

When working in the OforceMacroServices repo, these Cursor skills can scaffold artifacts:

| Skill | Use for |
|-------|---------|
| `create-test-service` | Scaffolds xUnit service tests (Moq, FluentAssertions, InMemoryDatabase) |
| `create-test-resolver` | Scaffolds GraphQL resolver unit tests with feature flag gating |
| `create-dto` | Creates request/response DTOs in BaseShared following OMS conventions |
| `create-entity` | Creates EF Core entity models for OMS_Core or ICM_Legacy schema |
| `validate-artifact` | Validates artifacts exist and follow correct template before gating |

### Endpoints that return arrays

Some endpoints return a JSON array instead of a single object (e.g. deposit-options returns `List<DepositOptionsDto>`). The comparison strategy must handle this:
- Match items by a key field (e.g. `clientId`) rather than comparing positionally
- The `expectedResponse` in fixtures will be an array, not an object
- Integration tests deserialize the response as `JsonElement` and pass the whole array to the comparison strategy

### x-api-key is required per fixture

Every fixture must include a `headers` block with `x-api-key`. The integration test applies these headers before calling the endpoint. Without it, the OMS endpoint will 403/404 due to client scoping. See `03-recording/README.md` for how to find the correct key per client.

## Comparison Strategy (Critical!)

Create a `ContractorComparisonStrategy.cs` with explicit field-by-field comparison rules:

### PII Redaction Rules
OMS returns **last 4 digits only** for PII fields. Fixtures have full values from UAT.

```csharp
// SSN: "149020065" → compare last 4 "0065"
// DL: "F320430831770" → compare last 4 "1770"
// TIN: "789876456" → compare last 4 "6456"
ComparePiiRedacted("$.ssn", expected, actual, mismatches);
ComparePiiRedacted("$.drivers_license_number", expected, actual, mismatches);
ComparePiiRedacted("$.tin", expected, actual, mismatches);
```

### Email Comparison Rules
UAT and OMS may have different email addresses (different data sources).
**Compare username only, case-insensitive**:

```csharp
private static void CompareEmail(string path, JsonElement expected, JsonElement actual, List<string> mismatches)
{
    var expUsername = expStr?.Split('@').FirstOrDefault() ?? "";
    var actUsername = actStr?.Split('@').FirstOrDefault() ?? "";

    // Case-insensitive comparison
    if (!string.Equals(expUsername, actUsername, StringComparison.OrdinalIgnoreCase))
    {
        mismatches.Add($"  {path}: Email username mismatch...");
    }
}
```

### GUID Comparison Rules
Case-insensitive (SQL Server may return different casing):

```csharp
if (!string.Equals(expStr, actStr, StringComparison.OrdinalIgnoreCase))
{
    mismatches.Add($"  {path}: GUID mismatch...");
}
```

### Date Comparison Rules
Truncate to seconds (different systems have different precision):

```csharp
var expTruncated = new DateTime(expDate.Year, expDate.Month, expDate.Day,
    expDate.Hour, expDate.Minute, expDate.Second, DateTimeKind.Unspecified);
```

### String Comparison Rules
Case-insensitive for most fields:

```csharp
if (!string.Equals(expStr, actStr, StringComparison.OrdinalIgnoreCase))
{
    mismatches.Add($"  {path}: String mismatch...");
}
```

## Critical: JSON serialization (ENG-24310 learning)
- OMS API must return **snake_case** field names (not PascalCase)
- Configure in `Program.cs`:
```csharp
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.SnakeCaseLower;
    });
```
- Fixtures from UAT use snake_case, DTOs use PascalCase
- Serialization converts automatically: `FirstName` → `first_name`

## Run tests

```bash
# Full validation
dotnet test Tests/APITest/APITest.csproj --filter "FullyQualifiedName~AllFixtures"

# With detailed output
dotnet test Tests/APITest/APITest.csproj --filter "FullyQualifiedName~AllFixtures" -v n
```

## Test Failure Reports

Tests generate failure reports in `Tests/APITest/test-failures/`:
- `{fixture_name}_failure.md` - detailed comparison
- Shows expected vs actual for each field
- Categorizes mismatches (PII, dates, strings, etc.)

Clear stale reports before running:
```bash
rm -f Tests/APITest/test-failures/*.md
```

## Common Issues

### 1. PII fields returning encrypted values
**Symptom**: SSN returns "FD0F" instead of "0065"
**Cause**: `PII_DECRYPTION_KEY` not configured
**Fix**: Add key to `appsettings.Development.json`

### 2. Email mismatches
**Symptom**: "JamaalJFudge@m5company.com" vs "jamaaljfudge@gmail.com"
**Cause**: Different email sources in UAT vs OMS
**Fix**: Compare username only, case-insensitive

### 3. TIN empty for MASTER contractors
**Symptom**: Expected "6456", Actual ""
**Cause**: Migration didn't populate `tax_id_last4` from `tbl_ROLLUPS.TAXID`
**Fix**: Data migration issue - file Jira ticket

### 4. Contractor type misclassified (MASTER vs DIRECT)
**Symptom**: TIN null, `master_info` missing in OMS
**Cause**: Migration didn't replicate legacy type logic:
```csharp
// api.contractors/ContractorsService.cs lines 504-512
if (RollupId == 0) return "direct";
if (Rollup.OwnerSsn == IC.SSN) return "master";
return "subcontractor";
```
**Fix**: Migration must compare `tbl_ICS.SSN` with `tbl_ROLLUPS.OWNER_SSN`

### 5. Stale environment variables
**Symptom**: Using wrong OAuth credentials despite correct appsettings
**Cause**: `.envrc` vars still in shell
**Fix**: `unset OAUTH_CLIENT_ID OAUTH_CLIENT_SECRET`

## Test-Driven Development
Tests should **fail** at this stage - that's expected! We write tests first, then implement to make them pass.

## Investigation Workflow for Failures

When a test fails or a scenario looks like it needs skipping, **investigate before deciding**. The cause determines the fix — and it's often not what it looks like at first.

### Decision tree

```
test fails / scenario produces unexpected result
  │
  ├─► Query the databases first (use MCP tools)
  │     - Settlement: tbl_ICS, tbl_ROLLUPS, tbl_clients
  │     - OMS: party, party_attributes, xwalk_bridge
  │     - UAT ICM: ic_phones, users, contacts
  │
  ├─► Comparison strategy bug?
  │     Symptom: field values match semantically but comparison rejects them
  │     (e.g. case mismatch, date precision, PII not being redacted)
  │     Fix: update ComparisonStrategy.cs — keep the fixture
  │
  ├─► OMS implementation bug?
  │     Symptom: OMS queries wrong table, maps wrong field, applies wrong logic
  │     (e.g. wrong JOIN, missing WHERE clause, field derived differently than legacy)
  │     Fix: fix the handler/service code — keep the fixture
  │
  ├─► Data migration gap?
  │     Symptom: OMS data is structurally correct but value differs from UAT
  │     because the migration didn't populate a field correctly
  │     (e.g. TIN empty for MASTER contractors, missing rollup data)
  │     Fix: document with SQL evidence, file Jira for data team — keep the fixture
  │
  └─► UAT data is genuinely corrupt / non-deterministic?
        Symptom: UAT itself returns inconsistent results, duplicate rows causing
        ordering issues, contractor doesn't exist in OMS dev
        Fix: mark skip in scenarios.json with a specific skipReason including
        Jira ticket number — this is the last resort, not the default
```

**Skipping is the last resort.** If you're considering a skip, first verify by querying both databases that the data issue is in UAT and not in the OMS implementation.

### Investigation queries

```sql
-- Settlement: Check contractor and rollup data
SELECT ic.*, r.TAXID, r.OWNER_SSN
FROM tbl_ICS ic
LEFT JOIN tbl_ROLLUPS r ON ic.ROLLUPID = r.ID
WHERE ic.CONTRACTOR_GUID = 'xxx';

-- OMS: Check party_attributes
SELECT party_attributes->'master_info', party_attributes->'business'
FROM party WHERE id = 'xxx';

-- OMS: Verify xwalk mapping
SELECT party_id, external_id, id_type
FROM xwalk_bridge
WHERE UPPER(external_id) = 'UAT-GUID-UPPERCASE';
```

### When the UAT Data Itself Is Unfixable

Sometimes a fixture fails not because of an OMS bug but because UAT has corrupt or non-deterministic data (duplicate records, ordering issues, bad migration source data). In that case, skip the scenario at the recorder level rather than keeping a permanently failing fixture.

Add `skip` and `skipReason` to the scenario entry in the endpoint's `scenarios.json`:

```json
{
  "endpoint": "contractorPhones",
  "scenarioName": "14_some_problematic_scenario",
  "description": "...",
  "skip": true,
  "skipReason": "ENG-12345 — duplicate phone contacts in UAT causing non-deterministic ordering",
  "parameters": {
    "contractorGuid": "..."
  }
}
```

The recorder logs `⏭️  Skipped: 14_some_problematic_scenario — ENG-12345 ...` and moves on. `skipReason` is required — the recorder hard-fails on `skip: true` without it to prevent silent data loss.

**When to skip vs keep:**

| Situation | Action |
|-----------|--------|
| OMS returns wrong value (migration bug) | Keep fixture, file Jira |
| Comparison strategy needs tuning | Keep fixture, fix strategy |
| UAT data is corrupt / non-deterministic | Skip in scenarios.json, file Jira |
| Contractor not in OMS dev database | Skip in scenarios.json, pick a replacement |

After marking a skip, re-run the recorder to replace the fixture with a clean one, then update `fixtures.manifest` with the new count.

Example investigation queries:
```sql
-- Settlement: Check contractor and rollup data
SELECT ic.*, r.TAXID, r.OWNER_SSN
FROM tbl_ICS ic
LEFT JOIN tbl_ROLLUPS r ON ic.ROLLUPID = r.ID
WHERE ic.CONTRACTOR_GUID = 'xxx';

-- OMS: Check party_attributes
SELECT party_attributes->'master_info', party_attributes->'business'
FROM party WHERE id = 'xxx';
```

## Next step
Move to `05-implementation/` to implement the endpoint and make tests pass.