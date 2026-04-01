# Database Investigation: ENG-24310 Contractor Migration Testing

## Problem Statement

Integration tests for GET /contractors/{contractor_id} are failing because:
- Recorded fixtures use Yzer contractors from UAT (Alex Hutchinson, LORENA HERNANDEZ REYES, Tyreese Lofton)
- These contractors **do not exist** in OMS dev database
- Cannot perform 1-to-1 testing without matching data in both systems

## Database Topology

### UAT Environment (Legacy Contractors API)

**SQL Server: uat-e1-db-1.cmsprod.local**

1. **Database: contractor_guids**
   - Table: `contractor_guids` - GUID mapping and basic info
   - Credentials: `notsa_uat` / `u3gCRKMV$rJObH#`
   - MCP Server: `mssql-uat-contractors` ✅ WORKING

2. **Database: bbd_staging**
   - Table: `tbl_CLIENTS` - Client metadata
   - Credentials: `notsa_uat` / `u3gCRKMV$rJObH#`
   - MCP Server: `mssql-uat-icm` ✅ WORKING

### Dev Environment (OMS Party Schema)

**PostgreSQL: dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com**

- **Database: oms_core** (NEW PARTY SCHEMA)
  - Tables: `party`, `party_address`, `party_contact`, `xwalk_bridge`
  - User: `postgres`
  - Password: `pJuw]BZgG9~kO7tD0e?z3deX()rk`
  - Connection String: See `appsettings.json:13`
  - MCP Server: ❌ NOT CONFIGURED

**PostgreSQL: dev-ici-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com**

- **Database: oforce_contractors** (Event-sourced Marten DB)
  - Tables: Wolverine/Marten infrastructure tables
  - User: `devmaster`
  - Password: `gre63qGE%$YF#$@(*bvfd`
  - This is NOT the party schema - this is the Contractors service's event store

## Investigation Results

### UAT Contractor_guids Sample (Most Recent)
```
2AB202A3-8FF1-466B-C147-08DE80102700 | E2E-MILLS  | USA
CF8F3BB3-813E-4901-C146-08DE80102700 | UAT        | USA
DF097CB9-47F7-4ECC-C145-08DE80102700 | Name       | USA
1D00808E-1743-49E2-B54E-08DE74B1F4AF | BARCENAS   | USA
CDEF7CDA-7064-42E1-B54D-08DE74B1F4AF | HARVEY     | USA
```

**Status**: ❌ None exist in OMS dev

### OMS Dev Party Schema Sample (Most Recent)
```
6bc5f23f-0f26-4788-b9bc-daeca7418729 | DARIAN LA ROSA PADILLA | client 1044237
0dabf3e4-a6f7-4233-8883-2d74949911bf | Abdulmalik Abdella     | client 1044088
625c1b8a-3f5d-44c7-ad05-b33634ce820d | Shanel Davis           | client 1044077
e0b220ab-8086-45f5-a915-2463e3d33618 | Casey Schuette         | client 1044071
d5a780f5-9629-4257-91d4-e799715738bc | Sampson Ocran          | client 1044062
```

**Status**: ❌ None exist in UAT contractor_guids

### Yzer Contractors (Client 1178) in OMS Dev
```sql
WHERE p.external_id = '1178'
```

**Result**: 0 rows

### Root Cause Analysis

1. **OMS dev contains production data** - Contractors with client IDs 1044237, 1044088, etc. are real production contractors
2. **UAT contains test data** - E2E-MILLS, UAT, BARCENAS, HARVEY are test fixtures
3. **No overlap** - The two environments have completely different datasets
4. **Yzer not migrated** - Client 1178 (Yzer) contractors do not exist in OMS dev yet

## Solution Options

### Option 1: Seed OMS Dev with Test Data (RECOMMENDED)

**Approach**: Insert the UAT test contractors into OMS dev party schema

**Pros**:
- Tests can use existing fixtures
- Matches our recorded UAT responses exactly
- Clean test isolation

**Cons**:
- Requires database access to seed OMS dev
- Need to understand party schema structure
- May conflict with production data if external_id collisions

**Implementation**:
1. Extract full contractor details from UAT for E2E-MILLS, UAT, BARCENAS, HARVEY, YZER sample contractors
2. Transform to party schema format (party, party_address, party_contact, xwalk_bridge)
3. Insert into oms_core database
4. Re-run tests

### Option 2: Use Production Contractors and Re-record Fixtures

**Approach**: Pick OMS dev contractors, verify they exist in UAT, re-record fixtures

**Pros**:
- Uses real data
- No database seeding required

**Cons**:
- Production contractors in UAT may not have the same data structure as test contractors
- May expose PII in fixtures
- UAT contractor_guids table may not have all production contractors

**Implementation**:
1. Query OMS dev for contractors: `6bc5f23f-0f26-4788-b9bc-daeca7418729`, etc.
2. Query UAT contractor_guids to confirm they exist
3. Re-record fixtures from UAT API using these GUIDs
4. Update scenarios.json with new contractor GUIDs

### Option 3: Mock/Stub the Database (NOT RECOMMENDED)

**Approach**: Use in-memory database with seeded test data

**Cons**:
- Not true integration testing
- Doesn't validate party schema queries
- Defeats the purpose of 1-to-1 testing

## Recommended Action Plan

1. **Set up MCP server for OMS dev PostgreSQL**
   - Add `postgres-oms-core` to MCP config
   - Credentials from `appsettings.json:13`

2. **Seed OMS dev with UAT test contractors**
   - Extract E2E-MILLS (2AB202A3-8FF1-466B-C147-08DE80102700)
   - Extract UAT (CF8F3BB3-813E-4901-C146-08DE80102700)
   - Extract 3 Yzer contractors from existing fixtures
   - Transform to party schema
   - INSERT into oms_core

3. **Verify and run tests**
   - Confirm contractors exist in both systems
   - Run integration tests
   - Tests should pass with 1-to-1 data matching

## MCP Configuration Needed

Create `.mcp.json` in repo root or add to global MCP config:

```json
{
  "mcpServers": {
    "postgres-oms-core": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://postgres:pJuw]BZgG9~kO7tD0e?z3deX()rk@dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com:5432/oms_core"
      ]
    }
  }
}
```

## Testing Queries

### Verify UAT Contractor
```sql
-- UAT contractor_guids
SELECT id, last_name, date_of_birth, country_code
FROM contractor_guids
WHERE id = '2AB202A3-8FF1-466B-C147-08DE80102700';
```

### Verify OMS Dev Contractor
```sql
-- OMS dev party schema
SELECT p.id, p.legal_name, p.status, p.external_id
FROM party p
WHERE p.id = '2AB202A3-8FF1-466B-C147-08DE80102700';
```

### Count Contractors by Client
```sql
-- OMS dev
SELECT external_id as client_id, COUNT(*)
FROM party
WHERE party_type = 'PERSON'
GROUP BY external_id
ORDER BY COUNT(*) DESC;
```
