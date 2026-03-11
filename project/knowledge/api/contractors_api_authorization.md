# Contractors API Authorization

## Overview

The Contractors API uses a two-layer authorization system combining OAuth2 with settlement client access control.

## Critical Discovery: x-api-key as Query Parameter

⚠️ **IMPORTANT:** The `x-api-key` must be passed as a **query parameter**, NOT as a header.

### Working Example
```http
GET https://api.uat.oforce.com/contractors/{guid}/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55
Authorization: Bearer {oauth-token}
Content-Type: application/json
```

### Common Mistake
```http
# ❌ DOES NOT WORK - x-api-key as header returns 403
GET https://api.uat.oforce.com/contractors/{guid}/phones
Authorization: Bearer {oauth-token}
x-api-key: C6F05C1C-4263-4602-9C9A-EBAFF7434C55
```

## Two-Layer Authorization

### Layer 1: OAuth Client Validation

**Implementation:** `OAuthClientValidationAttribute.cs`

1. Extracts `client_id` from JWT Bearer token
2. Looks up client in `bbd_staging.dbo.CognitoClientLookup` table
3. Grants permissions based on client type:
   - `InternalClient = true` → **ADMINISTRATOR_USER_ROLE** (full access)
   - `VendorClient = true` → **ADMINISTRATOR_USER_ROLE** (full access)
   - `PublicClient = true` → Requires GqlAuthorization header + user permissions

### Layer 2: Settlement Client Access Control

**Implementation:** `ContractorsController.cs:396-431` - `RequireSettlementClientId()`

```csharp
private async Task<IActionResult> RequireSettlementClientId(
   Option<int> icmClientId, AttributeResponse attributeResponse, Func<int, Task<IActionResult>> callback)
{
    if (await _contractorsService.GetSettlementClientId(_oAuthClientId) == 0)
    {
        if (_apiKey == Guid.Empty)  // Checks x-api-key query parameter!
        {
            return StatusCode((int)HttpStatusCode.Forbidden, Constants.ForbiddenNoStmClientAcl);
        }
    }
    // ... continues
}
```

**Authorization Logic:**
1. Queries `SettlementClientID` from `CognitoClientLookup` for the OAuth client
2. If `SettlementClientID = 0`:
   - Check for `x-api-key` query parameter
   - If missing → **403 Forbidden: "You do not have access to any Settlement Clients"**
   - If present → Extract settlement GUID and proceed
3. If `SettlementClientID > 0`:
   - Client has access to specific settlement client
   - Proceed with that client's permissions

## UAT Configuration

### Working OAuth Client
**Client ID:** `76eoun5sgc9oja997hiag15fu4`
**Client Type:** Internal (InternalClient = true)
**Settlement Access:** Universal (SettlementClientID = 0 with InternalClient = true)

### CognitoClientLookup Record
```sql
SELECT * FROM bbd_staging.dbo.CognitoClientLookup
WHERE CognitoClientId = '76eoun5sgc9oja997hiag15fu4'
```

| Field | Value | Meaning |
|-------|-------|---------|
| CognitoClientID | 76eoun5sgc9oja997hiag15fu4 | OAuth client identifier |
| InternalClient | **true** | Has administrator role |
| SettlementClientID | **0** | No specific settlement mapped |
| PublicClient | false | Not public-facing |
| Vendor | false | Not a vendor client |

**Key Insight:** `SettlementClientID = 0` with `InternalClient = true` means access to ALL settlement clients when combined with proper `x-api-key` query parameter.

### Settlement GUIDs for Testing

**Yzer 3PL LLC (Client ID 1178):**
- Settlement GUID: `271A8BA8-51B4-44C3-8F63-9C72B03E9F13`
- X-API-KEY: `C6F05C1C-4263-4602-9C9A-EBAFF7434C55` (verified working)

Query to find settlement GUIDs:
```sql
SELECT ID, client_guid, NAME
FROM bbd_staging.dbo.tbl_CLIENTS
WHERE NAME LIKE '%yzer%'
```

## Common Errors

### 401 Unauthorized
**Cause:** Authentication failure at AWS API Gateway level
- Missing or invalid OAuth token
- Token expired
- Wrong token endpoint

**Solution:** Verify OAuth token acquisition and expiry

### 403 Forbidden - "You do not have access to any Settlement Clients"
**Cause:** Authorization failure at application level
- OAuth client has `SettlementClientID = 0` AND `InternalClient = false`
- Missing `x-api-key` query parameter
- Invalid settlement GUID in x-api-key

**Solution:**
1. Verify OAuth client has `InternalClient = true` OR `SettlementClientID > 0`
2. Add `x-api-key={settlement-guid}` as query parameter (NOT header)
3. Verify settlement GUID matches a valid client

### 404 Not Found
**Cause:** Resource doesn't exist or missing required query parameters
- Invalid contractor GUID
- Contractor not in accessible settlement client
- Missing x-api-key query parameter on protected endpoints

**Solution:** Verify contractor GUID exists and x-api-key is provided

## Database Reference

### UAT Database Server
**Host:** `uat-e1-db-1.cmsprod.local`
**Database:** `bbd_staging`
**Connection:** See `.env.local` in api.contractors repository

### Key Tables
- `bbd_staging.dbo.CognitoClientLookup` - OAuth client authorization
- `bbd_staging.dbo.tbl_CLIENTS` - Settlement client data
- `bbd_staging.dbo.tbl_ICS` - Contractor records (ICM legacy)

## Testing Notes

### Finding Yzer Contractors
```sql
SELECT
    tGUID as ContractorGuid,
    FNAME,
    LNAME,
    ICSTATUS,
    phMOBILE,
    contractor_guid
FROM bbd_staging.dbo.tbl_ICS
WHERE CLIENTID = 1178
    AND ICSTATUS = 1  -- Active
    AND contractor_guid IS NOT NULL
ORDER BY ID DESC
```

### Verifying Authorization
```bash
# 1. Get OAuth token
curl -X POST https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token \
  -H "Authorization: Basic $(echo -n '76eoun5sgc9oja997hiag15fu4:qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8' | base64)" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=76eoun5sgc9oja997hiag15fu4&scope=https://api.oforce.com/api"

# 2. Test endpoint with x-api-key as query param
curl -X GET "https://api.uat.oforce.com/contractors/{guid}/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55" \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json"
```
