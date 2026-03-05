# API Factory Scripts

Utility scripts for API migration project.

## extract-swagger-specs.sh

Builds APIs in Docker containers and extracts their Swagger/OpenAPI specifications.

### Why Docker?

The .NET APIs (contractors, settlements) have build issues on modern SDKs due to:
- Old package versions (.NET Core 2.1, 3.1)
- Security vulnerabilities in dependencies
- SDK version mismatches

Docker isolates the build environment using the exact SDK versions the apps were designed for.

### Usage

```bash
# Extract all specs
./scripts/extract-swagger-specs.sh all

# Extract specific API
./scripts/extract-swagger-specs.sh contractors
./scripts/extract-swagger-specs.sh settlements
./scripts/extract-swagger-specs.sh integrations
./scripts/extract-swagger-specs.sh webhooks
```

### What It Does

1. Starts the specified API(s) in Docker containers
2. Waits for API to be ready (health check on swagger endpoint)
3. Downloads swagger.json from running container
4. Validates JSON format
5. Saves to `project/specs/`
6. Stops containers (unless extracting all)

### Requirements

- Docker & Docker Compose installed
- Source repositories at `../api.contractors`, `../api.settlements`, etc.
- Ports available: 5001 (contractors), 5002 (settlements), 4001 (integrations), 4002 (webhooks)

### Troubleshooting

**Port already in use:**
```bash
# Find and kill process using port 5001
lsof -ti:5001 | xargs kill -9

# Or change ports in docker-compose.yml
```

**Container fails to start:**
```bash
# Check logs
docker-compose --profile contractors logs contractors-api

# Rebuild container
docker-compose --profile contractors build --no-cache contractors-api
```

**API not responding:**
- Check if API needs database connection
- Verify environment variables are set
- May need to add database containers to docker-compose.yml

### Output

Specs saved to: `project/specs/`
- `contractors-api.json`
- `settlements-api.json`
- `integrations-api-runtime.json`
- `webhooks-api-runtime.json`

### Notes

- Elixir APIs (integrations, webhooks) already have pre-generated specs
- Runtime extraction ensures specs match actual running code
- Docker builds may take several minutes on first run
- Specs are validated as JSON but not validated against OpenAPI schema
