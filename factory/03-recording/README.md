# 03 - Recording

## Purpose
Record fixtures from UAT for test-driven development.

## ⚠️ CRITICAL: Every Fixture Must Include DatabaseState

**Database state is not optional.** Every fixture that expects a 200 response MUST include a `databaseState` block capturing the exact OMS (and Settlement, if applicable) rows that produce the response. Without it:

- The QASeeder cannot seed local databases → QA tests run against empty data
- Integration tests cannot set up their mocks → tests fail or pass vacuously
- The fixture is useless for anything except documenting the API shape

### What to capture per endpoint

| Endpoint | OMS | Settlement |
|----------|-----|------------|
| `GET /contractors/{id}` | xwalk_bridge, party, party_address, party_contact | tbl_ICS, tbl_IC_LOCATIONS, tbl_ESIGNTERMINALLOCATIONS |
| `GET /contractors/{id}/phones` | xwalk_bridge, party, party_contact (PHONE_* only) | none |
| `GET /contractors/{id}/deposit-options` | xwalk_bridge, party | tbl_ICS, sp_ICM_GetContractorBankingInfoById |

### How FixtureRecorder captures database state

Each recorder subclass implements `QueryDatabaseStateAsync(entityId)` which queries the relevant databases and returns a typed `DatabaseState` object. This is serialized alongside `expectedResponse` into the fixture JSON.

**Adding a new endpoint recorder:**
1. Create `Models/YourEndpointDatabaseState.cs` — typed model for the DB rows you need
2. Create `Recorders/YourEndpointFixtureRecorder.cs` — extends `FixtureRecorderBase<TState, TResponse>`
3. Add a `case "yourendpoint":` in `Program.cs` switch
4. Add scenarios to `scenarios/your-endpoint.json`

### 404 fixtures do not need DatabaseState

Non-existent GUIDs and error cases deliberately have no database rows. Leave `databaseState` null for these — the QASeeder skips them gracefully.

---

## Recording Strategy

### When to Use Progressive Recording (10 at a time)
Use when **developing the comparison strategy** for a new endpoint:
- Comparison rules are unknown (PII redaction, case sensitivity, date precision)
- Need to iterate on `ComparisonStrategy.cs` as issues surface
- First time implementing an endpoint

### When to Use Batch Recording (50+ upfront)
Use when **comparison strategy is stable**:
- Record 50+ fixtures in one batch
- Run subsets during development
- Full suite runs in CI

```bash
# Development: Run first 5 fixtures
dotnet test --filter "01_|02_|03_|04_|05_"

# Development: Run first 10
dotnet test --filter "0[1-9]_|10_"

# CI: Run all fixtures
dotnet test --filter "AllFixtures"
```

### Fixture Naming Convention
Use numbered prefixes for easy filtering:
```
01_active_yzer_contractor_alex_hutchinson.json
02_active_yzer_contractor_essie_shelton.json
...
50_active_yzer_contractor_john_doe.json
```

## ⚠️ CRITICAL REQUIREMENT: Use Migrated Clients Only

**Contractors MUST be from migrated clients** - they need to exist in both UAT and OMS dev database!

### Migrated Clients

Query OMS dev database to check which clients have been migrated:

```sql
SELECT
    client.legal_name as client_name,
    client.external_id as client_id,
    client.id as party_id,
    COUNT(DISTINCT contractor.id) as contractor_count
FROM party client
INNER JOIN party_relationship pr ON client.id = pr.to_party_id
INNER JOIN party contractor ON pr.from_party_id = contractor.id
WHERE client.party_type = 'ORGANIZATION'
  AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
  AND contractor.party_type = 'PERSON'
GROUP BY client.legal_name, client.external_id, client.id
ORDER BY contractor_count DESC;
```

