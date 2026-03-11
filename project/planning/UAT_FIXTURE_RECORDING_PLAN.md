# UAT Fixture Recording & Parameterized Testing Plan

**Created:** 2026-03-09
**Status:** Planning → Implementation
**Target Client:** Yzer 3PL LLC (Client ID: 1178)

---

## Objective

Build infrastructure to:

1. **Record** real API calls from UAT Contractors API
2. **Store** them as parameterized test fixtures
3. **Replay** them as unit/integration tests in API Factory
4. **Run** all 100+ fixtures or randomly select N fixtures for testing

---

## Architecture Decision

### Recording Approach: **External Test Harness in api_factory**

**Why external harness:**

- ✅ Clean separation from production code
- ✅ Can record from UAT without modifying api.contractors
- ✅ Easy to run ad-hoc without deploying
- ✅ Same repo as API Factory (consumer of fixtures)
- ✅ Can evolve independently

**Why NOT inside api.contractors:**

- ❌ Would require deploying recording code to UAT
- ❌ Couples test infrastructure to legacy API
- ❌ Harder to extract fixtures for new API

**Why NOT proxy-based:**

- ❌ No access to install proxy in UAT network
- ❌ Complex setup (nginx/envoy configuration)
- ❌ Requires infrastructure changes

---

## Fixture Format Design

### Directory Structure

```
api_factory/
  fixtures/
    recorded/
      yzer/                          # Client-specific fixtures
        contractors/
          get_by_id/
            01_active_contractor.json
            02_inactive_contractor.json
            03_with_enrollment_filter.json
            04_not_found.json
          get_phones/
            01_single_phone.json
            02_multiple_phones.json
            03_with_extension.json
            04_no_phones.json
          get_list/
            01_default_pagination.json
            02_with_date_filter.json
            03_with_icm_client_filter.json
        integrations/
          get_documents/
            01_single_document.json
    templates/                       # Template fixtures for test generation
    generated/                       # Auto-generated test fixtures
```

### Fixture File Format (JSON)

```json
{
  "metadata": {
    "fixture_id": "yzer_contractors_get_by_id_01",
    "scenario": "Get active contractor by ID with enrollment filter",
    "client_name": "Yzer 3PL LLC",
    "client_id": 1178,
    "recorded_at": "2026-03-09T12:34:56Z",
    "recorded_by": "john.davenport",
    "uat_api_version": "v1",
    "tags": ["contractors", "get", "active", "enrollment_filter"],
    "priority": "high",
    "expected_frequency": "824K/month"
  },
  "request": {
    "method": "GET",
    "path": "/contractors/{contractor_id}",
    "path_params": {
      "contractor_id": "8890386A-C471-4359-4437-08DCC8FFCFFF"
    },
    "query_params": {
      "enrollment_id": "12345",
      "icmClientId": 1178
    },
    "headers": {
      "Authorization": "Bearer <REDACTED>",
      "Content-Type": "application/json",
      "User-Agent": "ApiFactory-Recorder/1.0"
    },
    "body": null
  },
  "response": {
    "status": 200,
    "headers": {
      "Content-Type": "application/json",
      "X-Request-Id": "abc-123-def"
    },
    "body": {
      "contractor_id": "8890386A-C471-4359-4437-08DCC8FFCFFF",
      "legal_name": "Alex Hutchinson",
      "status": "Active",
      "contracted_date": "2024-09-11",
      "email": "a.hutchinson1980@hotmail.com",
      "phone": "9736686315"
    },
    "body_hash": "sha256:abc123...",
    "size_bytes": 1234
  },
  "expectations": {
    "response_time_ms": 150,
    "response_time_p95_ms": 200,
    "exact_match": false,
    "field_assertions": [
      {
        "path": "$.contractor_id",
        "type": "string",
        "format": "uuid",
        "required": true
      },
      {
        "path": "$.legal_name",
        "type": "string",
        "required": true
      }
    ]
  },
  "database_context": {
    "queries_executed": 3,
    "tables_accessed": ["contractors", "icm_users", "contractor_phones"],
    "query_time_ms": 45
  },
  "oms_mapping": {
    "target_graphql_query": "GetPartyById",
    "target_database": "oms_core",
    "target_tables": ["party", "party_contact", "xwalk_bridge"]
  }
}
```

---

## Implementation Plan

### Phase 1: Recording Harness (Week 1, Day 1-2)

**Location:** `api_factory/tools/fixture_recorder/`

**Components:**

