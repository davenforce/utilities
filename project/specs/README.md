# API Specifications

OpenAPI/Swagger specifications for the APIs being migrated.

## Available Specs

All specs downloaded from README.io API documentation at https://api-guide.oforce.com/reference/introduction

### ✅ Contractors API
- **File**: `contractors-api.json` (16 KB)
- **Endpoints**: ContractorGuids, IcmUser, Contractors, MasterSub
- **Status**: Ready to use
- **Local Environment**: http://localhost:5001 (authentication issues - see LOCAL_DEVELOPMENT.md)

### ✅ Settlements API
- **File**: `settlements-api.json` (102 KB)
- **Endpoints**: Partners, Clients, Commissions, Contractors, Deductions, Disbursements, Settlements
- **Status**: Ready to use
- **Local Environment**: http://localhost:5002 ✅ WORKING (requires `OF_CONTRACTORS__URI` and `OF_SETTLEMENT__S3__BUCKET` env vars)

### ✅ Integrations API
- **File**: `integrations-api.json` (75 KB)
- **Status**: Ready to use
- **Local Environment**: http://localhost:4001 (not yet tested)

### ✅ Webhooks API
- **File**: `webhooks-api.json` (5.9 KB)
- **Status**: Ready to use
- **Local Environment**: http://localhost:4002 (not yet tested)

### ✅ Insurance API
- **File**: `insurance.json` (3.8 KB)
- **Status**: Ready to use

## Local Development Environment

See [LOCAL_DEVELOPMENT.md](../../LOCAL_DEVELOPMENT.md) for setup instructions.

**Quick Start:**
```bash
# Setup databases
./scripts/setup-databases.sh

# Start Settlements API (working)
docker-compose --profile settlements up -d

# Test it
curl -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJsb2NhbGRldiIsImNsaWVudF9pZCI6ImxvY2FsIiwic2NvcGUiOiJhcGkifQ.dummysignature" \
  "http://localhost:5002/swagger/Settlements%20API/swagger.json"
```

## Validation

Validate all specs:

```bash
# Install validator (if needed)
npm install -g @apidevtools/swagger-cli

# Validate each spec
for spec in project/specs/*.json; do
  echo "Validating $spec..."
  swagger-cli validate "$spec"
done
```

## Updating Specs

Specs can be downloaded from https://api-guide.oforce.com/reference/introduction or extracted from running APIs.

### From README.io API Guide
Navigate to each API section and download the OpenAPI spec.

### From Local Docker Environment
```bash
# Settlements API (working)
curl -H "Authorization: Bearer <token>" \
  "http://localhost:5002/swagger/Settlements%20API/swagger.json" \
  > settlements-api.json

# Other APIs require additional configuration (see LOCAL_DEVELOPMENT.md)
```

### From UAT/QA (requires VPN)
```bash
curl https://contractors-api.uat.oforce.com/swagger/v1/swagger.json > contractors-api.json
curl https://settlements-api.uat.oforce.com/swagger/v1/swagger.json > settlements-api.json
```

## Next Steps

1. ✅ **All specs collected**
2. **Validate all specs** - Ensure they're valid OpenAPI 3.0
3. **Cross-reference with usage logs** - Ensure logged endpoints match specs (see project/ENDPOINT_ANALYSIS.md)
4. **Generate type-safe clients** - Use specs to generate TypeScript/C#/Elixir clients for the unified API
5. **Test local environments** - Get all APIs running locally for integration testing

## Notes

- **Settlements API** has the most comprehensive spec (102 KB) and is fully working in Docker
- **Contractors API** spec exists but local environment has authentication issues
- **Insurance API** is the smallest (3.8 KB) - likely fewer endpoints or simpler schema
- All specs use OpenAPI 3.0 format
- Local Docker environment provides MSSQL, PostgreSQL, and EventStore for testing
