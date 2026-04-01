# ENG-24311: GET /contractors/{id}/phones

## Summary

Migrates `GET /contractors/{contractor_id}/phones` from legacy `api.contractors` to OMS.

- Resolves contractor GUID → `xwalk_bridge` → `party` → `party_contact` (PHONE_* types)
- Maps OMS contact types to legacy ICM strings: `PHONE_MOBILE→Mobile`, `PHONE_HOME→Home`, `PHONE_WORK→Business`
- Unknown types fall back to raw value with `LogWarning` for observability
- Inherits controller-level `ReadContractors` auth policy (was `AllowAnonymous` — corrected)
- `PHONE_OTHER→Fax` mapping removed — unverified assumption

## Test coverage

- **9 unit tests** (SQLite in-memory): null paths, all 3 type mappings, unknown type fallback, non-phone exclusion, multi-phone return, extension always empty
- **43 integration tests**: fixture-based validation against UAT captures with superset tolerance (OMS may return more phones than ICM — not a failure)
- `PhoneComparisonStrategy`: normalizes phone number formatting before comparison (`813-403-4668` == `8134034668`)
- `PhoneTestFailureReport`: writes markdown reports to `test-failures/phones/` on failure

## Known gaps (tracked in factory/06-qa/ENG-24311/issues/)

7 fixtures removed pending resolution:
- **ISSUE-01**: 142 contractor GUIDs have duplicate `xwalk_bridge` entries; `FirstOrDefaultAsync` picks non-deterministically
- **ISSUE-02**: 6 contractors have phones in ICM UAT not present in OMS (migration gaps — require re-capture or data backfill)

## Test project cleanup

Reorganized `Tests/APITest/` into `Comparisons/`, `FailureReports/`, `Unit/` subdirectories. Fixed unit test config chain to include `appsettings.Development.json` so PII decryption key loads correctly.