1. **`uat_client.py`** - UAT API client
   - Configures UAT base URL, auth tokens
   - Makes HTTP requests to UAT Contractors API
   - Handles authentication (OAuth token refresh)

2. **`recorder.py`** - Recording engine
   - Wraps uat_client with recording logic
   - Captures request/response pairs
   - Extracts metadata (timestamp, client_id, etc.)
   - Sanitizes sensitive data (tokens, PII)
   - Writes fixtures to disk

3. **`sanitizer.py`** - PII/secret sanitization
   - Redacts OAuth tokens
   - Masks SSN, DOB (if present in response)
   - Replaces real emails with patterns (keeps domain)

4. **`scenarios.yaml`** - Test scenario definitions
   - Lists scenarios to record
   - Maps to contractor samples from OMS Dev
   - Defines query parameter combinations

**Directory Structure:**

```
api_factory/
  tools/
    fixture_recorder/
      __init__.py
      uat_client.py           # UAT API HTTP client
      recorder.py             # Recording orchestrator
      sanitizer.py            # PII/secret redaction
      scenarios.yaml          # Test scenarios to record
      config.yaml             # UAT credentials, endpoints
      requirements.txt        # requests, pyyaml, pytest
      README.md               # Usage instructions
```

### Phase 2: Fixture Validation (Week 1, Day 3)

**Components:**

1. **`validator.py`** - Fixture schema validator
   - Validates fixture JSON schema
   - Checks required fields present
   - Ensures body_hash matches body content
   - Validates field assertions

2. **`fixtures/schema.json`** - JSON Schema for fixtures
   - Defines fixture structure
   - Used by validator

### Phase 3: Parameterized Test Framework (Week 1, Day 4-5)

**Location:** `api_factory/tests/integration/`

**Components:**

1. **`conftest.py`** - Pytest fixtures
   - Loads all recorded fixtures
   - Provides fixture selector (all, random, by-tag)
   - Sets up API Factory test client

2. **`test_contractors_parameterized.py`** - Parameterized tests
   - Uses `@pytest.mark.parametrize` to load fixtures
   - Runs each fixture as a test case
   - Compares API Factory response vs UAT fixture

3. **`fixture_loader.py`** - Fixture loading utilities
   - Discovers fixtures in directory tree
   - Filters by tags, priority, client
   - Supports random sampling

4. **`response_comparator.py`** - Response comparison logic
   - Handles exact match vs fuzzy match
   - Validates field assertions
   - Reports diffs

**Test Structure:**

```python
# test_contractors_parameterized.py

import pytest
from fixture_loader import load_fixtures

@pytest.mark.parametrize("fixture", load_fixtures("contractors/get_by_id"))
def test_get_contractor_by_id(api_client, fixture):
    """Test GET /contractors/{id} against UAT fixture."""
    response = api_client.get(
        fixture.request.path.format(**fixture.request.path_params),
        params=fixture.request.query_params,
        headers=fixture.request.headers
    )

    assert response.status_code == fixture.response.status
    assert_response_matches(response.json(), fixture)

@pytest.mark.parametrize("fixture", load_fixtures("contractors/get_phones"))
def test_get_contractor_phones(api_client, fixture):
    """Test GET /contractors/{id}/phones against UAT fixture."""
    response = api_client.get(
        fixture.request.path.format(**fixture.request.path_params),
        params=fixture.request.query_params,
        headers=fixture.request.headers
    )

    assert response.status_code == fixture.response.status
    assert_response_matches(response.json(), fixture)
```

**Run Modes:**

```bash
# Run all fixtures
pytest tests/integration/test_contractors_parameterized.py

# Run random sample of 10 fixtures
pytest tests/integration/test_contractors_parameterized.py --random-fixtures=10

# Run only high-priority fixtures
pytest tests/integration/test_contractors_parameterized.py -m priority_high

# Run only /phones fixtures
pytest tests/integration/test_contractors_parameterized.py -k "phones"

# Run fixtures for specific client
pytest tests/integration/test_contractors_parameterized.py --client=yzer
```

---

## Recording Workflow

### Step 1: Configure UAT Access

Create `tools/fixture_recorder/config.yaml`:

