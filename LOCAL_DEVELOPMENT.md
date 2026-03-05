# Local Development Environment

Complete local setup for testing APIs with databases.

## Quick Start

```bash
# 1. Setup databases
./scripts/setup-databases.sh

# 2. Start contractors API
docker-compose --profile contractors up -d

# 3. Test it
curl http://localhost:5001/swagger/v1/swagger.json

# 4. Extract swagger spec
./scripts/extract-swagger-specs.sh contractors
```

## Architecture

```
┌─────────────────────────────────────────────┐
│           API Factory Network               │
├─────────────────────────────────────────────┤
│                                             │
│  ┌─────────────┐      ┌──────────────┐    │
│  │ Contractors │─────▶│    MSSQL     │    │
│  │     API     │      │  contractors │    │
│  │   :5001     │      │     _dev     │    │
│  └─────────────┘      └──────────────┘    │
│                                             │
│  ┌─────────────┐      ┌──────────────┐    │
│  │ Settlements │─────▶│  PostgreSQL  │    │
│  │     API     │      │  settlements │    │
│  │   :5002     │─────▶│     _dev     │    │
│  └─────────────┘      └──────────────┘    │
│         │                                   │
│         └─────────────▶┌──────────────┐    │
│                        │    MSSQL     │    │
│                        │  settlements │    │
│                        │     _dev     │    │
│                        └──────────────┘    │
│                                             │
│  ┌─────────────┐      ┌──────────────┐    │
│  │Integrations │─────▶│  PostgreSQL  │    │
│  │     API     │      │ integrations │    │
│  │   :4001     │      │     _dev     │    │
│  └─────────────┘      └──────────────┘    │
│         │                                   │
│         └─────────────▶┌──────────────┐    │
│                        │  EventStore  │    │
│                        │   :2113      │    │
│                        └──────────────┘    │
│                                             │
│  ┌─────────────┐      ┌──────────────┐    │
│  │  Webhooks   │─────▶│  PostgreSQL  │    │
│  │     API     │      │   webhooks   │    │
│  │   :4002     │      │     _dev     │    │
│  └─────────────┘      └──────────────┘    │
│                                             │
└─────────────────────────────────────────────┘
```

## Database Setup

### Automatic Setup (Recommended)

```bash
./scripts/setup-databases.sh
```

This creates:
- `contractors_dev` (MSSQL)
- `settlements_dev` (MSSQL + PostgreSQL)
- `integrations_dev` (PostgreSQL)
- `webhooks_dev` (PostgreSQL)

### Manual Setup

```bash
# Start databases
docker-compose up -d mssql postgres

# Create databases
docker-compose exec mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "DevPassword123!" -Q "CREATE DATABASE contractors_dev"
docker-compose exec postgres psql -U postgres -c "CREATE DATABASE integrations_dev"
```

## Starting APIs

### Individual APIs

```bash
# Contractors API
docker-compose --profile contractors up -d
curl http://localhost:5001/swagger

# Settlements API
docker-compose --profile settlements up -d
curl http://localhost:5002/swagger

# Integrations API (requires EventStore)
docker-compose --profile integrations up -d
curl http://localhost:4001/api/swagger

# Webhooks API
docker-compose --profile webhooks up -d
curl http://localhost:4002/api/swagger
```

### All APIs

```bash
docker-compose --profile all up -d
```

### Logs

```bash
# Follow logs
docker-compose --profile contractors logs -f contractors-api

# Check specific container
docker-compose logs settlements-api
```

## Database Access

### Adminer (Web UI)

```bash
docker-compose --profile tools up -d adminer
open http://localhost:8080
```

**Login:**
- Server: `mssql` or `postgres`
- Username: `sa` (MSSQL) or `postgres` (PostgreSQL)
- Password: `DevPassword123!`

### Command Line

**MSSQL:**
```bash
docker-compose exec mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "DevPassword123!"
> USE contractors_dev;
> SELECT * FROM INFORMATION_SCHEMA.TABLES;
> GO
```

**PostgreSQL:**
```bash
docker-compose exec postgres psql -U postgres -d integrations_dev
\dt  -- list tables
\q   -- quit
```

## Environment Configuration

### Default Credentials

- **MSSQL SA Password**: `DevPassword123!`
- **PostgreSQL Password**: `DevPassword123!`
- **EventStore**: No auth (insecure mode for dev)

### Connection Strings

**MSSQL:**
```
Server=localhost,1433;Database=contractors_dev;User Id=sa;Password=DevPassword123!;TrustServerCertificate=True;
```

