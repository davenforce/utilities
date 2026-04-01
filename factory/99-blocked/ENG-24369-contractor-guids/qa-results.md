# ENG-24369: Contractor-Guids QA Results

## Test Summary

| Test Type | Status | Count |
|-----------|--------|-------|
| Integration Tests | ✅ PASS | 2/2 |

## Scenarios Tested

### 01_happy_path_usa_hutchinson
- **Input**: HUTCHINSON, 1980-01-12, SSN 149020065, USA
- **Expected**: GUID 8890386a-c471-4359-4437-08dcc8ffcfff
- **Result**: ✅ PASS

### 02_happy_path_usa_shelton
- **Input**: SHELTON, 1973-01-06, SSN 330648390, USA
- **Expected**: GUID c4568657-dd66-47b8-02ee-08d932ce98de
- **Result**: ✅ PASS

## Encryption Verification

Verified 3DES encryption matches database:
- SSN `149020065` → `bb83fe626a0c02983a496dc4387efd0f` ✅

## Known Differences from Legacy

| Field | Legacy | OMS | Notes |
|-------|--------|-----|-------|
| Naming | camelCase | snake_case | OMS uses snake_case for consistency |
| profile_photo_uri | populated | null | tbl_ICS doesn't have this field |

## Edge Cases Not Yet Tested

- [ ] Not found (404) scenario
- [ ] USA→CAN fallback (tbl_ICS doesn't have country_code)
- [ ] Multiple matches scenario
- [ ] Invalid government_id format

## Notes

- tbl_ICS.DDCountry is unreliable (mostly NULL), so country_code filtering not implemented
- Handler returns most recent record when multiple matches exist (by ModifiedOn)
- Legacy throws exception on multiple matches; OMS is more lenient
