# API Factory Knowledge Base

This directory contains essential knowledge for working with the API Factory project, including UAT integration testing, fixture recording, and Contractors API migration.

## Quick Navigation

### Setup & Configuration
- **[setup/](setup/)** - Environment setup, credentials, and MCP server configuration
  - [mcp_server_setup.md](setup/mcp_server_setup.md) - MSSQL MCP server configuration for UAT database access
  - [cognito_oauth.md](setup/cognito_oauth.md) - OAuth authentication setup and credentials

### API Documentation
- **[api/](api/)** - API-specific knowledge and patterns
  - [contractors_api_authorization.md](api/contractors_api_authorization.md) - Contractors API authorization patterns
  - [contractors_api_endpoints.md](api/contractors_api_endpoints.md) - Working endpoint examples and authentication

### Project Status
- **[RECORDING_INFRASTRUCTURE_STATUS.md](RECORDING_INFRASTRUCTURE_STATUS.md)** - Current state of fixture recording infrastructure

## Key Learnings

### Critical Discovery: x-api-key Query Parameter
The Contractors API requires `x-api-key` as a **query parameter**, not a header:
```
GET /contractors/{guid}/phones?x-api-key={settlement-guid}
Authorization: Bearer {oauth-token}
```

### Working UAT Configuration
- **Base URL**: `https://api.uat.oforce.com`
- **OAuth Endpoint**: `https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`
- **OAuth Client**: `76eoun5sgc9oja997hiag15fu4` (InternalClient with access to all settlement clients)
- **X-API-KEY**: `C6F05C1C-4263-4602-9C9A-EBAFF7434C55`

### Yzer Contractors in UAT
Yzer contractors (Client ID 1178) exist in `bbd_staging.dbo.tbl_ICS` table. Use the `contractor_guid` column for API calls.

## For Future Agents

When working on this project:
1. **Start here** - Read this index to understand available knowledge
2. **Check status docs** - Review RECORDING_INFRASTRUCTURE_STATUS.md for current progress
3. **Reference API docs** - Use api/ directory for endpoint patterns and authorization
4. **Setup from scratch** - Follow setup/ guides for environment configuration

## Related Documentation

- `../MIGRATION_STRATEGY.md` - Overall migration approach for Contractors API → OMS
- `../../SETUP_STATUS.md` - Project-wide setup status
- `../../tools/FixtureRecorder/` - Fixture recording tool implementation
