# Scripts

Automation scripts for the API Factory project.

## Available Scripts

### 🎥 [record-from-local-uat.sh](./record-from-local-uat.sh)
Records fixtures from UAT Contractors API:
- Calls UAT API endpoints with test scenarios
- Saves HTTP request/response pairs as JSON fixtures
- Organizes by client and endpoint
- Used for fixture-driven TDD approach

**Usage:**
```bash
./scripts/record-from-local-uat.sh
```

**Requirements:**
- UAT API credentials configured in `.env.local`
- VPN connection to UAT environment
- FixtureRecorder tool built (`dotnet build tools/FixtureRecorder`)

**Output:** Fixtures saved to `fixtures/recorded/`

---

### 📄 [extract-swagger-specs.sh](./extract-swagger-specs.sh)
Extracts OpenAPI specifications from APIs running in Docker:

**Usage:**
```bash
# Extract all specs
./scripts/extract-swagger-specs.sh all

# Extract specific API
./scripts/extract-swagger-specs.sh contractors
./scripts/extract-swagger-specs.sh settlements
./scripts/extract-swagger-specs.sh integrations
./scripts/extract-swagger-specs.sh webhooks
```

**What it does:**
1. Starts APIs in Docker containers
2. Waits for API health checks
3. Downloads swagger.json from running containers
4. Saves to `project/specs/`

**Requirements:**
- Docker & Docker Compose
- Source repos at `../api.contractors`, etc.
- Available ports: 5001, 5002, 4001, 4002

**Output:** Specs saved to `project/specs/`

---

### 📄 [extract-swagger-from-dll.sh](./extract-swagger-from-dll.sh)
Alternative method: extracts OpenAPI specs from compiled DLLs (if runtime extraction fails).

---

### 🗄️ [setup-databases.sh](./setup-databases.sh)
Database setup and migration scripts.

---

## Script Organization

- **Recording & Testing:** Fixture capture, test data generation
- **API Documentation:** OpenAPI spec extraction
- **Infrastructure:** Database setup, environment configuration

---

## Related Documentation

- **Development Setup:** [docs/LOCAL_DEVELOPMENT.md](../docs/LOCAL_DEVELOPMENT.md)
- **Recording Infrastructure:** [project/knowledge/RECORDING_INFRASTRUCTURE_STATUS.md](../project/knowledge/RECORDING_INFRASTRUCTURE_STATUS.md)
- **UAT Recording Plan:** [project/planning/UAT_FIXTURE_RECORDING_PLAN.md](../project/planning/UAT_FIXTURE_RECORDING_PLAN.md)

---

Last Updated: 2026-03-11
