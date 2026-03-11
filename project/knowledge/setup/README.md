# Setup & Configuration

Environment setup, credentials, and infrastructure configuration for API Factory development.

## Quick Links

- **[cognito_oauth.md](cognito_oauth.md)** - OAuth2 authentication setup for Contractors API
- **[mcp_server_setup.md](mcp_server_setup.md)** - MSSQL MCP server configuration for database access

## OAuth Setup

### UAT Contractors API
1. Configure OAuth client credentials (see [cognito_oauth.md](cognito_oauth.md))
2. Obtain Bearer token from Cognito token endpoint
3. Use token with x-api-key query parameter for API calls

### Key Credentials
- **OAuth Client:** `76eoun5sgc9oja997hiag15fu4`
- **Token Endpoint:** `https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`
- **X-API-KEY:** `C6F05C1C-4263-4602-9C9A-EBAFF7434C55`

## Database Access

### MCP Servers
Configure MSSQL MCP servers for direct database queries (see [mcp_server_setup.md](mcp_server_setup.md))

**Databases:**
- `icm_uat` - ICM data + cross-database access to bbd_staging
- `contractors_uat` - Contractors API database

**Use Cases:**
- Finding valid contractor GUIDs
- Validating OAuth client permissions
- Querying settlement client data

## Environment Variables

### API Client Library
Location: `/Users/johndavenport/Documents/github/api_clients/.env`

```bash
UAT_BASE_URL=https://api.uat.oforce.com
UAT_OAUTH_TOKEN_ENDPOINT=https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token
UAT_ADMIN_OAUTH_CLIENT_ID=76eoun5sgc9oja997hiag15fu4
UAT_ADMIN_OAUTH_SECRET=qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8
UAT_ADMIN_OAUTH_SCOPES=https://api.oforce.com/api https://api.oforce.com/internal-api
```

### API Contractors (Local Dev)
Location: `/Users/johndavenport/Documents/github/api.contractors/.env.local`

```bash
SQLSERVER_UAT_HOST=uat-e1-db-1.cmsprod.local
SQLSERVER_UAT_PORT=1433
SQLSERVER_UAT_DATABASE=bbd_staging
SQLSERVER_UAT_USERNAME=notsa_uat
SQLSERVER_UAT_PASSWORD=u3gCRKMV$rJObH#
```

## Security Notes

- Never commit `.env` or `.env.local` files to git
- Credentials are for UAT environment only
- MCP servers run locally and do not expose databases externally
- OAuth tokens expire after 3600 seconds (1 hour)