**PostgreSQL:**
```
Host=localhost;Port=5432;Database=integrations_dev;Username=postgres;Password=DevPassword123!;
```

### OAuth Configuration

APIs are configured with dummy OAuth settings for local dev:
- Authority: `https://cognito-idp.us-east-1.amazonaws.com/us-east-1_DUMMY`
- No token validation (dev mode)

**To use real OAuth:**
1. Update `docker-compose.yml` with actual Cognito pool
2. Set `OAuth__RequireHttpsMetadata=true`
3. Provide valid JWT tokens in requests

## Troubleshooting

### API Won't Start

**Check logs:**
```bash
docker-compose logs contractors-api
```

**Common issues:**
- Database not ready: Wait for healthchecks to pass
- Missing config: Check environment variables in docker-compose.yml
- Port conflict: Change ports or stop conflicting services

### Database Connection Failed

```bash
# Check database is running
docker-compose ps

# Test connection
docker-compose exec mssql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "DevPassword123!" -Q "SELECT 1"
```

### Platform/Architecture Issues (ARM Mac)

The `platform: linux/amd64` is already set for .NET containers. If you see Rosetta errors:

```bash
# Rebuild with no cache
docker-compose build --no-cache contractors-api

# Or use Docker Desktop settings: Enable "Use Rosetta for x86/amd64 emulation"
```

### Can't Extract Swagger

If APIs are running but swagger endpoint fails:

```bash
# Check if swagger UI works
open http://localhost:5001/swagger

# Try different swagger endpoint
curl http://localhost:5001/swagger/v1/swagger.json
curl http://localhost:5001/api/swagger
```

## Data Population

### Load Production Data (Optional)

```bash
# Dump from production (requires access)
# Import into local dev databases

# Or use anonymized test data
# See ../api.contractors/seed-data.sql
```

### Seed Data Scripts

Create seed data scripts for common test scenarios:
- Test contractors
- Test settlements
- Test webhooks

## Cleanup

```bash
# Stop all services
docker-compose --profile all down

# Remove databases (WARNING: deletes data)
docker-compose down -v

# Remove images
docker rmi contractors-api-builder settlements-api-builder
```

## UAT Integration Testing

For the migration strategy, we need to run integration tests against UAT to capture fixtures. See [MIGRATION_STRATEGY.md](project/MIGRATION_STRATEGY.md) for details.

### Setup UAT Access

1. **Connect to VPN** (if required for UAT access)

2. **Configure UAT environment variables**:
   ```bash
   cp .env.uat.example .env.uat
   # Edit .env.uat with actual UAT credentials
   ```

3. **Test UAT connectivity**:
   ```bash
   # Test database connection
   docker-compose run --rm test-uat-db

   # Test API access
   curl -H "Authorization: Bearer $UAT_TEST_TOKEN" \
     https://contractors-api.uat.oforce.com/contractors
   ```

### Running Integration Tests Against UAT

```bash
# Run integration test suite against UAT
npm run test:uat

# Capture fixtures from UAT API calls
npm run fixtures:capture

# Validate captured fixtures
npm run fixtures:validate
```

### UAT Connection Strings

See `.env.uat.example` for required environment variables.

**Database connections:**
- Contractors: MSSQL (read-only)
- Settlements: MSSQL + PostgreSQL (read-only)
- Integrations: PostgreSQL (read-only)
- Webhooks: PostgreSQL (read-only)

**API endpoints:**
- https://contractors-api.uat.oforce.com
- https://settlements-api.uat.oforce.com
- https://integrations-api.uat.oforce.com
- https://webhooks-api.uat.oforce.com

## Next Steps

1. ✅ **Local environment setup complete**
2. **Set up UAT access** for integration testing
3. **Capture fixtures** from UAT APIs (see MIGRATION_STRATEGY.md Phase 1)
4. **Build new unified API** with TDD using fixtures
5. **Shadow test** against UAT
6. **Production cutover** (incremental, client by client)

## Ports Reference

| Service | Port | URL |
|---------|------|-----|
| Contractors API | 5001 | http://localhost:5001/swagger |
| Settlements API | 5002 | http://localhost:5002/swagger |
| Integrations API | 4001 | http://localhost:4001/api/swagger |
| Webhooks API | 4002 | http://localhost:4002/api/swagger |
| MSSQL | 1433 | - |
| PostgreSQL | 5432 | - |
| EventStore | 2113 | http://localhost:2113 |
| Adminer | 8080 | http://localhost:8080 |
