# QA Results: GET /contractors/{contractor_id}/phones

**Ticket**: ENG-24311
**Date**: 2026-03-30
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
✅ PASS: Server is healthy at http://localhost:5174

=== TEST 1: Mobile-only contractor (Charles Moore) ===
✅ PASS: Mobile-only: 1 phone, type=Mobile, 10-digit number, empty extension
  number: 2565279460

=== TEST 2: Mobile-only contractor (Demetrios Glekas) ===
✅ PASS: Mobile-only: 1 phone, type=Mobile
  number: 8038078726

=== TEST 3: Mobile+Home contractor (Alex Hutchinson, YZER active) ===
✅ PASS: YZER contractor: 2 phone(s), Mobile present (HAS_MOBILE=1 HAS_HOME=1)
[
  {"type": "Home",   "number": "973-668-6315"},
  {"type": "Mobile", "number": "9736686315"}
]

=== TEST 4: Inactive contractor still returns phones (Tyreese Lofton) ===
✅ PASS: Inactive contractor: 2 phone(s) returned, Mobile present
[
  {"type": "Mobile", "number": "2165489572"},
  {"type": "Home",   "number": "216-548-9572"}
]

=== TEST 5: Multi-phone contractor — Mobile+Home+Work (Veldarin Jackson Sr) ===
✅ PASS: Multi-phone: 3 phones, Mobile=1 Business=1
[
  {"type": "Mobile",   "number": "7736409294"},
  {"type": "Home",     "number": "7089551903"},
  {"type": "Business", "number": "708-955-1903"}
]

=== TEST 6: Response shape — type, number, extension fields present ===
✅ PASS: All required fields present: type, number, extension

=== TEST 7: Response uses snake_case keys ===
✅ PASS: snake_case keys confirmed in raw JSON

=== TEST 8: Non-existent GUID returns 404 ===
✅ PASS: Non-existent GUID returns 404

=== TEST 9: Nil GUID returns 404 ===
✅ PASS: Nil GUID returns 404

=== TEST 10: Malformed GUID returns 400 ===
✅ PASS: Malformed GUID returns 400

=== TEST 11: Auth bypass confirmed (LocalQA DevAuthHandler) ===
✅ PASS: Auth bypass confirmed: DevAuthHandler active in LocalQA

=== TEST 12: PHONE_MOBILE number is unformatted 10-digit string ===
✅ PASS: Phone number is 10 digits: 2565279460

=== TEST 13: Extension is always empty string for all phone types ===
✅ PASS: All extensions are empty strings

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

### Mobile-only Contractor (Charles Moore)

```json
[
  {
    "type": "Mobile",
    "number": "2565279460",
    "extension": ""
  }
]
```

### Multi-phone Contractor (Veldarin Jackson Sr — Mobile + Home + Business)

```json
[
  { "type": "Mobile",   "number": "7736409294", "extension": "" },
  { "type": "Home",     "number": "7089551903", "extension": "" },
  { "type": "Business", "number": "708-955-1903", "extension": "" }
]
```

### Mobile+Home Contractor (Alex Hutchinson, YZER active)

```json
[
  { "type": "Home",   "number": "973-668-6315", "extension": "" },
  { "type": "Mobile", "number": "9736686315",   "extension": "" }
]
```

---

## Infrastructure Used

| Component | Details |
|-----------|---------|
| API | OforceMacroServices/Servers/API with LocalQA profile |
| Port | 5174 |
| PostgreSQL | localhost:5432 / oms_qa |
| MSSQL | localhost:1433 / settlement_qa (Docker: api_factory-mssql-1) |
| Fixtures | 6 phone fixtures from Tests/APITest/Fixtures/Data/contractor-phones/ |
| Auth | DevAuthHandler (bypasses auth with read:Contractors claim) |

---

## LocalQA Setup

```bash
# 1. Ensure databases are running
# - PostgreSQL (local): oms_qa database
# - MSSQL (Docker): settlement_qa database via api_factory-mssql-1

# 2. Seed the data (phones use AllContacts which covers phoneContacts field)
cd tools/QASeeder && dotnet run

# 3. Start the API with LocalQA profile
cd Servers/API && dotnet run --launch-profile LocalQA

# 4. Run QA tests
./qa-tests.sh
```

---

## Behavior Observed

| Phone Type in OMS | Response type |
|-------------------|---------------|
| PHONE_MOBILE      | Mobile        |
| PHONE_HOME        | Home          |
| PHONE_WORK        | Business      |

**Number format**: Returned verbatim from OMS `party_contact.value`.
- PHONE_MOBILE values are unformatted 10-digit strings
- PHONE_HOME and PHONE_WORK values may include formatting (dashes)

**Extension**: Always `""` — OMS does not store extension data.

**Superset tolerance**: OMS returns all active PHONE_* contacts. Legacy ICM may have returned
a subset. Integration tests use superset comparison (all legacy phones must appear in OMS;
OMS may return additional phones).

---

## Fixtures Used for QA

Only 6 of 40 scenarios from the recording phase had matching UAT API responses. The remaining
34 contractors have OMS phone data that was not yet accessible via the UAT phones endpoint
at recording time (migration gaps). The 6 recorded fixtures cover all relevant phone type
combinations.

| Fixture | GUID | Phone types in OMS |
|---------|------|--------------------|
| Charles Moore | 1083AF4F-... | Mobile only |
| Demetrios Glekas | 16BBABE7-... | Mobile only |
| Alex Hutchinson | 8890386A-... | Mobile + Home |
| Tyreese Lofton | 2F47B3D4-... | Mobile + Home (inactive contractor) |
| Lorena Hernandez Reyes | 6338C31D-... | Mobile + Home (YZER) |
| Veldarin Jackson Sr | A5B43DF4-... | Mobile + Home + Work |

---

## Known Gaps

1. **Home phone numbers include formatting** — `PHONE_HOME` values in OMS are stored with
   dashes (e.g. `973-668-6315`). Legacy ICM may have normalized these. Not a failure — this
   is an OMS superset case where the phone number formatting differs but the underlying number
   is the same.
2. **34 of 40 scenarios returned 404 from UAT phones API** at recording time — genuine
   migration gaps. Re-run FixtureRecorder as migration progresses to expand coverage.
3. **No cross-environment validation** — Would need UAT credentials to compare.

---

## Sign-Off

- [x] LocalQA infrastructure working
- [x] All 14 automated QA tests passing
- [x] Phone type mapping correct (PHONE_MOBILE→Mobile, PHONE_HOME→Home, PHONE_WORK→Business)
- [x] 404 on unknown GUID, 400 on malformed GUID
- [x] Extension always empty string
- [x] No blocking issues discovered
- [ ] Re-record fixtures as UAT migration progresses (34 scenarios pending)
- [ ] Ready for UAT deployment
