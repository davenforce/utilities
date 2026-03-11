# UAT Fixture Recording Infrastructure - Status

**Last Updated:** 2026-03-09
**Status:** ✅ **WORKING** - Successfully recording fixtures from UAT

## Quick Summary

We can now successfully record API fixtures from UAT Contractors API with proper authentication and authorization.

**Key Achievement:** Discovered that `x-api-key` must be passed as a **query parameter**, not a header.

## Working Configuration

### Authentication
- **OAuth Endpoint:** `https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`
- **Client ID:** `76eoun5sgc9oja997hiag15fu4` (InternalClient with universal access)
- **Client Secret:** `qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8`
- **Scopes:** `https://api.oforce.com/api https://api.oforce.com/internal-api`

### API Access
- **Base URL:** `https://api.uat.oforce.com`
- **X-API-KEY:** `C6F05C1C-4263-4602-9C9A-EBAFF7434C55` (as query parameter)
- **Pattern:** `GET /contractors/{guid}/phones?x-api-key={settlement-guid}`

### Recorded Fixtures
✅ **Yzer Contractor Phones:** `fixtures/recorded/yzer/contractors/phones/01_get_phones_for_active_yzer_contractor.json`
- Contractor: WILLIAM ESPINEL MOJICS
- GUID: `1E68A06E-9ED0-47CA-1C1C-08DE6A984754`
- Client ID: 1178 (Yzer 3PL LLC)
- Response: 200 OK, 1 phone number
- Response Time: 258ms

## Components

### 1. Fixture Recorder Tool
**Location:** `tools/FixtureRecorder/`
**Language:** C# (.NET)
**Status:** ✅ Working

**Features:**
- OAuth token acquisition with Cognito
- Scenarios-based recording from `scenarios.json`
- JSON fixture output with metadata
- Response time tracking
- Automatic directory creation

**Recent Changes:**
- Fixed: x-api-key now sent as query parameter (not header)
- Updated: Uses valid Yzer contractor GUID from UAT
- Updated: Proper output directory structure (`yzer/contractors/phones/`)

### 2. MCP Database Access
**Location:** `.mcp.json`
**Status:** ✅ Configured

**Connected Databases:**
- `mssql-uat-icm` - ICM UAT database (includes bbd_staging cross-database access)
- `mssql-uat-contractors` - Contractors UAT database

**Usage:**
- Finding valid contractor GUIDs for testing
- Validating OAuth client permissions
- Querying settlement client data

### 3. Test Data Sources
**Status:** ✅ Identified

**Yzer Contractors in UAT:**
- Table: `bbd_staging.dbo.tbl_ICS`
- Client ID: 1178
- Active Contractors: 10 found
- Field: `contractor_guid` contains API-compatible GUIDs

## Critical Discovery

### x-api-key Must Be Query Parameter

**What We Tried (Failed):**
```http
GET /contractors/{guid}/phones
Authorization: Bearer {token}
X-API-KEY: {settlement-guid}
```
Result: 403 Forbidden - "You do not have access to any Settlement Clients"

**What Works:**
```http
GET /contractors/{guid}/phones?x-api-key={settlement-guid}
Authorization: Bearer {token}
```
Result: 200 OK with phone data

**Implementation:**
```csharp
// Old (incorrect)
request.Headers.Add("X-API-KEY", "C6F05C1C-4263-4602-9C9A-EBAFF7434C55");

// New (correct)
var path = $"/contractors/{guid}/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55";
```

## Known Issues

### Resolved
- ✅ OAuth authentication to UAT Cognito
- ✅ Finding valid contractor GUIDs in UAT
- ✅ x-api-key authorization pattern
- ✅ Yzer contractor data availability

### Outstanding
- ⚠️ Fixture validation (QueryParams and Headers not yet captured in JSON)
- ⚠️ xUnit test infrastructure not yet built
- ⚠️ Additional scenarios not yet recorded (addresses, payments, etc.)

## Next Steps

### Immediate (Current Session)
1. ~~Clean up test files~~ ✅ Done
2. ~~Consolidate documentation~~ ✅ Done
3. Build xUnit test infrastructure

### Short Term
1. Record additional Yzer contractor scenarios:
   - Addresses
   - Payments (if applicable)
   - Documents (if applicable)
2. Update fixture schema to capture QueryParams and Headers
3. Add multiple contractors per scenario for edge cases

### Medium Term
1. Integrate with CI/CD for automated fixture recording
2. Set up fixture replay against OMS GraphQL
3. Build comparison tooling (UAT response vs OMS response)
4. Add performance benchmarking

## Test Data

### Yzer Contractors Available
| GUID | Name | Phone | Status |
|------|------|-------|--------|
| 1E68A06E-9ED0-47CA-1C1C-08DE6A984754 | WILLIAM ESPINEL MOJICS | 773-629-5827 | ✅ Recorded |
| A1467603-F831-47DA-0D65-08DE6A996563 | JAMAAL FUDGE | 904-962-2238 | Ready |
| 16DE24A3-D9D0-4890-1A3F-08DE6A984754 | JONATHAN PALAU | 201-647-1209 | Ready |
| CFC960A2-0053-4AC9-0C7B-08DE6A996563 | ONDER SARI | 609-372-7117 | Ready |
| FE3FE534-242D-45FD-1A3B-08DE6A984754 | KADEEM BROOKS | 914-424-3995 | Ready |

## Documentation

### Organized Structure
```
project/knowledge/
├── README.md                              # Main index
├── RECORDING_INFRASTRUCTURE_STATUS.md     # This file
├── setup/                                 # Setup & configuration
│   ├── cognito_oauth.md                  # OAuth credentials & flow
│   └── mcp_server_setup.md               # Database MCP servers
└── api/                                   # API documentation
    ├── contractors_api_authorization.md  # Authorization patterns
    └── contractors_api_endpoints.md      # Working endpoints
```

### Legacy Files (Deprecated)
- `cognito_credentials.md` → Moved to `setup/cognito_oauth.md`
- `contractors_api_authorization.md` → Updated in `api/`

## Lessons Learned

1. **Always check Postman logs carefully** - The working x-api-key was in the query string all along
2. **Cross-database queries work** - Can query bbd_staging from icm_uat MCP connection
3. **InternalClient=true is powerful** - Bypasses most restrictions when combined with x-api-key
4. **UAT data differs from Dev** - Yzer exists in bbd_staging.tbl_ICS, not in IndependentContractors table
5. **Test incrementally** - Start with simple endpoints (/contractors) before complex ones (/phones)

## References

- [Contractors API Authorization](api/contractors_api_authorization.md)
- [OAuth Configuration](setup/cognito_oauth.md)
- [Working Endpoints](api/contractors_api_endpoints.md)
- [MCP Setup](setup/mcp_server_setup.md)
