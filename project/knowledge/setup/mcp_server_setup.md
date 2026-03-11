# MSSQL MCP Server Setup

Configuration for connecting to UAT databases via MCP (Model Context Protocol) servers.

## Overview

MCP servers provide Claude Code with direct access to UAT databases for querying contractor data, validating GUIDs, and understanding data structures.

## MCP Server Package

**Repository:** https://github.com/dperussina/mssql-mcp-server
**Package Manager:** npm

### Installation

```bash
git clone https://github.com/dperussina/mssql-mcp-server.git
cd mssql-mcp-server
npm install
```

## Configuration

### Location
`.mcp.json` in project root (`/Users/johndavenport/Documents/github/api_factory/tools/FixtureRecorder/`)

### UAT ICM Database
```json
{
  "mcpServers": {
    "mssql-uat-icm": {
      "command": "node",
      "args": ["/Users/johndavenport/Documents/github/mssql-mcp-server/server.mjs"],
      "env": {
        "DB_USER": "notsa_uat",
        "DB_PASSWORD": "u3gCRKMV$rJObH#",
        "DB_SERVER": "uat-e1-db-1.cmsprod.local",
        "DB_DATABASE": "icm_uat",
        "TRANSPORT": "stdio"
      }
    }
  }
}
```

### UAT Contractors Database
```json
{
  "mcpServers": {
    "mssql-uat-contractors": {
      "command": "node",
      "args": ["/Users/johndavenport/Documents/github/mssql-mcp-server/server.mjs"],
      "env": {
        "DB_USER": "notsa_uat",
        "DB_PASSWORD": "u3gCRKMV$rJObH#",
        "DB_SERVER": "uat-e1-db-1.cmsprod.local",
        "DB_DATABASE": "contractors_uat",
        "TRANSPORT": "stdio"
      }
    }
  }
}
```

## Available Databases

### bbd_staging (via icm_uat connection)
**Access Pattern:** Cross-database queries
```sql
SELECT * FROM bbd_staging.dbo.tbl_ICS WHERE CLIENTID = 1178
```

**Key Tables:**
- `bbd_staging.dbo.tbl_ICS` - Contractor records (legacy ICM format)
- `bbd_staging.dbo.tbl_CLIENTS` - Settlement client data
- `bbd_staging.dbo.CognitoClientLookup` - OAuth client authorization

### icm_uat
**Key Tables:**
- `dbo.IndependentContractors` - Contractor master records
- `dbo.Clients` - Client master data
- `dbo.ClientLocations` - Client location data

### contractors_uat
Contractors API database (schema TBD)

## Usage Examples

### Finding Yzer Contractors
```sql
-- Active Yzer contractors with phone data
SELECT
    contractor_guid,
    FNAME,
    LNAME,
    phMOBILE,
    Email
FROM bbd_staging.dbo.tbl_ICS
WHERE CLIENTID = 1178
    AND ICSTATUS = 1
    AND contractor_guid IS NOT NULL
ORDER BY ID DESC
```

### Checking OAuth Client Authorization
```sql
-- Verify OAuth client permissions
SELECT
    CognitoClientID,
    InternalClient,
    SettlementClientID,
    PublicClient,
    Vendor
FROM bbd_staging.dbo.CognitoClientLookup
WHERE CognitoClientId = '76eoun5sgc9oja997hiag15fu4'
```

### Finding Settlement Client GUIDs
```sql
-- Get settlement GUID for client
SELECT
    ID as ClientId,
    client_guid as SettlementGuid,
    NAME as ClientName
FROM bbd_staging.dbo.tbl_CLIENTS
WHERE NAME LIKE '%yzer%'
```

## Connection Credentials

Stored in `/Users/johndavenport/Documents/github/api.contractors/.env.local`:

```bash
SQLSERVER_UAT_HOST=uat-e1-db-1.cmsprod.local
SQLSERVER_UAT_PORT=1433
SQLSERVER_UAT_DATABASE=bbd_staging
SQLSERVER_UAT_USERNAME=notsa_uat
SQLSERVER_UAT_PASSWORD=u3gCRKMV$rJObH#
SQLSERVER_UAT_TRUST_SERVER_CERTIFICATE=true
SQLSERVER_UAT_MULTI_SUBNET_FAILOVER=true
```

## Activation

MCP servers activate when Claude Code restarts. Changes to `.mcp.json` require restarting Claude Code to take effect.

## Troubleshooting

### Server Not Loading
1. Verify `mssql-mcp-server` is installed at specified path
2. Check node is available in PATH
3. Restart Claude Code
4. Check `.mcp.json` syntax (must be valid JSON)

### Connection Errors
1. Verify database credentials in `.env.local`
2. Check network access to `uat-e1-db-1.cmsprod.local`
3. Verify database name matches server configuration
4. Test connection string independently

### Query Errors
1. Check table/column names (case-sensitive in some contexts)
2. Use fully qualified names for cross-database queries: `database.schema.table`
3. Verify user permissions for target tables

## Security Notes

- Credentials are stored in plain text in `.env.local`
- Do NOT commit `.env.local` or `.mcp.json` with credentials to git
- Use read-only database accounts where possible
- MCP servers run locally and do not expose databases externally
