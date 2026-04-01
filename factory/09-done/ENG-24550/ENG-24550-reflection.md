# Reflection: ENG-24550 — GET /contractors/{contractor_id}/deposit-options

**Date**: 2026-03-31
**Duration**: ~1 day (research through QA)
**Result**: 49/49 integration tests passing, 55/55 QA tests passing

## What We Set Out To Do

Migrate the deposit-options endpoint from legacy `api.contractors` (UAT) to OMS (`OforceMacroServices`). This endpoint returns banking/payment method info for a contractor by GUID — routing numbers, account numbers, payment cards, held funds status.

Priority: #5 of 37 endpoints (Tier 1 Mission Critical, 39,113 req/month, 100% Client A).

## Key Challenges & Solutions

### 1. Banking data doesn't live in OMS

**Challenge**: Unlike contractors and phones (which migrated to OMS `party` schema), banking data has NO equivalent OMS table. The legacy SP `sp_ICM_GetContractorBankingInfoById` reads from Settlement `tbl_ICS` columns (`DIRECTDEPOSIT`, `ROUTINGNUM`, `ACCTNUM`, etc.).

**Solution**: OMS-first architecture with Settlement fallback:
- Identity/client/business info → OMS (`xwalk_bridge`, `party_relationship`, `party_attributes`)
- DD routing/account → OMS `party_direct_deposit_change` (latest PROCESSED record)
- DD fallback + payment card → Settlement `tbl_ICS` (no OMS equivalent for cards)
- Graceful degradation when OMS tables don't exist in all environments

**Learning**: Not all data is migrated to OMS. Document gaps in the `05-implementation/README.md` Known Migration Gaps table. Check OMS thoroughly before reaching into Settlement.

### 2. API returns snake_case JSON

**Challenge**: UAT `api.contractors` returns `snake_case` (`client_id`, `payment_option_name`). Using `CamelCase` for deserialization silently produces all-zero objects — no error, just empty data.

**Solution**: `JsonNamingPolicy.SnakeCaseLower` for deserialization in FixtureRecorder. OMS API already configured with `SnakeCaseLower` in `Program.cs`.

**Learning**: This bit us for hours. Documented in `03-recording/README.md` Learnings section.

### 3. Stored procedure logic replication

**Challenge**: The SP has complex CASE logic for held funds detection, payment card status, bank account type names. Initially tried calling the SP directly via raw SQL — failed because the SP doesn't exist in local QA databases.

**Solution**: Replicated SP logic in C# within `GetDepositOptionsService`. Key business rules:
- Held funds = sentinel routing `012345678` + account `0123456789` (independent of payment type)
- PaymentOption -1 only when DIRECTDEPOSIT=1 AND held funds
- `fn_MaskText` equivalent: show last 4 characters
- Bank account type lookup: dictionary mapping (0=None, 1=Personal Checking, etc.)

**Learning**: Replicate SP logic in C# rather than calling SPs. Makes unit testing possible (SQLite in-memory), removes external dependency, and works in all environments.

### 4. QA authentication

**Challenge**: No documented process for getting Cognito JWT tokens for curl-based QA. Previous tickets used either Cognito client_credentials (ENG-24310) or a DevAuthHandler bypass (ENG-24311) — neither documented as a reusable resource.

**Solution**: Created `factory/scripts/get-cognito-token.sh` that reads creds from `project/secrets/appsettings.Development.json`. Added `Cognito.ClientId`, `ClientSecret`, `TokenEndpoint`, `Scope` to the secrets file.

**Learning**: This should have existed from ticket 1. Created as a shared factory resource.

### 5. QASeeder didn't handle banking columns

**Challenge**: QASeeder only seeded basic tbl_ICS columns. Banking columns (DIRECTDEPOSIT, ROUTINGNUM, etc.) were left NULL, causing EF Core to throw on non-nullable int properties.

**Solution**: Updated QASeeder to:
- Read `BankingInfo` from deposit-options fixtures
- Update tbl_ICS with banking values
- Seed `tbl_CLIENTS` for client name lookup
- Seed `party_relationship` in OMS for client linkage
- Backfill NULLs on banking columns for non-deposit fixtures

## Process Improvements Made

| Improvement | Where |
|------------|-------|
| OMS-first data access directive | `05-implementation/README.md` |
| Known Migration Gaps table | `05-implementation/README.md` |
| snake_case API documentation | `03-recording/README.md` Learnings |
| Array endpoint comparison pattern | `04-testing/README.md` |
| x-api-key per fixture requirement | `04-testing/README.md` |
| Reusable Cognito token script | `factory/scripts/get-cognito-token.sh` |
| Cognito creds in shared secrets | `project/secrets/appsettings.Development.json` |
| QASeeder banking column support | `tools/QASeeder/Program.cs` |
| Failure report test output cleanup | Test classes pass file names only, not full JsonDocuments |

## What Worked Well

- **TDD flow**: 50 fixtures recorded → tests written → implementation → iterate until 49/49 pass. Test failures were clear and pointed directly at bugs.
- **Fixture comparison strategy**: Field-by-field comparison with clear mismatch messages made debugging fast.
- **MCP database tools**: Querying both OMS PostgreSQL and Settlement SQL Server during research/implementation was essential for understanding data flow.
- **Factory pipeline**: The staged approach (research → recording → testing → implementation → QA) caught issues early. The SP definition was found during research, saving time later.

## What Could Be Better

- **QA auth should be a day-1 resource**, not discovered per-ticket
- **QASeeder should auto-detect fixture types** and seed all relevant columns, not need manual updates per endpoint
- **LocalQA profile** was referenced in docs but never created — removed references, but a proper dev profile that bypasses JWT without backdoors would help
- **The factory server guards** should validate fixture `expectedResponse` structure (object vs array) earlier in the pipeline
