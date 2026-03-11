# Contractors API Endpoints

Working endpoint examples for UAT Contractors API with verified authentication patterns.

## Base Configuration

**Base URL:** `https://api.uat.oforce.com`
**OAuth Client:** `76eoun5sgc9oja997hiag15fu4` (InternalClient)
**X-API-KEY:** `C6F05C1C-4263-4602-9C9A-EBAFF7434C55` (Yzer settlement)

## Authentication Pattern

All endpoints require:
1. **OAuth Bearer Token** in Authorization header
2. **x-api-key** as query parameter for contractor-specific endpoints

```http
GET https://api.uat.oforce.com{endpoint}?x-api-key={settlement-guid}
Authorization: Bearer {oauth-token}
Content-Type: application/json
```

## Working Endpoints

### List All Contractors
```http
GET /contractors
Authorization: Bearer {token}
Content-Type: application/json
```

**Response:** 200 OK
```json
[
  {
    "id": "58505c6e-a988-4a8e-73a4-08d6a3fd8c0b",
    "of_id": "6",
    "company_name": "Super Shay Express",
    "first_name": "Alexis",
    "last_name": "A",
    "email": "alexis.aiton@m5company.com",
    "status": 1,
    ...
  }
]
```

**Notes:**
- No x-api-key required for list endpoint
- Returns up to 50 contractors per request
- Status: 1 = Active, 0 = Inactive

### Get Single Contractor
```http
GET /contractors/{contractorGuid}
Authorization: Bearer {token}
Content-Type: application/json
```

**Example:**
```
GET /contractors/dec8707c-da59-4d05-2b6f-08da44811d53
```

**Response:** 200 OK
```json
{
  "id": "dec8707c-da59-4d05-2b6f-08da44811d53",
  "of_id": "54",
  "company_name": "CONTRACTOR AGAIN",
  "first_name": "CONTRACTOR",
  "last_name": "AGAIN",
  "email": "suzie.oforce+cs@m5company.com",
  "ssn": "600779917",
  "tin": "111222333",
  "status": 1,
  "locations": ["Phoenix"],
  ...
}
```

**Notes:**
- No x-api-key required for single contractor GET
- Returns full contractor details including SSN/TIN

### Get Contractor Phones
```http
GET /contractors/{contractorGuid}/phones?x-api-key={settlement-guid}
Authorization: Bearer {token}
Content-Type: application/json
```

**Example (Yzer Contractor):**
```
GET /contractors/1E68A06E-9ED0-47CA-1C1C-08DE6A984754/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55
```

**Response:** 200 OK
```json
[
  {
    "type": "Mobile",
    "number": "7736295827",
    "extension": ""
  }
]
```

**Notes:**
- **REQUIRES x-api-key as query parameter**
- Without x-api-key: 404 Not Found
- With x-api-key as header instead of query param: 403 Forbidden
- Returns array of phone objects (can be empty)

## Yzer Test Contractors

Valid Yzer contractors (Client ID 1178) for testing:

| GUID | Name | Phone | Status |
|------|------|-------|--------|
| 1E68A06E-9ED0-47CA-1C1C-08DE6A984754 | WILLIAM ESPINEL MOJICS | 773-629-5827 | Active |
| A1467603-F831-47DA-0D65-08DE6A996563 | JAMAAL FUDGE | 904-962-2238 | Active |
| 16DE24A3-D9D0-4890-1A3F-08DE6A984754 | JONATHAN PALAU | 201-647-1209 | Active |
| CFC960A2-0053-4AC9-0C7B-08DE6A996563 | ONDER SARI | 609-372-7117 | Active |
| FE3FE534-242D-45FD-1A3B-08DE6A984754 | KADEEM BROOKS | 914-424-3995 | Active |

## Expected Endpoints (Not Yet Tested)

Based on Contractors API patterns, these endpoints likely exist:

### Contractor Addresses
```http
GET /contractors/{contractorGuid}/addresses?x-api-key={settlement-guid}
```

### Contractor Payments
```http
GET /contractors/{contractorGuid}/payments?x-api-key={settlement-guid}
```

### Contractor Documents
```http
GET /contractors/{contractorGuid}/documents?x-api-key={settlement-guid}
```

## Error Responses

### 401 Unauthorized
```json
{
  "message": "Unauthorized"
}
```
**Cause:** Missing or invalid OAuth token

### 403 Forbidden
```json
"You do not have access to any Settlement Clients."
```
**Cause:** Missing x-api-key query parameter on protected endpoint

### 404 Not Found
```
(empty response body)
```
**Cause:**
- Invalid contractor GUID
- Missing x-api-key on protected endpoint
- Contractor not in accessible settlement client

## Python Example

Using the `api_clients` library:

```python
from api_clients.client import APIClient
from api_clients.config import EnvironmentConfig

config = EnvironmentConfig(
    name="uat",
    base_url="https://api.uat.oforce.com",
    oauth_token_endpoint="https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token",
    oauth_client_id="76eoun5sgc9oja997hiag15fu4",
    oauth_secret="qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8",
    oauth_scopes="https://api.oforce.com/api https://api.oforce.com/internal-api"
)

client = APIClient(config=config)

# Get contractor phones (x-api-key as query param)
response = client.get(
    "/contractors/1E68A06E-9ED0-47CA-1C1C-08DE6A984754/phones",
    params={"x-api-key": "C6F05C1C-4263-4602-9C9A-EBAFF7434C55"}
)

print(response.json())
```

## C# Example

Using the FixtureRecorder pattern:

```csharp
using var httpClient = new HttpClient { BaseAddress = new Uri("https://api.uat.oforce.com") };

// Get OAuth token
var token = await GetOAuthToken(...);
httpClient.DefaultRequestHeaders.Add("Authorization", $"Bearer {token}");

// Build path with x-api-key as query parameter
var contractorGuid = "1E68A06E-9ED0-47CA-1C1C-08DE6A984754";
var path = $"/contractors/{contractorGuid}/phones?x-api-key=C6F05C1C-4263-4602-9C9A-EBAFF7434C55";

var response = await httpClient.GetAsync(path);
var content = await response.Content.ReadAsStringAsync();
```

## Next Steps

To expand endpoint coverage:
1. Test addresses endpoint with Yzer contractors
2. Test payments endpoint (if exists)
3. Document POST/PUT/DELETE patterns
4. Add batch operation examples
5. Document pagination if supported
