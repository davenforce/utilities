# 01 - Backlog

## Purpose
Identify endpoints from the legacy Contractors API that need to be migrated to OMS.

## Process

1. **Look up Jira ticket** using Atlassian MCP:
   ```
   Use mcp__atlassian__searchJiraIssuesUsingJql:
   - cloudId: "ictherightway.atlassian.net"
   - jql: "key = ENG-XXXXX"
   - fields: ["summary", "description", "status", "priority"]
   ```

2. **Extract OpenAPI spec** for the endpoint from `project/specs/contractors-api.json`
   ```bash
   jq '.paths."/endpoint/path"' project/specs/contractors-api.json > spec.json
   ```

3. **Create ticket directory**: `ENG-XXXXX-endpoint-name/`

4. **Create metadata.json** with:
   - Jira ticket info (summary, description, priority)
   - Endpoint path and method
   - Traffic volume and client usage
   - Risk assessment

5. **Create spec.json** with the endpoint's OpenAPI spec

## Files in this stage
- `metadata.json` - Ticket number, endpoint path, brief description
- `spec.json` - OpenAPI spec for this specific endpoint

## Next step
Move ticket to `02-research/` for feasibility analysis and legacy code research.

## Example
```bash
mkdir ENG-24310-contractor-guids
# Extract spec from contractors-api.json
# Create metadata.json and spec.json
# Move to 02-research/ when ready
```
