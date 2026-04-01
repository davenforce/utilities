# 06 - QA (Quality Assurance)

## Purpose
Autonomous curl-based testing to verify the endpoint works correctly in dev environment before reflection/done.

## ⚠️ CRITICAL REQUIREMENTS

1. **All recorded scenarios MUST pass** - Every fixture from 03-recording must work via curl
2. **Exploratory testing required** - QA agent must test beyond scenarios
3. **Fully autonomous** - QA agent executes without human intervention
4. **curl-based** - All tests use curl commands (no code changes)

## Local QA Setup

QA runs against a local seeded database, not UAT. **Fixtures must include `databaseState`** (see `03-recording/README.md`) or the seeder has nothing to seed.

```bash
# 1. Copy local dev secrets to API project
cp api_factory/project/secrets/appsettings.LocalDevelopment.json \
   OforceMacroServices/Servers/API/appsettings.Development.json

# 2. Seed local databases from fixture databaseState
cd OforceMacroServices/tools/QASeeder
dotnet run

# 3. Start API (Development mode bypasses JWT via AddAuthorization stub)
cd OforceMacroServices/Servers/API
dotnet run   # → http://localhost:5173

# 4. Run QA tests
cd api_factory/factory/06-qa/<ENG-XXXXX>
bash qa-tests.sh

# 5. Restore UAT connection strings when done
cp api_factory/project/secrets/appsettings.UAT.json \
   OforceMacroServices/Servers/API/appsettings.Development.json
```

## Process

### 1. Prepare Test Environment

**Set environment variables**:
```bash
export API_BASE_URL="https://api-dev.oforce.com"  # or localhost:5000
export API_KEY="<dev-api-key>"
export AUTH_TOKEN="<jwt-token>"  # If needed
```

**Verify endpoint is deployed**:
```bash
curl -I $API_BASE_URL/health_check
# Expected: 200 OK
```

### 2. Test All Recorded Scenarios

**For each fixture** in `Fixtures/generic/endpoint-name/*.json`:

```bash
# Example: GET /contractors/{contractor_id}
CONTRACTOR_ID="8890386a-c471-4359-4437-08dcc8ffcfff"  # From fixture

curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -w "\nHTTP Status: %{http_code}\n" \
  -s | jq .

# Verify:
# - HTTP 200 OK
# - Response matches fixture structure
# - All required fields present
# - Field values match expected (spot check)
```

**Success Criteria**:
- ✅ All fixtures return 200 OK
- ✅ Response structure matches recorded fixture
- ✅ snake_case field names (not PascalCase)
- ✅ No missing required fields
- ✅ Data types correct (GUIDs, dates, integers)

### 3. Exploratory Testing

**Beyond recorded scenarios**, test:

#### 3.1 Error Cases

**404 Not Found** - Invalid contractor ID:
```bash
curl -X GET "$API_BASE_URL/contractors/00000000-0000-0000-0000-000000000000" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -w "\nHTTP Status: %{http_code}\n"

# Expected: 404 Not Found
```

**400 Bad Request** - Empty GUID:
```bash
curl -X GET "$API_BASE_URL/contractors/00000000-0000-0000-0000-000000000000" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -w "\nHTTP Status: %{http_code}\n"

# Expected: 400 Bad Request (if endpoint validates empty GUID)
```

**401 Unauthorized** - No auth token:
```bash
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -w "\nHTTP Status: %{http_code}\n"

# Expected: 401 Unauthorized (if auth required)
```

#### 3.2 Edge Cases

**Query parameters** (if endpoint supports):
```bash
# Test with optional parameters
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID?icmClientId=1178" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq .

# Verify: Response includes client-specific data
```

**Different contractor statuses**:
```bash
# Active contractor
curl -X GET "$API_BASE_URL/contractors/$ACTIVE_CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq '.status'

# Expected: 1 (ACTIVE)

# Inactive contractor
curl -X GET "$API_BASE_URL/contractors/$INACTIVE_CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq '.status'

# Expected: 2 (INACTIVE)
```

#### 3.3 Performance Testing

**Response time check**:
```bash
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -w "\nTime: %{time_total}s\n" \
  -s -o /dev/null

# Expected: < 1 second
```

**Concurrent requests**:
```bash
# Test 10 concurrent requests
for i in {1..10}; do
  curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
    -H "Authorization: Bearer $AUTH_TOKEN" \
    -s -o /dev/null -w "%{http_code} " &
done
wait

# Expected: All return 200
```

#### 3.4 Data Validation

**GUID mapping** (xwalk_bridge verification):
```bash
# Verify OLD UAT GUID is returned (not NEW OMS GUID)
RESPONSE=$(curl -X GET "$API_BASE_URL/contractors/$OLD_UAT_GUID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq -r '.id')

echo "Requested: $OLD_UAT_GUID"
echo "Returned:  $RESPONSE"

# Expected: OLD_UAT_GUID == RESPONSE (exact match)
```

