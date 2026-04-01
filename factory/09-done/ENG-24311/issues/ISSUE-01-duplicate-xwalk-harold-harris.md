# ISSUE-01: Duplicate xwalk_bridge entries cause non-deterministic phone results

**Status:** Open
**Scope:** ~142 contractor GUIDs (0.96% of 14,787)
**Severity:** High — produces wrong/incomplete data non-deterministically
**Discovered via:** ENG-24311 phones integration test, contractor Harold Harris

---

## Summary

Harold Harris (`F1BCB46E-0EB0-49A9-E52E-08D5C2F29335`) has **two rows** in `xwalk_bridge`
pointing to two different `party` records, both with `party_type = 'PERSON'`. The current
service uses `FirstOrDefaultAsync` (no ORDER BY) which non-deterministically picks one.
The party it picks determines whether `Mobile/4048406654` appears in the response.

This is a **service logic bug** exposed by a **data integrity bug** — 142 GUIDs have
the same condition in production.

---

## Root Cause

### Data: Two xwalk_bridge rows for the same GUID

```
external_id                          | party_id                             | party_type
F1BCB46E-0EB0-49A9-E52E-08D5C2F29335 | 7c6a46ea-828a-44cd-94e3-08f62d360457 | PERSON
F1BCB46E-0EB0-49A9-E52E-08D5C2F29335 | 0160c1be-7738-42bf-b806-6b5a0486ec1d | PERSON
```

### Contacts on each party

**Party `7c6a46ea` (full set — the one we need):**
| contact_type | value          |
|---|---|
| PHONE_HOME   | 404-840-6654   |
| PHONE_MOBILE | 4048406654     | ← required by ICM
| PHONE_WORK   | (404) 840-6654 |
| EMAIL        | tommyg1300@gmail.com |

**Party `0160c1be` (incomplete — the one we get):**
| contact_type | value          |
|---|---|
| PHONE_HOME   | 4048406654     |
| PHONE_WORK   | (404) 840-6654 |
| EMAIL        | tommyg1300@gmail.com |

### Service bug

```csharp
// GetContractorPhonesService.cs
var xwalk = await partyContext.XwalkBridges
    .Where(x => x.IdType == "CONTRACTOR_GUID" && x.ExternalId == guidStr)
    .FirstOrDefaultAsync(cancellationToken);  // ← picks one; undefined which
```

When it picks `0160c1be`, the response is missing `Mobile/4048406654`. When it picks
`7c6a46ea`, the test passes. Result depends on EF/Postgres query plan at runtime.

---

## OMS Query Evidence

```sql
SELECT xb.external_id, xb.party_id, pc.contact_type, pc.value
FROM xwalk_bridge xb
LEFT JOIN party_contact pc ON pc.party_id = xb.party_id
WHERE xb.id_type = 'CONTRACTOR_GUID'
  AND xb.external_id = 'F1BCB46E-0EB0-49A9-E52E-08D5C2F29335'
ORDER BY xb.party_id, pc.contact_type;
```

Returns 7 rows across 2 party_ids (shown above).

---

## Scope

```sql
SELECT COUNT(*) as total_guids,
       SUM(CASE WHEN cnt > 1 THEN 1 ELSE 0 END) as duplicate_guids,
       MAX(cnt) as max_duplicates
FROM (
    SELECT external_id, COUNT(*) as cnt
    FROM xwalk_bridge WHERE id_type = 'CONTRACTOR_GUID'
    GROUP BY external_id
) sub;
-- total_guids: 14787 | duplicate_guids: 142 | max_duplicates: 2
```

142 GUIDs (~1%) have exactly 2 party records. All duplicates are pairs (max_duplicates = 2).

---

## Options

### Option A: Union contacts from all matching xwalk parties (service fix)
Change `FirstOrDefaultAsync` → load all matching xwalk rows, union contacts from all
parties, deduplicate. Correct even for the current data.

```csharp
var xwalks = await partyContext.XwalkBridges
    .Where(x => x.IdType == "CONTRACTOR_GUID" && x.ExternalId == guidStr)
    .ToListAsync(cancellationToken);

var partyIds = xwalks.Select(x => x.PartyId).ToList();

var contacts = await partyContext.Parties
    .Where(p => partyIds.Contains(p.Id) && p.PartyType == "PERSON")
    .SelectMany(p => p.Contacts)
    .Where(c => c.ContactType.StartsWith("PHONE"))
    .ToListAsync(cancellationToken);
```

Pros: Fixes 142 GUIDs immediately, no data change required.
Cons: Returns a union of two potentially divergent party records (noise risk).

### Option B: Data cleanup — deduplicate xwalk_bridge (data fix)
Identify the canonical party per GUID and remove the duplicate xwalk row. Requires
understanding which party is "right" (likely the newer one, or the one with more complete data).
Pros: Correct at the data layer; service stays simple.
Cons: Requires investigation per duplicate; risky without clear canonicalization rule.

### Option C: Add deterministic ORDER BY (partial fix)
Add `OrderBy(x => x.PartyId)` or similar to make the pick deterministic. Still picks
one party and misses the other's contacts.
Pros: Stops flapping.
Cons: Doesn't fix the missing data — just hides the non-determinism.

---

## Recommendation

**Short term:** Option A (service fix) — union contacts from all matching parties.
Gets Harold Harris and the other 141 affected GUIDs returning complete data immediately.

**Long term:** Option B (data cleanup) — investigate and close the duplicate xwalk
records as a separate data quality ticket.

---

## Affected Test

`Tests/APITest/Integration/GetContractorPhonesTests.cs`
Fixture: `Tests/APITest/Fixtures/Data/contractor-phones/04_work-only_contractor_-_harold_harris.json`
Report: `Tests/APITest/test-failures/phones/04_work-only_contractor_-_harold_harris_failure.md`
