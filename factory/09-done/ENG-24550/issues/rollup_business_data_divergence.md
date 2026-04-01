# Data Migration Issue: OMS HasBusiness Diverges from Legacy for MASTER Contractors

**Jira:** ENG-24571 (linked to ENG-24550)
**Parent ticket:** ENG-24550
**Affected fixture:** 22_yzer_wendell_page
**Contractor GUID:** `a822de5c-86ea-4dd8-4d39-08ddc0291e56`
**Contractor:** Wendell Page (MASTER, Yzer 3PL, client 1178)
**Severity:** Low — 1 of 50 fixtures affected

## Summary

OMS `party_attributes.master_info` contains rollup data (`rollup_id: 219014, rollup_name: "WENDELL PAGE"`) but the legacy stored procedure `sp_ICM_GetContractorBankingInfo` returns `HasBusiness = false` for this contractor. The OMS deposit-options implementation returns `hasBusiness: true` with `businessId: 219014`, diverging from the legacy response.

## Root Cause

The legacy SP determines `HasBusiness` via:
```sql
LEFT JOIN tbl_ROLLUPS r ON ic.ROLLUPID = r.ID
...
CAST(CASE WHEN r.ID IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS HasBusiness
```

For Wendell Page, the `LEFT JOIN` to `tbl_ROLLUPS` returns no matching row, so `HasBusiness = false`. However, the OMS migration populated `master_info.rollup_id = 219014` from a different source or at a different time.

## Evidence

**OMS query:**
```sql
SELECT party_attributes->'master_info' FROM party
WHERE id = (SELECT party_id FROM xwalk_bridge
            WHERE id_type='CONTRACTOR_GUID'
            AND UPPER(external_id)='A822DE5C-86EA-4DD8-4D39-08DDC0291E56');
```
Returns: `{"rollup_id": 219014, "rollup_name": "WENDELL PAGE", "is_owner": true, ...}`

**UAT API response** (recorded fixture):
```json
{"hasBusiness": false, "businessId": null, "businessName": null}
```

## Impact

- 1 of 50 deposit-options fixtures fails
- Scenario skipped in `contractor-deposit-options.json` with `skipReason`
- No production impact — this is a data accuracy issue in the migration pipeline

## Recommended Fix

Investigate why `tbl_ROLLUPS` does not contain rollup ID 219014 in UAT Settlement (`bbd_staging`). Either:
1. The rollup was deleted/archived in Settlement after OMS migration captured it
2. The OMS migration populated `master_info` from a different table than `tbl_ROLLUPS`
3. The rollup ID in OMS `legacy_ids` doesn't match the actual `tbl_ROLLUPS.ID`

Verify with:
```sql
SELECT * FROM tbl_ROLLUPS WHERE ID = 219014;
```
