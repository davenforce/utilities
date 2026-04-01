# QA Results: GET /contractors/{contractor_id}

**Ticket**: ENG-24310
**Date**: 2026-03-25
**Environment**: LocalQA (localhost:5174)
**Result**: ✅ **14/14 PASS**

---

## Quick Start

```bash
# Run all QA tests
./qa-tests.sh

# Or with custom URL
./qa-tests.sh http://localhost:5174
```

---

## Test Run Output

```
=== Health Check ===
✅ PASS: Server is healthy

=== TEST 1: Active SUB contractor returns complete data ===
✅ PASS: SUB contractor returns correct data
  of_id: 1673
  name: Alex Hutchinson
  type: subcontractor

=== TEST 2: MASTER contractor returns own GUID as master_contractor_id ===
✅ PASS: MASTER contractor returns correct data
  tin: 4512
  master_contractor_id: B364B671-BB78-4A3E-3580-08DAF809D09E

=== TEST 3: DIRECT sole proprietor treated as master ===
✅ PASS: DIRECT sole proprietor returns type=master
  type: master
  tin: 4775

=== TEST 4: SUB contractor has tin=null and master_contractor_id populated ===
✅ PASS: SUB contractor has null TIN and master reference
  tin: null
  master_contractor_id: 6B28EB5F-E2B6-479B-987C-08D6553B28AF

=== TEST 5: Contractor with location data ===
✅ PASS: Contractor has location data
  location: Carlstadt, NJ
  locations: ["Carlstadt, NJ "]

=== TEST 6: Non-existent GUID returns 404 ===
✅ PASS: Non-existent GUID returns 404

=== TEST 7: Malformed GUID returns 400 ===
✅ PASS: Malformed GUID returns 400

=== TEST 8: Empty GUID returns 400 ===
✅ PASS: Empty GUID returns 400

=== TEST 9: SSN returns last 4 digits only (decryption working) ===
✅ PASS: SSN returns 4 digits: 0065

=== TEST 10: Drivers license returns last 4 digits ===
✅ PASS: Drivers license format correct: '6564'

=== TEST 11: Address fields populated correctly ===
✅ PASS: Address fields populated
  address: 523 4TH AVE, BETHLEHEM, PA 18018

=== TEST 12: Email populated ===
✅ PASS: Email populated: a.hutchinson1980@hotmail.com

=== TEST 13: Contracted date populated ===
✅ PASS: Contracted date: 2024-09-11T00:00:00

======================================
QA TEST SUMMARY
======================================
Passed: 14
Failed: 0
Total:  14

All tests passed!
```

---

## Sample Responses

### SUB Contractor (Alex Hutchinson)

```json
{
  "id": "8890386a-c471-4359-4437-08dcc8ffcfff",
  "of_id": "1673",
  "company_name": null,
  "first_name": "Alex",
  "last_name": "Hutchinson",
  "middle_name": null,
  "email": "a.hutchinson1980@hotmail.com",
  "date_of_birth": "1980-01-12T00:00:00",
  "address1": "523 4TH AVE",
  "address2": null,
  "city": "BETHLEHEM",
  "state": "PA",
  "country": "USA",
  "postal_code": "18018",
  "drivers_license_number": "6564",
  "drivers_license_state": "PA",
  "contracted_on": "2024-09-11T00:00:00",
  "location": "Carlstadt, NJ ",
  "locations": ["Carlstadt, NJ "],
  "ssn": "0065",
  "tin": null,
  "status": 1,
  "external_id": "846147",
  "type": "subcontractor",
  "master_contractor_id": "6B28EB5F-E2B6-479B-987C-08D6553B28AF"
}
```

### MASTER Contractor (Quantez Black)

```json
{
  "id": "b364b671-bb78-4a3e-3580-08daf809d09e",
  "of_id": "1611",
  "first_name": "Quantez",
  "last_name": "Black",
  "type": "master",
  "tin": "4512",
  "master_contractor_id": "B364B671-BB78-4A3E-3580-08DAF809D09E"
}
```

---

## Infrastructure Used

| Component | Details |
|-----------|---------|
| API | OforceMacroServices/Servers/API with LocalQA profile |
| Port | 5174 |
| PostgreSQL | localhost:5432 / oms_qa |
| MSSQL | localhost:1433 / settlement_qa (Docker: api_factory-mssql-1) |
| Fixtures | 50 contractors from Tests/APITest/Fixtures/Data/ |
| Auth | DevAuthHandler (bypasses auth with read:Contractors claim) |

---

## LocalQA Setup

```bash
# 1. Ensure databases are running
# - PostgreSQL (local): oms_qa database
# - MSSQL (Docker): settlement_qa database via api_factory-mssql-1

# 2. Seed the data
cd tools/QASeeder && dotnet run

# 3. Start the API with LocalQA profile
cd Servers/API && dotnet run --launch-profile LocalQA

# 4. Run QA tests
./qa-tests.sh
```

---

## Files Created/Modified

| File | Purpose |
|------|---------|
| `Servers/API/appsettings.LocalQA.json` | Connection strings for local databases |
| `Servers/API/Properties/launchSettings.json` | LocalQA profile (port 5174) |
| `Servers/API/Security/DevAuthHandler.cs` | Dev auth bypass for LocalQA |
| `Servers/API/Program.cs` | Recognizes LocalQA as development-like environment |
| `tools/QASeeder/Program.cs` | Fixed column names for entity compatibility |
| `factory/.../qa-tests.sh` | Automated QA test script |

---

## Known Gaps

1. **No inactive contractor fixtures** - Cannot test inactive contractor behavior
2. **No multi-location fixtures** - All fixtures have single or duplicate locations
3. **No cross-environment validation** - Would need UAT credentials to compare

---

## Sign-Off

- [x] LocalQA infrastructure created and working
- [x] All 14 automated QA tests passing
- [x] No blocking issues discovered
- [ ] Cross-environment validation (requires UAT access)
- [ ] Ready for UAT deployment
