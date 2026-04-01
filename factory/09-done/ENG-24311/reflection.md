# Reflection: ENG-24311 — GET /contractors/{contractor_id}/phones

**Date**: 2026-03-30
**Endpoint**: `GET /contractors/{contractor_id}/phones`
**Traffic**: 825K req/month (Diakon 50%, OnWay 93% of their respective traffic)

---

## What We Set Out To Do

Migrate `GET /contractors/{id}/phones` from legacy `api.contractors` (ICM-backed) to OMS. Phone data lives in `party_contact` with `PHONE_*` contact types. The response shape is a flat array of `{type, number, extension}`.

---

## What Actually Happened

### The `x-api-key` Problem

The most expensive discovery: `api.contractors` filters contractors by client via `x-api-key` (a `tbl_clients.client_guid`). A global key only works if the contractor belongs to that client — everyone else returns 404. We initially recorded fixtures with a single Yzer key and got 404s for ~80% of contractors.

**Fix**: Per-scenario `headers` in `contractor-phones.json`. Every scenario now carries the correct `x-api-key` for its contractor's client, queried from Settlement `tbl_clients`. Documented the Settlement query in the FixtureRecorder README.

**Lesson**: For any endpoint that filters by client, per-scenario headers are mandatory from the start. The global `API_KEY` fallback is only useful when all scenarios belong to the same client.

### Old Fixtures Had to Be Deleted

After adding per-scenario header support, old fixtures (recorded without `x-api-key`) were still sitting in `Fixtures/Data/contractor-phones/`. They caused all integration tests to 404. We deleted all 50 and re-recorded from scratch rather than trying to patch individual fixtures.

**Lesson**: When fixture infrastructure changes in a breaking way, full delete + re-record is faster and cleaner than incremental repair. Don't try to fix what was recorded with wrong assumptions.

### 6 Migration Gaps — Skip, Don't Fight

6 contractors had genuine ICM/OMS divergence: same phone number, different type (ICM=Business, OMS=Home), or phone values that drifted post-migration. Rather than forcing these through or deleting the scenarios, we marked them `skip: true` with documented `skipReason`.

**Lesson**: Migration gaps are a fact of life. The right call is to document them in `skipReason` and move on — not to adjust comparison logic to paper over real divergence.

### 14 Behavioral Unit Tests → Fixture-Driven

The phones unit tests started as 14 hand-crafted behavioral tests (seed specific data, assert specific output). These were replaced with fixture-driven tests following the same pattern as `GetContractorUnitTests.cs`: load fixture `databaseState` → seed SQLite → call service → compare via `PhoneComparisonStrategy`.

**Lesson**: Behavioral unit tests aren't wrong, but they test the implementation you imagine rather than the data you actually have in production. Fixture-driven tests ground assertions in real UAT behavior. Once the fixture pattern is established, it's strictly better — same coverage, real data, no hand-crafting.

### DevAuthHandler Was Never Needed

A `LocalQA` environment with a `DevAuthHandler` auth bypass was added early to make local running easier. By the time QA was done, it was clear this was unnecessary: `WebApplicationFactory` integration tests handle auth via `RequireAssertion(_ => true)`, and for manual local testing a real Cognito token is the right credential. The entire `LocalQA` environment, `DevAuthHandler.cs`, `appsettings.LocalQA.json`, and the `isLocalQA` branch in `Program.cs` were removed.

**Lesson**: Auth bypasses in source code are a security smell even when guarded by environment name. Don't add them speculatively. The test framework already provides the right escape hatch.

### Test Verbosity

Two noise sources cleaned up during reflection:
1. `Console.WriteLine` success lines ("✅ All fields match") in unit tests — removed entirely. Pass is the default; no need to announce it.
2. Extra-phones superset info — moved from console to `test-warnings/phones/*.md` files, written only when OMS returns phones beyond legacy.

**Lesson**: Test output should be signal, not confirmation. Successes are silent. Informational divergence goes to a file, not stdout.

---

## Numbers

| Metric | Value |
|--------|-------|
| Scenarios recorded | 44 (of 50 — 6 migration gaps skipped) |
| Unit tests | 44 (fixture-driven) |
| Integration tests | 44 (fixture-driven) |
| QA manual tests | 14 (all pass) |
| Migration gap scenarios | 6 (documented skip) |
| Lines of dead code removed | ~60 (DevAuthHandler + LocalQA branches) |

---

## Process Improvements for Next Endpoint

1. **Query `client_guid` before recording**, not after. Any multi-client endpoint needs per-scenario `x-api-key` from day one.
2. **Full delete + re-record** is the right response to fixture infrastructure changes. Don't patch old fixtures.
3. **Start with fixture-driven unit tests**, not behavioral. The `GetContractorUnitTests.cs` pattern should be the default for every new endpoint.
4. **No auth bypass in source**. `WebApplicationFactory` handles test auth. Real token for manual testing.
5. **Suppress success console output** in tests from the start. Only write to disk for non-failure signal (warnings).

---

## What's Left

- Re-record the 6 skipped scenarios as UAT migration progresses and ICM/OMS data converges.
- QA results reference the now-removed `DevAuthHandler` — that document is historically accurate but the infrastructure no longer exists.