```yaml
uat:
  base_url: "https://contractors-api.uat.oforce.com"
  auth:
    token_url: "https://auth.uat.oforce.com/oauth/token"
    client_id: "${UAT_CLIENT_ID}"
    client_secret: "${UAT_CLIENT_SECRET}"

clients:
  yzer:
    client_id: 1178
    name: "Yzer 3PL LLC"
    sample_contractors:
      - contractor_guid: "8890386A-C471-4359-4437-08DCC8FFCFFF" # Alex Hutchinson
        ic_id: 846147
        status: active
        has_phones: true
        has_address: true
      - contractor_guid: "6338C31D-F0BE-406A-C4BB-08DC8F85A810" # LORENA HERNANDEZ
        ic_id: 817564
        status: inactive
        has_phones: true
        has_address: true

output:
  base_dir: "../../fixtures/recorded"
  sanitize_pii: true
  pretty_print: true
```

### Step 2: Define Scenarios

Create `tools/fixture_recorder/scenarios.yaml`:

```yaml
scenarios:
  - scenario_id: "yzer_contractors_phones_01"
    name: "Get phones for active contractor with mobile and home"
    endpoint: "/contractors/{contractor_id}/phones"
    client: yzer
    contractor_guid: "8890386A-C471-4359-4437-08DCC8FFCFFF"
    query_params: {}
    expected_status: 200
    tags: ["phones", "active", "multiple_phones"]
    priority: high

  - scenario_id: "yzer_contractors_phones_02"
    name: "Get phones for inactive contractor"
    endpoint: "/contractors/{contractor_id}/phones"
    client: yzer
    contractor_guid: "6338C31D-F0BE-406A-C4BB-08DC8F85A810"
    query_params: {}
    expected_status: 200
    tags: ["phones", "inactive"]
    priority: medium

  - scenario_id: "yzer_contractors_phones_03"
    name: "Get phones with invalid contractor_guid"
    endpoint: "/contractors/{contractor_id}/phones"
    client: yzer
    contractor_guid: "00000000-0000-0000-0000-000000000000"
    query_params: {}
    expected_status: 404
    tags: ["phones", "error", "not_found"]
    priority: high
```

### Step 3: Record Fixtures

```bash
cd api_factory/tools/fixture_recorder

# Record all scenarios
python recorder.py --all

# Record specific scenario
python recorder.py --scenario yzer_contractors_phones_01

# Record all scenarios for specific endpoint
python recorder.py --endpoint /contractors/{id}/phones

# Dry run (don't save)
python recorder.py --all --dry-run
```

### Step 4: Validate Fixtures

```bash
# Validate all recorded fixtures
python validator.py --all

# Validate specific fixture
python validator.py fixtures/recorded/yzer/contractors/get_phones/01_single_phone.json
```

### Step 5: Run Tests

```bash
cd api_factory

# Run all parameterized tests
pytest tests/integration/test_contractors_parameterized.py -v

# Run with coverage
pytest tests/integration/test_contractors_parameterized.py --cov=src --cov-report=html
```

---

## Fixture Lifecycle

```
┌─────────────────────────────────────────────────────────────┐
│                   1. RECORD PHASE                           │
│  ┌──────────────┐      ┌──────────────┐     ┌────────────┐ │
│  │ scenarios.yml│─────▶│  recorder.py │────▶│ fixtures/  │ │
│  │              │      │              │     │ recorded/  │ │
│  │ (test cases) │      │ (calls UAT)  │     │ (JSON)     │ │
│  └──────────────┘      └──────────────┘     └────────────┘ │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                  2. VALIDATE PHASE                          │
│  ┌──────────────┐      ┌──────────────┐     ┌────────────┐ │
│  │ fixtures/    │─────▶│ validator.py │────▶│ ✅ VALID   │ │
│  │ recorded/    │      │              │     │ ❌ INVALID │ │
│  └──────────────┘      └──────────────┘     └────────────┘ │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                   3. TEST PHASE                             │
│  ┌──────────────┐      ┌──────────────┐     ┌────────────┐ │
│  │ fixtures/    │─────▶│ pytest       │────▶│ API Factory│ │
│  │ recorded/    │      │ parameterized│     │ (GraphQL)  │ │
│  └──────────────┘      └──────────────┘     └────────────┘ │
│                              │                      │        │
│                              ▼                      ▼        │
│                        ┌──────────────────────────────┐     │
│                        │   comparator.py             │     │
│                        │   (assert responses match)   │     │
│                        └──────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

---

## Sample Contractor Data for Recording

From `project/OMS_DEV_MIGRATION_STATUS.md`, use these Yzer contractors:

| Contractor             | Contractor GUID                        | IC ID  | Status   | Use Case                    |
| ---------------------- | -------------------------------------- | ------ | -------- | --------------------------- |
| Alex Hutchinson        | `8890386A-C471-4359-4437-08DCC8FFCFFF` | 846147 | ACTIVE   | Happy path, multiple phones |
| LORENA HERNANDEZ REYES | `6338C31D-F0BE-406A-C4BB-08DC8F85A810` | 817564 | INACTIVE | Inactive contractor         |
| Tyreese Lofton         | `2F47B3D4-D9D7-467A-012C-08DC01AB57B8` | 745471 | INACTIVE | Edge cases                  |

Record 20-30 fixtures per endpoint initially, then expand to 100+ as we discover edge cases.

---

## Parameterized Testing Strategy

### Fixture Selection Strategies

1. **Run All** - Complete regression

   ```bash
   pytest tests/integration/ --all-fixtures
   ```

2. **Random Sampling** - Quick smoke test

   ```bash
   pytest tests/integration/ --random-fixtures=10
   ```

3. **Tag-Based** - Focus on specific scenarios

   ```bash
   pytest tests/integration/ -m "priority_high"
   pytest tests/integration/ -m "phones"
   pytest tests/integration/ -m "error_cases"
   ```

4. **Client-Based** - Test specific client

   ```bash
   pytest tests/integration/ --client=yzer
   ```

5. **Endpoint-Based** - Test specific endpoint
   ```bash
   pytest tests/integration/ -k "phones"
   ```

### Pytest Configuration

Create `pytest.ini`:

```ini
[pytest]
testpaths = tests/integration
python_files = test_*.py
python_classes = Test*
python_functions = test_*

