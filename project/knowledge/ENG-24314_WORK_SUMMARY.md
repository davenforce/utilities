# ENG-24314: Contractor GUIDs Endpoint - Work Summary

**Date:** March 18, 2026
**Status:** ✅ Fixtures Recorded for All Migrated Clients

## What We Accomplished

### 1. ✅ Identified Migrated Clients in OMS

Queried the `oms_core` database to find which clients have been migrated to the new party schema:

| Client | Client ID | Party ID | Active Contractors |
|--------|-----------|----------|-------------------|
| Xpedited Delivers, LLC | 1454 | e1437635-b605-4a57-a3ed-23527f5efc37 | 1,771 |
| Yzer 3PL LLC | 1178 | 1c724978-bb37-4186-b87e-677e81e92a3c | 1,484 |
| TForce | 1069 | ed5f6dbc-da93-4ec1-beb2-fd08ed880746 | 278 |
| T & T Logistics LLC | 1579 | 502eb6ff-c0b4-4b43-8f21-1408af8d3d5e | 54 |

**Total:** 3,587 active contractors across 4 clients

### 2. ✅ Updated FixtureRecorder Configuration

- **Updated `scenarios.json`** with contractor-guids scenarios for all 4 clients
- **Modified `Program.cs`** to support endpoints without path parameters
- **Updated `appsettings.json`** with all migrated client information including party IDs and contractor counts

### 3. ✅ Generated Fixtures from OMS Database

Created `generate_contractor_guids_fixtures.sh` script that:
- Queries the OMS database directly for contractor GUIDs
- Generates properly formatted fixtures for integration tests
- Records complete metadata for each client

**Generated Fixtures:**
- `fixtures/recorded/yzer/contractor-guids/01_get_all_contractor_guids_for_yzer.json` (71 KB, 1,484 contractors)
- `fixtures/recorded/xpedited/contractor-guids/01_get_all_contractor_guids_for_xpedited.json` (84 KB, 1,771 contractors)
- `fixtures/recorded/tforce/contractor-guids/01_get_all_contractor_guids_for_tforce.json` (14 KB, 278 contractors)
- `fixtures/recorded/tandt/contractor-guids/01_get_all_contractor_guids_for_tandt.json` (3.7 KB, 54 contractors)

### 4. ✅ Created Documentation

**New Knowledge Documents:**
1. **`OMS_PARTY_SCHEMA_QUERIES.md`** - Comprehensive guide to querying the party schema:
   - Connection details
   - Table schema reference
   - Useful queries for finding migrated clients
   - Troubleshooting guide
   - Performance tips

2. **`ENG-24314_FIXTURE_RECORDING_STRATEGY.md`** - Explains why UAT recording failed:
   - Clarifies difference between UAT's `/contractor-guids` (lookup by SSN) vs OMS's `/contractor-guids` (list all for client)
   - Documents the correct fixture recording approach
   - Provides alternative strategies for future fixture generation

## Key Discoveries

### Important Finding: This is a NEW Endpoint

The `/contractor-guids` endpoint we're implementing for ENG-24314 **does not exist in UAT**.

- **UAT's endpoint:** Looks up a single contractor GUID by personal info (SSN, DOB, name)
- **OMS's endpoint:** Returns all contractor GUIDs for an authenticated client

This is why the FixtureRecorder initially failed when trying to record from UAT - it was hitting a completely different endpoint with different parameters.

## Files Created/Modified

### FixtureRecorder Tool
- ✅ `tools/FixtureRecorder/scenarios.json` - Added 4 contractor-guids scenarios
- ✅ `tools/FixtureRecorder/Program.cs` - Added support for parameterless endpoints
- ✅ `tools/FixtureRecorder/appsettings.json` - Added all migrated client configurations

