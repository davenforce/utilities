# API Specifications

OpenAPI/Swagger specifications for the APIs being migrated.

## Available Specs

### ✅ Integrations API
- **File**: `integrations-api.json` (126 KB)
- **Source**: `/Users/johndavenport/Documents/github/integrations/swagger.json`
- **Generated**: Phoenix Swagger (Elixir)
- **Status**: Ready to use

### ✅ Webhooks API
- **File**: `webhooks-api.json` (5.9 KB)
- **Source**: `/Users/johndavenport/Documents/github/webhooks/swagger.json`
- **Generated**: Phoenix Swagger (Elixir)
- **Status**: Ready to use

### ⏸️ Contractors API
- **File**: Not yet generated
- **Source**: `/Users/johndavenport/Documents/github/api.contractors`
- **Status**: **BLOCKED** - Docker image builds successfully, but API requires:
  - **OAuth configuration** (fails at startup: "Unable to read configuration for oauth")
  - **MSSQL database** connection
  - See logs: `docker-compose --profile contractors up contractors-api`
- **Solutions**:
  1. **Add database containers** to `docker-compose.yml` (MSSQL, PostgreSQL)
  2. **Fetch from UAT** (requires VPN): `curl https://contractors-api.uat.oforce.com/swagger/v1/swagger.json`
  3. **Provide minimal config** via environment variables in docker-compose

### ⏸️ Settlements API
- **File**: Not yet generated
- **Source**: `/Users/johndavenport/Documents/github/api.settlements`
- **Generation Method**: Similar to Contractors (needs investigation)
- **Status**: **BLOCKED** - Build partially succeeds but fails on tests
  - Missing staticwebassets file
  - .NET Core 3.1 (out of support)
- **Alternative**: Runtime endpoint (URL unknown, check Startup.cs)

## How to Generate/Update Specs

### Elixir APIs (Integrations, Webhooks)
```bash
# In the repo directory:
mix phx.swagger.generate

# Or just copy the existing swagger.json:
cp swagger.json /path/to/api_factory/project/specs/
```

### .NET APIs (Contractors, Settlements)

**Option 1: Build & Extract** (currently broken)
```bash
cd src/Api.{Name}
dotnet build -c Release
dotnet swagger tofile --output swagger.json bin/Release/netcoreapp{version}/Api.{Name}.dll v1
```

**Option 2: Runtime Extraction** (requires running API)
```bash
# Start the API
cd src/Api.{Name}
dotnet run

# In another terminal:
curl http://localhost:5000/swagger/v1/swagger.json > contractors-api.json
```

**Option 3: From Running Environment** (UAT/QA)
```bash
# If APIs are deployed:
curl https://contractors-api.uat.oforce.com/swagger/v1/swagger.json > contractors-api.json
curl https://settlements-api.uat.oforce.com/swagger/v1/swagger.json > settlements-api.json
```

## Validation

Once all specs are collected, validate them:

```bash
# Install validator (if needed)
npm install -g @apidevtools/swagger-cli

# Validate
swagger-cli validate integrations-api.json
swagger-cli validate webhooks-api.json
swagger-cli validate contractors-api.json
swagger-cli validate settlements-api.json
```

## Next Steps

1. **Get .NET specs** - Try runtime extraction or fetch from UAT
2. **Validate all specs** - Ensure they're valid OpenAPI 2.0/3.0
3. **Cross-reference with usage logs** - Ensure logged endpoints match specs
4. **Generate type-safe clients** - Use specs to generate TypeScript/C#/Elixir clients

## Notes

- Integrations API is the largest (126 KB) - comprehensive spec
- Webhooks API is minimal (5.9 KB) - probably fewer endpoints
- .NET APIs have build issues due to outdated packages
  - Security vulnerabilities in ASP.NET Core 2.1/3.1
  - May need to address vulnerabilities or use runtime extraction
