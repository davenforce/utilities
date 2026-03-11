# API Documentation

API-specific knowledge, authorization patterns, and working endpoint examples.

## Quick Links

- **[contractors_api_authorization.md](contractors_api_authorization.md)** - Authorization patterns and troubleshooting
- **[contractors_api_endpoints.md](contractors_api_endpoints.md)** - Working endpoint examples with request/response

## Critical Information

### x-api-key as Query Parameter
⚠️ **IMPORTANT:** The Contractors API requires `x-api-key` as a **query parameter**, NOT a header.

```http
# ✅ CORRECT
GET /contractors/{guid}/phones?x-api-key={settlement-guid}
Authorization: Bearer {token}

# ❌ INCORRECT (returns 403)
GET /contractors/{guid}/phones
Authorization: Bearer {token}
X-API-KEY: {settlement-guid}
```

## Working Configuration

**Base URL:** `https://api.uat.oforce.com`
**OAuth Client:** `76eoun5sgc9oja997hiag15fu4` (InternalClient)
**Settlement GUID:** `C6F05C1C-4263-4602-9C9A-EBAFF7434C55` (Yzer)

## Authorization Layers

### Layer 1: OAuth Client Validation
- JWT Bearer token validated against Cognito
- Client looked up in `CognitoClientLookup` table
- InternalClient=true grants administrator access

### Layer 2: Settlement Client Access
- Validates access to specific settlement clients
- Requires x-api-key query parameter if SettlementClientID=0
- Returns 403 if no valid settlement access

See [contractors_api_authorization.md](contractors_api_authorization.md) for details.

## Available Endpoints

### Tested & Working
- `GET /contractors` - List all contractors
- `GET /contractors/{guid}` - Get single contractor
- `GET /contractors/{guid}/phones?x-api-key={guid}` - Get contractor phones

### Expected (Not Yet Tested)
- `GET /contractors/{guid}/addresses?x-api-key={guid}`
- `GET /contractors/{guid}/payments?x-api-key={guid}`
- `GET /contractors/{guid}/documents?x-api-key={guid}`

See [contractors_api_endpoints.md](contractors_api_endpoints.md) for examples.

## Test Data

### Yzer Contractors (Client ID 1178)
Valid contractor GUIDs for testing:

- `1E68A06E-9ED0-47CA-1C1C-08DE6A984754` - WILLIAM ESPINEL MOJICS (verified working)
- `A1467603-F831-47DA-0D65-08DE6A996563` - JAMAAL FUDGE
- `16DE24A3-D9D0-4890-1A3F-08DE6A984754` - JONATHAN PALAU
- `CFC960A2-0053-4AC9-0C7B-08DE6A996563` - ONDER SARI
- `FE3FE534-242D-45FD-1A3B-08DE6A984754` - KADEEM BROOKS

## Common Errors

### 401 Unauthorized
- Missing or invalid OAuth token
- Token expired (check expiry time)

### 403 Forbidden
- Missing x-api-key query parameter
- OAuth client lacks settlement access
- Invalid settlement GUID

### 404 Not Found
- Invalid contractor GUID
- Missing x-api-key on protected endpoint
- Contractor not in accessible settlement

## Quick Test

```bash
# Get OAuth token
TOKEN=$(curl -s -X POST \
  "https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token" \
  -H "Authorization: Basic NzZlb3VuNXNnYzlvamE5OTdoaWFnMTVmdTQ6cXU4ZnNxOWY0ZDVkb3IwbDdtdDEwMDVxcTBnYTh0dmJqa2M2b29uNnY3M2gzZ2VlNGc4" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=76eoun5sgc9oja997hiag15fu4&scope=https://api.oforce.com/api" \
  | jq -r .access_token)

# Test endpoint
curl -H "Authorization: Bearer $TOKEN" \
  "https://api.uat.oforce.com/contractors/1E68A06E-9ED0-47CA-1C1C-08DE6A984754/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55"
```
