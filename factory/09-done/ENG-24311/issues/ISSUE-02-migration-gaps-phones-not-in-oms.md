# ISSUE-02: Migration gaps — 6 legacy phone numbers absent from OMS

**Status:** Open
**Scope:** 6 contractors with phones in ICM that were never migrated to OMS
**Severity:** Medium — data is correct per OMS state; ICM diverged post-migration
**Discovered via:** ENG-24311 phones integration test

---

## Summary

6 of the 7 failing phone tests fail because a phone number present in ICM UAT is simply
not in the OMS `party_contact` table. The OMS query is correct — the data was never
migrated, or was deleted from ICM after the OMS migration snapshot was taken.

Unlike ISSUE-01 (service bug), these are **pure data gaps**. No code change will resolve
them. Decision required: fix the data, or update the fixtures.

---

## Affected Contractors

### 1. Eric Spencer — `71FA1E64-2EC2-4FF0-5468-08DB9F39782A`
| | Type | Number |
|---|---|---|
| **Missing** | Business | `2402706351` |
| OMS party | `043ba00d-f114-4158-9fad-4d316d2d02fc` | |

OMS has: Mobile/2402168523, Home/3012665673, Business/301-266-5673.
The number `2402706351` has no row in `party_contact` for this party.

---

### 2. Oleg Bashtovoy — `94C045E1-AE85-4796-4877-08D5C36F2614`
| | Type | Number |
|---|---|---|
| **Missing** | Home | `4252520057` |
| OMS party | `01d15925-7cef-4957-bc79-2b958ab54f41` | |

OMS home number is `641-218-9404` (6412189404) — a completely different number.
`4252520057` has no row in `party_contact`. The ICM home number changed post-migration.

---

### 3. Cathy Dawson — `57356932-5B40-45D2-7A91-08DC3D101C9E`
| | Type | Number |
|---|---|---|
| **Missing** | Mobile | `8176961550` |
| OMS party | `00aed6b1-0a3d-482f-ae8b-b2e76b4c6b1d` | |

OMS has only Mobile/8181769615. `8176961550` is entirely absent from `party_contact`.

---

### 4. Kenneth Frost — `3CA8A9CF-AF82-4241-6265-08D5C2AF8513`
| | Type | Number |
|---|---|---|
| **Missing** | Business | `6308585040` |
| OMS party | `0a2f4654-8e3f-4836-81f3-017c069579d8` | |

OMS has: Mobile/630-558-1514, Home/6305581514, Business/630-558-1514.
The number `6308585040` has no row in `party_contact`. OMS has different numbers entirely.

---

### 5. Jonathan Witherspoon — `93232170-AC16-4335-E510-08DAA4870387`
| | Type | Number |
|---|---|---|
| **Missing** | Mobile | `6164088789` |
| OMS party | `0010c19d-ccf0-436b-8943-e393aff6f394` | |

OMS has only Mobile/6163294498. `6164088789` has no row in `party_contact`.

---

### 6. Joyce Byrd — `3C1632FF-EE04-4115-9EAD-08D5C2AF8513`
| | Type | Number |
|---|---|---|
| **Missing** | Business | `4789359497` |
| OMS party | `011c0867-cd34-4443-aa60-10299d7a9080` | |

OMS has: Home/4789571833, Business/478-957-1833.
`4789359497` has no row in `party_contact`. A different business number exists in OMS.

---

## OMS Evidence

All verified via direct query:

```sql
SELECT xb.external_id, xb.party_id, pc.contact_type, pc.value
FROM xwalk_bridge xb
LEFT JOIN party_contact pc ON pc.party_id = xb.party_id
WHERE xb.id_type = 'CONTRACTOR_GUID'
  AND xb.external_id IN (
    '71FA1E64-2EC2-4FF0-5468-08DB9F39782A',
    '94C045E1-AE85-4796-4877-08D5C36F2614',
    '57356932-5B40-45D2-7A91-08DC3D101C9E',
    '3CA8A9CF-AF82-4241-6265-08D5C2AF8513',
    '93232170-AC16-4335-E510-08DAA4870387',
    '3C1632FF-EE04-4115-9EAD-08D5C2AF8513'
  )
ORDER BY xb.external_id, pc.contact_type;
```

None of the missing numbers appear in the results.

---

## Root Cause Analysis

The OMS `party_contact` table was migrated from ICM at a point in time. ICM is a live
system — phone numbers are added, changed, and removed by contractors and operations.
These 6 numbers were either:

- **Present in ICM at migration time but removed before fixture capture** — ICM shrinks
  over time (deduplication, contractor self-service updates). This is the expected
  "superset tolerance" scenario the test strategy accounts for... in reverse.

- **Never migrated** — the migration ETL may have had gaps for certain contact_type
  mappings or edge cases (e.g. multiple business numbers per contractor).

The fixture capture happened against **live ICM UAT** after the OMS migration was done.
If ICM added phones after the migration snapshot, OMS won't have them.

---

## Options

### Option A: Update fixtures to match OMS reality (recommended for now)
Re-capture fixtures from ICM UAT. If ICM still has these numbers, re-run FixtureRecorder
to update the fixture files. If ICM no longer has them, that confirms they were removed.

**If ICM still has the numbers**: OMS has a real gap that needs a data backfill.
**If ICM no longer has the numbers**: the fixtures are stale; update them and move on.

### Option B: Backfill missing phones into OMS
For each missing number, insert the corresponding `party_contact` row into OMS.
Requires confirmation that ICM is the source of truth and the numbers are still active.

### Option C: Accept and document as known gaps
Mark these 6 fixtures as "data-drift" known failures. Add a skip marker or move them
to a separate test suite that is allowed to fail. Not recommended — masks real regressions.

---

## Recommendation

Run FixtureRecorder against ICM UAT and compare:
- If ICM UAT still returns these numbers → data backfill ticket needed
- If ICM UAT no longer returns them → update fixtures, tests pass, move on

The FixtureRecorder already handles this workflow.

---

## Affected Tests

All in `Tests/APITest/Integration/GetContractorPhonesTests.cs`:

| Fixture | Missing Number |
|---|---|
| `08_multi-phone_contractor_-_eric_spencer_-_home_mobile_work.json` | Business/2402706351 |
| `16_multi-phone_contractor_-_oleg_bashtovoy_-_home_mobile_work.json` | Home/4252520057 |
| `15_mobile-only_contractor_-_cathy_dawson.json` | Mobile/8176961550 |
| `02_multi-phone_contractor_-_kenneth_frost_-_home_mobile_work.json` | Business/6308585040 |
| `04_mobile-only_contractor_-_jonathan_witherspoon.json` | Mobile/6164088789 |
| `03_work-only_contractor_-_joyce_byrd.json` | Business/4789359497 |

Reports: `Tests/APITest/test-failures/phones/`