**Field completeness**:
```bash
# Check all required fields present
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq 'keys | length'

# Expected: ~40 fields (compare to fixture)
```

**Date format validation**:
```bash
# Verify ISO 8601 date format
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s | jq -r '.contracted_on'

# Expected: "2024-01-15T10:30:00Z" format
```

### 4. Cross-Environment Testing

**Compare UAT vs OMS Dev**:
```bash
# Query legacy UAT API
UAT_RESPONSE=$(curl -X GET "https://api-uat.oforce.com/contractors/$CONTRACTOR_ID" \
  -H "Authorization: Bearer $UAT_TOKEN" \
  -s)

# Query new OMS Dev API
OMS_RESPONSE=$(curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -s)

# Compare responses
diff <(echo "$UAT_RESPONSE" | jq -S .) <(echo "$OMS_RESPONSE" | jq -S .)

# Expected: Minimal diff (only expected differences like timestamps)
```

### 5. Authorization Testing (TODO)

**⚠️ BLOCKED**: Authorization patterns not yet implemented
- Need to implement `RequireSettlementClientId()` equivalent
- OpenFGA/ReBAC integration pending
- For now, test with `[AllowAnonymous]` endpoints only

**Placeholder tests** (execute when auth implemented):
```bash
# Test with different client IDs
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID?icmClientId=1178" \
  -H "Authorization: Bearer $CLIENT_A_TOKEN" \
  -s | jq '.of_id'

# Expected: Client A can only see their contractors

# Test access denial
curl -X GET "$API_BASE_URL/contractors/$CONTRACTOR_ID?icmClientId=9999" \
  -H "Authorization: Bearer $CLIENT_A_TOKEN" \
  -w "\nHTTP Status: %{http_code}\n"

# Expected: 403 Forbidden (client doesn't have access)
```

## QA Agent Instructions

### Autonomous Execution

The QA agent should:

1. **Load scenarios** from `03-recording/ENG-XXXXX/scenarios.json`
2. **Execute curl commands** for each scenario
3. **Validate responses** against fixtures
4. **Run exploratory tests** (error cases, edge cases, performance)
5. **Report results** in `qa-results.md`

### QA Results Template

Create `06-qa/ENG-XXXXX/qa-results.md`:

```markdown
# QA Results: ENG-XXXXX

**Date**: 2026-03-19
**Environment**: Dev
**Endpoint**: GET /contractors/{contractor_id}

## Recorded Scenarios

| Fixture | Status | HTTP Code | Notes |
|---------|--------|-----------|-------|
| 01_alex_hutchinson.json | ✅ PASS | 200 | All fields present |
| 02_lorena_hernandez.json | ✅ PASS | 200 | All fields present |
| 03_tyreese_lofton.json | ✅ PASS | 200 | All fields present |

**Summary**: 3/3 scenarios passed (100%)

## Exploratory Tests

### Error Cases
- ✅ 404 for invalid GUID
- ✅ 400 for empty GUID
- ⚠️ 401 for missing auth (SKIPPED - auth not implemented)

### Edge Cases
- ✅ Query parameters work (icmClientId)
- ✅ Different contractor statuses (ACTIVE, INACTIVE)
- ✅ GUID mapping verified (OLD GUID returned)

### Performance
- ✅ Response time: avg 250ms, max 450ms
- ✅ Concurrent requests: 10/10 successful

### Cross-Environment
- ✅ UAT vs OMS diff acceptable (only timestamp differences)

## Issues Found

None

## Authorization Status

⚠️ **BLOCKED**: Authorization not yet implemented
- `RequireSettlementClientId()` pattern needs migration
- OpenFGA/ReBAC integration pending
- Create follow-up ticket: ENG-XXXXX

## Recommendation

✅ **PASS** - Ready for reflection phase

All scenarios pass, exploratory testing successful, no blocking issues.
Authorization to be implemented in follow-up ticket.
```

## OMS Skills Available

| Skill | Use for |
|-------|---------|
| `run-code-review` | Pre-PR code review against OMS standards — run before completing QA |
| `validate-review-readiness` | Verifies implementation artifacts, branch, and tests are review-ready |
| `validate-pr-readiness` | Checks review completion, branch base, and required artifacts before PR |
| `run-complete-work-workflow` | Opens PR to main, transitions Jira to Code Review |

## Definition of Done

- ✅ All recorded scenarios pass (100%)
- ✅ Exploratory tests executed
- ✅ Error cases validated
- ✅ Performance acceptable (< 1s response time)
- ✅ Cross-environment comparison done
- ✅ QA results documented
- ✅ No blocking issues found
- ⚠️ Authorization tested (or documented as follow-up)

## Next Step

Move to `07-code-review/` for independent code review against OMS standards.
