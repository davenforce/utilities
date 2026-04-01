# ENG-24314: Contractor GUIDs Fixture Recording Strategy

## Key Finding: This is a NEW Endpoint

**Important:** The `/contractor-guids` endpoint we're implementing for ENG-24314 **does not exist in UAT**.

### UAT's `/contractor-guids` Endpoint
- **Purpose:** Look up a **specific** contractor's GUID
- **Method:** GET with query parameters
- **Required Parameters:**
  - `last_name` - Contractor's last name
  - `date_of_birth` - Contractor's date of birth
  - `government_id` - SSN/SIN (9 digits)
  - `country_code` - "USA" or "CAN"
- **Response:** Single contractor GUID or 404
- **Use Case:** "Given a contractor's personal info, what's their GUID?"

### OMS's NEW `/contractor-guids` Endpoint (ENG-24314)
- **Purpose:** List **all** contractor GUIDs for a client
- **Method:** GET (authenticated via JWT with client_id)
- **Required Parameters:** None (client_id from JWT)
- **Response:** Array of all contractor GUIDs for that client
- **Use Case:** "What are all the contractors for this client?"

## Why FixtureRecorder Failed

The FixtureRecorder tried to hit UAT's `/contractor-guids` endpoint without parameters:

```bash
GET /contractor-guids?x-api-key=...
```

UAT responded with:
```json
{
  "message": "Missing required request parameters: [country_code, date_of_birth, last_name, government_id]"
}
```

This is **expected behavior** - UAT's endpoint requires contractor search parameters.

## Correct Fixture Recording Strategy

Since this is a NEW endpoint, we need to record fixtures from the **OMS API implementation**, not UAT.

### Approach 1: Record from Local OMS API

Run the OMS API locally and record responses:

```bash
# 1. Start OMS API
cd /Users/johndavenport/Documents/github/OforceMacroServices/Servers/API
dotnet run

# 2. Make authenticated requests for each client
curl -s "http://localhost:5173/contractors/contractor-guids-direct" \
  -H "Authorization: Bearer $JWT" | jq . > yzer_contractor_guids_01.json
```

### Approach 2: Record from OMS DEV Environment

Once deployed to DEV:

```bash
# Use actual DEV environment
curl -s "https://api.dev.oms.oforce.com/contractors/contractor-guids" \
  -H "Authorization: Bearer $JWT" | jq .
```

### Approach 3: Generate Fixtures from Database Queries

Query the OMS database directly and format as fixtures:

```bash
# Query for Yzer contractors
PGPASSWORD='...' psql \
  -h dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com \
  -p 5432 -U postgres -d oms_core \
  -c "SELECT json_agg(contractor.id) as contractor_guids
      FROM party client
      INNER JOIN party_relationship pr ON client.id = pr.to_party_id
      INNER JOIN party contractor ON pr.from_party_id = contractor.id
      WHERE client.external_id = '1178'
        AND client.party_type = 'ORGANIZATION'
        AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
        AND contractor.party_type = 'PERSON'
        AND contractor.status = 'ACTIVE';"
```

## Migrated Clients (from OMS Database)

| Client | Client ID | Party ID | Contractor Count |
|--------|-----------|----------|------------------|
| Xpedited Delivers, LLC | 1454 | e1437635-b605-4a57-a3ed-23527f5efc37 | 9,820 |
| Yzer 3PL LLC | 1178 | 1c724978-bb37-4186-b87e-677e81e92a3c | 2,949 |
| TForce | 1069 | ed5f6dbc-da93-4ec1-beb2-fd08ed880746 | 2,641 |
| T & T Logistics LLC | 1579 | 502eb6ff-c0b4-4b43-8f21-1408af8d3d5e | 60 |

## Updated FixtureRecorder Strategy

### Option 1: Modify FixtureRecorder for Local Recording

Update `appsettings.json` to support local recording:

```json
{
  "Local": {
    "BaseUrl": "http://localhost:5173",
    "Auth": {
      "TokenUrl": "https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token",
      "ClientId": "...",
      "ClientSecret": "...",
      "Scope": "https://api.oforce.com/api"
    }
  }
}
```

### Option 2: Manual Fixture Creation

Create fixtures manually from database query results:

```json
{
  "Metadata": {
    "FixtureId": "yzer_contractor_guids_01",
    "Scenario": "Get all contractor GUIDs for Yzer",
    "ClientName": "Yzer 3PL LLC",
    "ClientId": 1178,
    "RecordedAt": "2026-03-18T20:00:00Z",
    "RecordedBy": "database-query",
    "Tags": ["contractor-guids", "yzer", "ENG-24314"],
    "Priority": "high"
  },
  "Request": {
    "Method": "GET",
    "Path": "/contractor-guids",
    "PathParams": {},
    "QueryParams": {},
    "Headers": {
      "Authorization": "Bearer <JWT with client_id=1178>"
    }
  },
  "Response": {
    "Status": 200,
    "Body": "{\"contractorGuids\": [\"guid1\", \"guid2\", ...]}",
    "SizeBytes": 12345
  },
  "OmsMapping": {
    "TargetGraphqlQuery": "GetContractorGuids",
    "TargetDatabase": "oms_core",
    "TargetTables": ["party", "party_relationship", "xwalk_bridge"]
  }
}
```

## Next Steps for ENG-24314

1. **Test Local Implementation**
   - Start OMS API locally
   - Generate test JWTs for each client
   - Verify contractor-guids endpoint works

