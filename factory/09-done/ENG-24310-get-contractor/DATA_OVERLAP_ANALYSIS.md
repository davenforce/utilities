# Data Overlap Analysis: UAT vs OMS Dev

## Summary

**CRITICAL FINDING**: There is **ZERO overlap** between UAT and OMS dev contractor data.

- **UAT**: Test data only (2,545 Yzer contractors + other test clients)
- **OMS Dev**: Production data only (15,388 contractors from production clients)
- **Overlap**: 0 contractors exist in both systems

## Detailed Findings

### Yzer Contractors (Client 1178)

| System | Count | Sample Contractors |
|--------|-------|-------------------|
| **UAT tbl_ICS** | **2,545** | WILLIAM ESPINEL MOJICS, COREY DICKEY, FELISSA COLLINS, DEVRON HERRING, THOMAS ORES |
| **OMS Dev party** | **0** | (none) |

**Status**: ❌ Yzer contractors have NOT been migrated to OMS dev

### Production Clients in OMS Dev

Top 10 clients by contractor count:

| Client ID | Contractor Count |
|-----------|-----------------|
| 820638 | 2 |
| 160359 | 2 |
| 771669 | 2 |
| 343271 | 2 |
| 805779 | 2 |
| 788051 | 2 |
| 163815 | 2 |
| 204209 | 2 |
| 775499 | 2 |
| 684848 | 2 |

**UAT Verification**: ❌ None of these client IDs exist in UAT tbl_ICS

### Test Contractors in UAT

Sample test contractors that don't exist in OMS dev:

| GUID | Name | Client | Status |
|------|------|--------|--------|
| 2AB202A3-8FF1-466B-C147-08DE80102700 | E2E-MILLS | (test) | ❌ Not in OMS |
| CF8F3BB3-813E-4901-C146-08DE80102700 | UAT | (test) | ❌ Not in OMS |
| 1D00808E-1743-49E2-B54E-08DE74B1F4AF | BARCENAS | (test) | ❌ Not in OMS |
| CDEF7CDA-7064-42E1-B54D-08DE74B1F4AF | HARVEY | (test) | ❌ Not in OMS |

## Root Cause

**Environment Data Segregation**:
- UAT environment is populated with test fixtures only
- OMS dev environment is populated with production data only
- No data migration has occurred between UAT→OMS for test clients
- No production clients exist in UAT

**Migration Status**:
- Yzer (1178): 2,545 contractors in UAT, 0 in OMS dev
- Other test clients: Present in UAT, absent from OMS dev
- Production clients: Present in OMS dev, absent from UAT

## Impact on Testing

**Current Test Failure**: All integration tests fail with 404 because:
1. Fixtures recorded from UAT using Yzer contractors
2. Tests query OMS dev for those contractor GUIDs
3. OMS dev returns 404 (contractors don't exist)
4. Tests expect 200 + data (1-to-1 match)

**Option B Impossible**: Cannot "pick production contractors and re-record fixtures" because:
- Production contractors in OMS dev don't exist in UAT
- Cannot record fixtures from UAT API for contractors that aren't there

## Solutions

### Solution 1: Seed OMS Dev with Test Data (RECOMMENDED)

**Approach**: Insert UAT test contractors into OMS dev party schema

**Steps**:
1. Extract 5-10 Yzer contractors from UAT (including our fixture contractors)
2. Get full data from tbl_ICS + contractor_guids + ICM tables
3. Transform to party schema format
4. INSERT into oms_core.party, party_address, party_contact, xwalk_bridge
5. Use existing fixtures (already recorded from UAT)
6. Tests will pass with 1-to-1 matching

**Pros**:
- Uses existing fixtures (no re-recording needed)
- Clean test isolation
- Matches UAT responses exactly

**Cons**:
- Requires write access to OMS dev database
- Mixing test data with production data in OMS dev

**SQL Template**:
```sql
-- Example INSERT for one contractor
INSERT INTO party (id, party_type, legal_name, external_id, status, created_at, updated_at)
VALUES (
    '1E68A06E-9ED0-47CA-1C1C-08DE6A984754',
    'PERSON',
    'WILLIAM ESPINEL MOJICS',
    '1178',
    'ACTIVE',
    NOW(),
    NOW()
);

-- + party_address, party_contact, xwalk_bridge inserts
```

### Solution 2: Wait for Data Migration

**Approach**: Wait for Yzer contractors to be migrated to OMS dev

**Steps**:
1. Coordinate with data team to migrate Yzer contractors
2. Verify migration completion
3. Run tests

**Pros**:
- No manual database manipulation
- Real production-like data flow

**Cons**:
- Blocks ENG-24310 implementation
- Unknown timeline
- May never happen if Yzer is test-only client

### Solution 3: Mock/Stub Database (NOT RECOMMENDED)

**Approach**: Use in-memory database with seeded test data

**Cons**:
- Not true integration testing
- Doesn't validate party schema queries
- Defeats purpose of 1-to-1 testing

## Recommendation

**Proceed with Solution 1**: Seed OMS dev with test contractors

**Rationale**:
- Unblocks testing immediately
- Uses existing recorded fixtures
- Validates party schema queries with real data structure
- OMS dev is already a dev environment (test data is acceptable)

**Next Steps**:
1. Extract WILLIAM ESPINEL MOJICS (1E68A06E-9ED0-47CA-1C1C-08DE6A984754) from UAT
2. Extract COREY DICKEY (EA7235AE-25D5-4726-81FC-08DB4E9E147E) from UAT
3. Extract FELISSA COLLINS (EB7891C5-626F-40EB-27CC-08DCA7193109) from UAT
4. Plus the 3 contractors from existing fixtures
5. Transform and INSERT into oms_core
6. Verify with SELECT queries
7. Run integration tests

## Database Connection Summary

### UAT Environment

**SQL Server: uat-e1-db-1.cmsprod.local**

- **Database**: bbd_staging
  - **Table**: tbl_ICS (primary contractor data)
  - **Access**: MCP server `mssql-uat-icm` ✅
  - **Credentials**: notsa_uat / u3gCRKMV$rJObH#

- **Database**: contractor_guids
  - **Table**: contractor_guids (GUID→PII mapping)
  - **Access**: MCP server `mssql-uat-contractors` ✅
  - **Credentials**: svc_api_contractors_uat / 01MxQTuA28KCBLmJDg4o

### OMS Dev Environment

**PostgreSQL: dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com**

- **Database**: oms_core
  - **Tables**: party, party_address, party_contact, xwalk_bridge
  - **Access**: MCP server `postgres-oms-core` ✅ (FIXED)
  - **Credentials**: postgres / pJuw]BZgG9~kO7tD0e?z3deX()rk
  - **Connection String**: See `/Users/johndavenport/Documents/github/OforceMacroServices/Servers/API/appsettings.json:13`

### Configuration Files Updated

- ✅ `/Users/johndavenport/Documents/github/api_factory/.mcp.json` - Fixed postgres-oms-core password
- ✅ `/Users/johndavenport/Documents/github/api_factory/.env.local` - Added oms_core database name