markers =
    priority_high: High priority test cases
    priority_medium: Medium priority test cases
    priority_low: Low priority test cases
    phones: Phone endpoint tests
    contractors: Contractor endpoint tests
    error_cases: Error response tests
    active: Active contractor tests
    inactive: Inactive contractor tests

addopts =
    -v
    --tb=short
    --strict-markers
    --random-order-bucket=global
```

---

## CI/CD Integration

### GitHub Actions Workflow

```yaml
name: UAT Fixture Tests

on:
  pull_request:
  push:
    branches: [main, develop]

jobs:
  test-fixtures:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Set up Python
        uses: actions/setup-python@v2
        with:
          python-version: "3.11"

      - name: Install dependencies
        run: |
          pip install -r requirements.txt
          pip install pytest pytest-xdist

      - name: Run all fixture tests
        run: pytest tests/integration/ --all-fixtures -n auto

      - name: Run random sample (fast check)
        run: pytest tests/integration/ --random-fixtures=20
```

---

## Success Criteria

### Phase 1 Complete When:

- ✅ Can record fixtures from UAT Contractors API
- ✅ Fixtures saved in correct directory structure
- ✅ PII/secrets sanitized
- ✅ Recorded 5+ fixtures for `/contractors/{id}/phones`

### Phase 2 Complete When:

- ✅ All recorded fixtures pass validation
- ✅ JSON schema enforced
- ✅ Body hashes verified

### Phase 3 Complete When:

- ✅ Parameterized tests run all fixtures
- ✅ Can run random sample of N fixtures
- ✅ Can filter by tags, priority, client
- ✅ Response comparison reports detailed diffs
- ✅ Tests pass against API Factory implementation

---

## Timeline

| Phase                        | Duration   | Deliverable                             |
| ---------------------------- | ---------- | --------------------------------------- |
| Phase 1: Recording Harness   | 2 days     | Working recorder, 5+ fixtures captured  |
| Phase 2: Validation          | 1 day      | Validator working, schema enforced      |
| Phase 3: Parameterized Tests | 2 days     | Tests running, comparison logic working |
| **Total**                    | **5 days** | **Complete UAT fixture infrastructure** |

---

## Next Steps

1. **Immediate:** Set up `tools/fixture_recorder/` directory structure
2. **Day 1:** Implement `uat_client.py` and `recorder.py`
3. **Day 1:** Define initial scenarios in `scenarios.yaml`
4. **Day 2:** Record first 5 fixtures for `/phones` endpoint
5. **Day 2:** Implement `sanitizer.py` and validate output
6. **Day 3:** Build `validator.py` and `schema.json`
7. **Day 4:** Create parameterized test framework
8. **Day 5:** Run tests, refine comparison logic

---

## Related Documents

- `project/MIGRATION_STRATEGY.md` - Phase 1.2: UAT Fixture Capture
- `project/OMS_DEV_MIGRATION_STATUS.md` - Sample contractors for recording
- `project/feasibility_analysis/contractor_phones_endpoint.md` - /phones endpoint design