2. **Record Fixtures**
   - Use Approach 1 (local) or Approach 3 (database query)
   - Create fixtures for all 4 migrated clients
   - Store in `fixtures/recorded/<client>/contractor-guids/`

3. **Integration Tests**
   - Write xUnit tests using recorded fixtures
   - Test response format matches expected schema
   - Verify contractor counts match database

4. **Deploy to DEV**
   - Deploy OMS API to DEV environment
   - Record fixtures from DEV (Approach 2)
   - Validate against production-like data

## Finding New Test Contractors Using MCP

### Prerequisites: MCP Database Connections

Ensure `.mcp.json` in `api_factory/` has these connections configured:

```json
{
  "mcpServers": {
    "mssql-uat-icm": {
      "command": "node",
      "args": ["/Users/johndavenport/Documents/github/mssql-mcp-server/server.mjs"],
      "env": {
        "DB_USER": "notsa_uat",
        "DB_PASSWORD": "...",
        "DB_SERVER": "uat-e1-db-1.cmsprod.local",
        "DB_DATABASE": "icm_uat",
        "TRANSPORT": "stdio"
      }
    },
    "mssql-uat-settlement": {
      "command": "node",
      "args": ["/Users/johndavenport/Documents/github/mssql-mcp-server/server.mjs"],
      "env": {
        "DB_USER": "notsa_uat",
        "DB_PASSWORD": "...",
        "DB_SERVER": "uat-e1-db-1.cmsprod.local",
        "DB_DATABASE": "bbd_staging",
        "TRANSPORT": "stdio"
      }
    },
    "postgres-oms": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://postgres:<password>@dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com:5432/oms_core?sslmode=no-verify"
      ]
    }
  }
}
```

**Note:** For postgres, the password must be URL-encoded (e.g., `]` → `%5D`, `$` → `%24`, `!` → `%21`, `|` → `%7C`).

### Step 1: Find Active Contractors in Settlement (tbl_ICS)

Query Settlement database for active YZER contractors (client_id 1178):

```sql
-- MCP: mssql-uat-settlement / mcp_paginated_query
SELECT
    CAST(contractor_guid AS VARCHAR(36)) as contractor_guid,
    FNAME + ' ' + LNAME as name,
    ID as ic_id
FROM tbl_ICS
WHERE CLIENTID = 1178           -- YZER client
    AND ICSTATUS = 1            -- Active only
    AND contractor_guid IS NOT NULL
    AND UPPER(CAST(contractor_guid AS VARCHAR(36))) NOT IN (
        -- Exclude existing fixture GUIDs
        '8890386A-C471-4359-4437-08DCC8FFCFFF',
        '...'
    )
ORDER BY MODIFYDATE DESC
```

### Step 2: Verify Contractors Exist in OMS

Cross-check the GUIDs against OMS `xwalk_bridge` table:

```sql
-- MCP: postgres-oms / query
SELECT xw.external_id as contractor_guid
FROM xwalk_bridge xw
JOIN party p ON xw.party_id = p.id
WHERE xw.id_type = 'CONTRACTOR_GUID'
    AND p.status = 'ACTIVE'
    AND UPPER(xw.external_id) IN (
        '1E68A06E-9ED0-47CA-1C1C-08DE6A984754',
        '...'
    )
```

**Important:** Only use contractors that exist in BOTH databases.

### Step 3: Add to scenarios.json

Update `tools/FixtureRecorder/scenarios.json`:

```json
{
  "contractors": [
    {
      "contractorGuid": "1E68A06E-9ED0-47CA-1C1C-08DE6A984754",
      "scenarioName": "11_active_yzer_contractor_william_espinel",
      "description": "Active YZER contractor - William Espinel"
    }
  ]
}
```

### Step 4: Record Fixtures

```bash
cd /Users/johndavenport/Documents/github/OforceMacroServices/tools/FixtureRecorder
source ../../.envrc
dotnet run
```

The FixtureRecorder will:
1. Query OMS for party data (via `xwalk_bridge` → `party`)
2. Query Settlement for `tbl_ICS`, `tbl_IC_LOCATIONS` data
3. Call UAT API to get expected response
4. Save combined fixture to `Tests/APITest/Fixtures/Data/`

### OMS Database Schema Notes

- **Database:** `oms_core` (NOT `postgres`)
- **Schema:** `public` (tables are NOT prefixed with `party.`)
- **Key Tables:**
  - `xwalk_bridge` - Maps external IDs (contractor_guid) to party_id
  - `party` - Core party data with `party_attributes` JSONB
  - `party_address` - Addresses
  - `party_contact` - Contacts (email, phone)
  - `party_relationship` - Relationships between parties

### Settlement Database (bbd_staging) Key Tables

- `tbl_ICS` - Core contractor records (CLIENTID, ICSTATUS, SSN, etc.)
- `tbl_IC_LOCATIONS` - Contractor location assignments
- `tbl_ESIGNTERMINALLOCATIONS` - Location definitions
- `tbl_ROLLUPS` - Business entity (master) information

## Related Documentation

- `OMS_PARTY_SCHEMA_QUERIES.md` - Database queries for party schema
- `docs/database_vs_gql/` - Spike implementation (ENG-24310)
- `tools/FixtureRecorder/` - Fixture recording tool
- `tools/FixtureRecorder/Recorders/ContractorFixtureRecorder.cs` - SQL queries for recording
- ENG-24314 - Jira ticket for contractor-guids endpoint