### Fixtures
- ✅ `fixtures/recorded/yzer/contractor-guids/` - Yzer fixtures (1,484 contractors)
- ✅ `fixtures/recorded/xpedited/contractor-guids/` - Xpedited fixtures (1,771 contractors)
- ✅ `fixtures/recorded/tforce/contractor-guids/` - TForce fixtures (278 contractors)
- ✅ `fixtures/recorded/tandt/contractor-guids/` - T&T fixtures (54 contractors)

### Scripts
- ✅ `tools/generate_contractor_guids_fixtures.sh` - Bash script to generate fixtures from database

### Documentation
- ✅ `project/knowledge/OMS_PARTY_SCHEMA_QUERIES.md` - Party schema query reference
- ✅ `project/knowledge/ENG-24314_FIXTURE_RECORDING_STRATEGY.md` - Fixture recording strategy
- ✅ `project/knowledge/ENG-24314_WORK_SUMMARY.md` - This summary

## Database Queries Used

### Find Migrated Clients
```sql
SELECT DISTINCT
    p.id as client_party_id,
    p.legal_name as client_name,
    p.external_id as legacy_client_id,
    COUNT(pr.id) as contractor_count
FROM party p
LEFT JOIN party_relationship pr ON p.id = pr.to_party_id
WHERE p.party_type = 'ORGANIZATION'
  AND p.status = 'ACTIVE'
  AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
GROUP BY p.id, p.legal_name, p.external_id
HAVING COUNT(pr.id) > 0
ORDER BY contractor_count DESC;
```

### Get Contractor GUIDs for a Client
```sql
SELECT json_agg(contractor.id)
FROM party client
INNER JOIN party_relationship pr ON client.id = pr.to_party_id
INNER JOIN party contractor ON pr.from_party_id = contractor.id
WHERE client.external_id = '1178'
  AND client.party_type = 'ORGANIZATION'
  AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
  AND contractor.party_type = 'PERSON'
  AND contractor.status = 'ACTIVE';
```

## Next Steps for ENG-24314

### 1. Write Integration Tests
Create xUnit tests using the generated fixtures:
```csharp
// tests/ApiFactory.Integration.Tests/ContractorGuidsTests.cs
[Fact]
public async Task GetContractorGuids_ForYzer_ReturnsExpectedCount()
{
    // Arrange
    var fixture = LoadFixture("yzer_contractor_guids_01");

    // Act
    var response = await _client.GetAsync("/contractor-guids");

    // Assert
    Assert.Equal(1484, response.ContractorGuids.Count);
}
```

### 2. Validate OMS Implementation
- Start OMS API locally
- Generate test JWTs for each client
- Test contractor-guids endpoint returns matching data
- Compare against fixtures

### 3. Deploy to DEV
- Deploy OMS API to DEV environment
- Test with real Auth0 JWTs
- Validate performance (should be <100ms)
- Record fixtures from DEV for comparison

### 4. Migration Validation
Compare fixture counts with original migration estimates:
- Xpedited: 1,771 vs expected 9,820 (⚠️ investigate discrepancy)
- Yzer: 1,484 vs expected 2,949 (⚠️ investigate discrepancy)
- TForce: 278 vs expected 2,641 (⚠️ investigate discrepancy)
- T&T: 54 vs expected 60 (✅ close match)

**Note:** Lower counts may indicate:
- Not all contractors migrated yet
- Different filtering criteria (only ACTIVE contractors)
- Database timestamp differences (migration still in progress)

## Related Tickets

- **ENG-24314** - Contractor GUIDs endpoint (THIS TICKET)
- **ENG-24310** - /contractor-guids spike (database vs GraphQL approaches)
- **ENG-23849** - FGA authorization integration
- **ENG-23861** - Contractor GraphQL service with party relationships

## Questions or Issues?

Check the knowledge docs:
- `OMS_PARTY_SCHEMA_QUERIES.md` for database queries
- `ENG-24314_FIXTURE_RECORDING_STRATEGY.md` for fixture recording
- `docs/database_vs_gql/` for spike implementation details
