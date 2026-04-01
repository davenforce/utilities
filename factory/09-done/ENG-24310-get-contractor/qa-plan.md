# QA Plan: GET /contractors/{contractor_id}

**Ticket**: ENG-24310
**Endpoint**: `GET /contractors/{contractor_id}`
**Status**: ✅ **14/14 tests passing**

---

## Overview

Validate that OMS `GET /contractors/{id}` returns responses matching legacy UAT API.

---

## Test Environments

| Environment | URL | Purpose |
|-------------|-----|---------|
| LocalQA | `http://localhost:5174` | Local testing with seeded data |
| UAT (Legacy) | `https://uat-api.oforce.com` | Ground truth for comparison |

---

## Quick Start

```bash
# 1. Ensure databases are running
#    - PostgreSQL (local): oms_qa database
#    - MSSQL (Docker): settlement_qa via api_factory-mssql-1

# 2. Seed the data
cd tools/QASeeder && dotnet run

# 3. Start the API
cd Servers/API && dotnet run --launch-profile LocalQA

# 4. Run QA tests
./qa-tests.sh
```

---

## QA Test Script

All tests are in **`qa-tests.sh`**. Run with:

```bash
./qa-tests.sh                           # Uses localhost:5174
./qa-tests.sh http://localhost:5174     # Explicit URL
```

### Test Coverage (14 tests)

| # | Test | Contractor | Validates |
|---|------|------------|-----------|
| 1 | Active SUB contractor | Alex Hutchinson | Basic data, type=subcontractor, status=1 |
| 2 | MASTER contractor | Quantez Black | type=master, tin populated, master_contractor_id=self |
| 3 | DIRECT sole proprietor | Essie Shelton | Treated as master (type=master, tin populated) |
| 4 | SUB contractor TIN | Alex Hutchinson | tin=null, master_contractor_id points to master |
| 5 | Location data | Alex Hutchinson | location and locations[] populated |
| 6 | Non-existent GUID | - | Returns 404 |
| 7 | Malformed GUID | - | Returns 400 |
| 8 | Empty GUID | - | Returns 400 |
| 9 | SSN decryption | Alex Hutchinson | Returns exactly 4 digits |
| 10 | Drivers license | Alex Hutchinson | Returns last 4 or empty |
| 11 | Address fields | Alex Hutchinson | address1, city, state populated |
| 12 | Email | Alex Hutchinson | Contains @ |
| 13 | Contracted date | Alex Hutchinson | contracted_on not null |
| 14 | Health check | - | Server responding |

### Test Contractors

| GUID | Name | Type | Used For |
|------|------|------|----------|
| `8890386a-c471-4359-4437-08dcc8ffcfff` | Alex Hutchinson | SUB | Most tests |
| `b364b671-bb78-4a3e-3580-08daf809d09e` | Quantez Black | MASTER | TIN/master logic |
| `c4568657-dd66-47b8-02ee-08d932ce98de` | Essie Shelton | DIRECT (sole prop) | Sole proprietor logic |

### Not Covered (fixture gaps)

- Inactive contractor (no inactive fixtures available)
- Multi-location contractor (no fixtures with multiple distinct locations)

---

## Comparison Strategy

| Field Type | Strategy |
|------------|----------|
| SSN/TIN | Last 4 digits only |
| GUIDs | Case-insensitive comparison |
| Timestamps | Exact match |
| Strings | Exact match |
| Null fields | Graceful handling |

---

## Known Issues

| Issue | Status | Notes |
|-------|--------|-------|
| DIRECT sole proprietors show as "master" | Expected | `rollup_info.is_sole_proprietor=true` → `type: "master"` |
| Multi-location test coverage | Gap | No fixtures with multiple distinct locations |
| Address migration duplicates | Documented | Some contractors have duplicate addresses |

---

## Infrastructure Created

| File | Purpose |
|------|---------|
| `Servers/API/appsettings.LocalQA.json` | Connection strings for local DBs |
| `Servers/API/Properties/launchSettings.json` | LocalQA profile (port 5174) |
| `Servers/API/Security/DevAuthHandler.cs` | Dev auth bypass |
| `Servers/API/Program.cs` | Recognizes LocalQA environment |
| `tools/QASeeder/Program.cs` | Seeds OMS + Settlement from fixtures |
| `qa-tests.sh` | Automated QA test script |
| `qa-results.md` | Test run output and sample responses |

---

## Sign-Off

- [x] QA test script created (`qa-tests.sh`)
- [x] All 14 automated tests passing
- [x] LocalQA infrastructure working
- [x] No blocking issues discovered
- [ ] Cross-environment validation (needs UAT access)
- [ ] Ready for UAT deployment