**Currently migrated** (as of 2026-03-18):
- **Xpedited Delivers, LLC** - Client ID: 1454, Party ID: e1437635-b605-4a57-a3ed-23527f5efc37 (9,820 contractors)
- **Yzer 3PL LLC** - Client ID: 1178, Party ID: 1c724978-bb37-4186-b87e-677e81e92a3c (2,949 contractors)
- **TForce** - Client ID: 1069, Party ID: ed5f6dbc-da93-4ec1-beb2-fd08ed880746 (2,641 contractors)
- **T & T Logistics LLC** - Client ID: 1579, Party ID: 502eb6ff-c0b4-4b43-8f21-1408af8d3d5e (60 contractors)

### Finding Sample Contractors

**Best approach**: Query Settlement database for active contractors, then verify in OMS:

```sql
-- Step 1: Find active contractors in Settlement (bbd_staging)
SELECT TOP 20
    ic.CONTRACTOR_GUID,
    ic.FNAME,
    ic.LNAME,
    ic.ICSTATUS
FROM tbl_ICS ic
WHERE ic.CLIENTID = 1178  -- Yzer
  AND ic.ICSTATUS = 1     -- Active
ORDER BY ic.MODIFYDATE DESC;

-- Step 2: Verify contractor exists in OMS xwalk_bridge
SELECT party_id, external_id
FROM xwalk_bridge
WHERE id_type = 'CONTRACTOR_GUID'
  AND UPPER(external_id) = 'CONTRACTOR-GUID-FROM-STEP-1';
```

## x-api-key: How It Works and Where to Find It

`x-api-key` is an HTTP request header required by `api.contractors` (the UAT legacy API). It is **not** a query parameter.

### How it's used in api.contractors

The `x-api-key` value is a `client_guid` from Settlement `tbl_clients`. The API resolves it to a `stmClientId` and uses it to filter which contractors are visible:

```
x-api-key (header) → tbl_clients.client_guid → tbl_clients.ID (stmClientId)
                   → contractors filtered WHERE tbl_ICS.CLIENTID = stmClientId
```

If the key resolves to `stmClientId = -1` (FullAccess), all contractors are visible regardless of client. Otherwise only contractors belonging to that client are returned — every other GUID gets a **404**.

### Scenario-level vs global API key

`appsettings.Development.json` has a global `API_KEY`. The FixtureRecorder uses it as a fallback. But because contractors belong to different clients, a single global key will 404 for most of them.

**The fix**: add a `headers` field to each scenario with the correct `x-api-key` for that contractor's client. Scenario headers override the global key at request time.

```json
{
  "endpoint": "ContractorPhones",
  "scenarioName": "01_mobile-only_-_lekeshia_cohen",
  "description": "Mobile-only contractor",
  "headers": { "x-api-key": "FFC323CA-7643-46A2-8CF3-13BDFBCD3B08" },
  "parameters": { "contractorGuid": "0004AF3A-A34C-4C38-B3F0-08DB92C42AB8" }
}
```

### Finding the correct x-api-key for a contractor

Query Settlement (UAT `bbd_staging`) to get `client_guid` for a batch of contractor GUIDs:

```sql
SELECT
    UPPER(CONVERT(NVARCHAR(36), ic.contractor_guid)) AS contractor_guid,
    UPPER(CONVERT(NVARCHAR(36), MIN(c.client_guid)))  AS api_key,
    MIN(c.NAME) AS client_name
FROM tbl_ICS ic
JOIN tbl_clients c ON c.ID = ic.CLIENTID
WHERE ic.contractor_guid IN (
    'YOUR-GUID-1',
    'YOUR-GUID-2'
    -- ...
)
GROUP BY ic.contractor_guid
ORDER BY ic.contractor_guid;
```

The `client_guid` from that query is the value to put in `"x-api-key"`. Use `GROUP BY` + `MIN` to deduplicate — some contractors belong to multiple clients and any valid one works.

### When scenarios don't need per-scenario headers

