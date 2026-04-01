# Jira Ticket: Address Migration Bug - Duplicate/Incorrect Primary Address

## Summary

OMS migration creates duplicate addresses with incorrect `line2` values and wrong `is_primary` flag

## Type

Bug

## Priority

Medium

## Component

Data Migration / OMS Party Migration

## Description

### Problem

The OMS party address migration is creating duplicate addresses for some contractors, with the incorrect address marked as `is_primary: true`. This causes API responses to return wrong `address2` values.

### Example: Emanuel Thompson

- **Contractor GUID**: `267D4236-360E-4CCE-0A29-08DE54929C2E`
- **Client**: YZER (1178)

**Settlement Source Data** (`tbl_ICS`):
```
ADDR1: "47 RIVERDALE AVE APT A620 APT A620"
ADDR2: NULL
CITY:  "YONKERS"
STATE: "NY"
```

**OMS `party_address` Table** (2 rows created):
| line1 | line2 | is_primary | created_at |
|-------|-------|------------|------------|
| 47 RIVERDALE AVE APT A620 APT A620 | A620 | **true** | 2026-01-28 |
| 47 Riverdale Ave | null | false | 2026-01-16 |

**Expected**: Single address with `line2: null`, matching Settlement source

**Actual**: Two addresses, wrong one marked primary with fabricated `line2: "A620"`

### Impact

- UAT API returns `address2: null` (correct)
- OMS API returns `address2: "A620"` (incorrect)
- Integration tests fail due to mismatch

### Root Cause Hypothesis

The migration may be:
1. Parsing "APT A620" from `ADDR1` and incorrectly populating `line2`
2. Creating addresses from multiple sources without deduplication
3. Setting `is_primary` based on wrong criteria

### Verification Query

```sql
-- Settlement source
SELECT ADDR1, ADDR2, CITY, STATE
FROM tbl_ICS
WHERE CONTRACTOR_GUID = '267D4236-360E-4CCE-0A29-08DE54929C2E';

-- OMS addresses
SELECT line1, line2, is_primary, created_at
FROM party_address pa
JOIN xwalk_bridge xw ON pa.party_id = xw.party_id
WHERE xw.id_type = 'CONTRACTOR_GUID'
  AND UPPER(xw.external_id) = '267D4236-360E-4CCE-0A29-08DE54929C2E'
  AND pa.status = 'ACTIVE'
ORDER BY is_primary DESC;
```

### Acceptance Criteria

1. Migration should not parse/extract apartment numbers from `ADDR1` into `line2`
2. `line2` should only be populated if Settlement `ADDR2` is non-null
3. No duplicate addresses should be created for the same contractor
4. Primary address should match Settlement source data exactly

### Affected Contractors

- Emanuel Thompson: `267D4236-360E-4CCE-0A29-08DE54929C2E`
- Likely others with "APT" in address line 1

### Related

- ENG-24310: Contractor endpoint migration
- Fixture test: `44_active_yzer_contractor_emanuel_thompson`