If all contractors in a scenario file belong to the same client (e.g. all Yzer), the global `API_KEY` in appsettings handles it and you can omit `headers` from each scenario.

---

## Configuration: appsettings.Development.json

**Use `appsettings.Development.json` instead of `.envrc`** - it's the standard .NET pattern and works in all environments.

### FixtureRecorder Configuration

Create `tools/FixtureRecorder/appsettings.Development.json` (gitignored):

```json
{
  "ConnectionStrings": {
    "OMS": "Host=dev-oms-db-pg17.xxx.rds.amazonaws.com;Port=5432;Database=oms_core;Username=postgres;Password=xxx",
    "Settlement": "Server=uat-e1-db-1.cmsprod.local,1433;Database=bbd_staging;User Id=notsa_uat;Password=xxx;TrustServerCertificate=true"
  },
  "UAT_API_BASE_URL": "https://api.uat.oforce.com",
  "OAUTH_CLIENT_ID": "your-oauth-client-id",
  "OAUTH_SECRET": "your-oauth-secret",
  "OAUTH_TOKEN_ENDPOINT": "https://auth.uat.oforce.com/oauth2/token",
  "API_KEY": "your-fallback-api-key"
}
```

`API_KEY` is used as the default `x-api-key` for any scenario that does not specify a `headers` override. For multi-client scenario files (e.g. `contractor-phones.json`) each scenario carries its own key and this value is overridden per request.

**Important**: Ensure Program.cs loads Development config:
```csharp
var environment = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") ?? "Development";
var config = new ConfigurationBuilder()
    .SetBasePath(Directory.GetCurrentDirectory())
    .AddJsonFile("appsettings.json", optional: false)
    .AddJsonFile($"appsettings.{environment}.json", optional: true)
    .AddEnvironmentVariables()
    .Build();
```

### Clearing Stale Environment Variables

If you previously used `.envrc`, you may have stale env vars that override appsettings:
```bash
# Check for stale vars
printenv | grep -E "OAUTH|CONNECTION"

# Clear them
unset OAUTH_CLIENT_ID OAUTH_CLIENT_SECRET OAUTH_TOKEN_URI
```

## Process

1. **Create scenarios.json** with test scenarios to record
   - **MUST use contractors from migrated clients only**
   - Use real UAT data (but safe for fixtures - no real PII)
   - Cover success cases (200)
   - Cover error cases (400, 404)
   - Test with multiple clients if authorization-scoped

2. **Run FixtureRecorder**
   ```bash
   cd tools/FixtureRecorder
   # Update scenarios.json with your scenarios
   dotnet run
   ```

3. **Verify fixtures** were created
   - Check `OforceMacroServices/Tests/APITest/Fixtures/Data/`
   - Verify fixture structure matches expected format
   - Ensure no real PII in committed fixtures

4. **Verify contractor GUID mapping** (ENG-24310 learning)
   - **Critical**: Contractors get NEW GUIDs when migrated to OMS
   - OLD UAT GUID stored in `xwalk_bridge` table with `id_type = 'CONTRACTOR_GUID'`
   - Use MCP to verify each contractor from fixtures exists in both UAT and OMS:

   ```sql
   -- Check UAT contractor
   SELECT contractor_guid, first_name, last_name, email
   FROM tbl_ICS
   WHERE contractor_guid = 'OLD-UAT-GUID';

   -- Check xwalk mapping in OMS
   SELECT party_id, external_id as old_guid
   FROM xwalk_bridge
   WHERE id_type = 'CONTRACTOR_GUID'
     AND UPPER(external_id) = 'OLD-UAT-GUID';

   -- Verify contractor in OMS party table
   SELECT id, legal_name, status
   FROM party
   WHERE id = 'NEW-OMS-GUID';
   ```

5. **Document GUID mapping** in implementation directory
   - Create `GUID_MAPPING_ANALYSIS.md` with OLD → NEW GUID correlations
   - Record which contractors from fixtures are verified in OMS dev
   - Remove fixtures for contractors NOT in OMS dev

6. **Create fixtures.manifest** in the ticket directory as structured JSON:
   ```json
   {
     "ticket": "ENG-XXXXX",
     "endpoint": "/contractors/{contractor_id}",
     "recorded_at": "2026-03-30T00:00:00Z",
     "fixtures_dir": "/absolute/path/to/OforceMacroServices/Tests/APITest/Fixtures/Data/<endpoint-dir>",
     "scenarios_file": "/absolute/path/to/OforceMacroServices/tools/FixtureRecorder/scenarios/<endpoint>.json",
     "recorder_file": "/absolute/path/to/OforceMacroServices/tools/FixtureRecorder/Recorders/<Endpoint>FixtureRecorder.cs",
     "fixture_count": 50,
     "scenarios_count": 50
   }
   ```

   The runner gate will reject the manifest if:
   - fewer than 50 fixture files exist in `fixtures_dir`
   - any of the three paths do not exist on disk
   - any fixture is missing `databaseState` or `expectedResponse`

## Data Migration Issues

During recording, you may discover data migration gaps. Document them:

### TIN (Tax ID) Location by Contractor Type
TIN source in OMS `party_attributes` depends on contractor type:

| Type | TIN Location | Source |
|------|--------------|--------|
| MASTER | `master_info.tax_id_last4` | `tbl_ROLLUPS.TAXID` |
| DIRECT (with rollup) | `business.tax_id_last4` | `tbl_ROLLUPS.TAXID` |
| DIRECT (no rollup) | empty string | N/A |
| SUB | master's `master_info.tax_id_last4` | Master's rollup |

Legacy `api.contractors` derives type at runtime:
```csharp
if (RollupId == 0) return "direct";
if (Rollup.OwnerSsn == IC.SSN) return "master";
return "subcontractor";
```

### Email Differences
- UAT may have `@m5company.com` emails
- OMS may have `@gmail.com`, `@yahoo.com` etc.
- This is expected - different data sources

## Learnings

### API returns snake_case JSON
UAT `api.contractors` returns **snake_case** property names (`client_id`, `payment_option_name`), not camelCase or PascalCase. When deserializing API responses in the FixtureRecorder, use `JsonNamingPolicy.SnakeCaseLower`:
```csharp
var options = new JsonSerializerOptions
{
    PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
    PropertyNameCaseInsensitive = true
};
```
Using `CamelCase` will silently produce all-zero/null deserialized objects because `client_id` doesn't match `ClientId` under camelCase rules.

### Don't scrub PII in fixtures
Fixtures are gitignored and never committed. They need real data for validation — scrubbing routing numbers, card numbers, etc. to synthetic values makes fixtures useless for verifying the OMS implementation returns correct data.

### Stored procedures live in bbd_staging, not ICM
`sp_ICM_GetContractorBankingInfoById` is in Settlement (`bbd_staging`), despite the "ICM" in its name. It wraps `sp_ICM_GetContractorBankingInfo` which queries `tbl_ICS` columns (`DIRECTDEPOSIT`, `ROUTINGNUM`, `ACCTNUM`, `DDTYPE`, `ONBlue`, `BlueCustID`, `BlueCardID`) plus `tbl_ROLLUPS` for business info.

### OMS does not have banking data
OMS has `party_direct_deposit_access` (lockout tracking) and `party_direct_deposit_change` (change requests) but **no table storing current banking state**. The deposit-options endpoint will need to continue querying Settlement or the banking data needs migration into OMS.

## Important
- **Never commit real PII** - Use test contractors with fake data
- Record from **UAT**, not production
- **x-api-key is an HTTP header**, not a query parameter — set it per-scenario in `headers` when contractors span multiple clients
- **appsettings.Development.json is gitignored** - credentials stay local

## Next step
Move to `04-testing/` to write integration tests against these fixtures.
