# Cognito OAuth Configuration

OAuth2 client credentials flow configuration for Contractors API access.

## UAT Environment (WORKING)

**OAuth Client ID:** `76eoun5sgc9oja997hiag15fu4`
**OAuth Secret:** `qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8`
**Token Endpoint:** `https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`
**API Base URL:** `https://api.uat.oforce.com`
**Scopes:** `https://api.oforce.com/api https://api.oforce.com/internal-api`

### Client Characteristics
- **InternalClient:** `true` (has access to ALL settlement clients)
- **SettlementClientID:** `0` (when paired with InternalClient=true, means unrestricted access)
- **Cognito User Pool:** `us-east-1_nbiiTM1me`

### Environment Variables
```bash
UAT_OAUTH_TOKEN_ENDPOINT=https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token
UAT_ADMIN_OAUTH_CLIENT_ID=76eoun5sgc9oja997hiag15fu4
UAT_ADMIN_OAUTH_SECRET=qu8fsq9f4d5dor0l7mt1005qq0ga8tvbjkc6oon6v73h3gee4g8
UAT_ADMIN_OAUTH_SCOPES=https://api.oforce.com/api https://api.oforce.com/internal-api
```

## OAuth Flow Implementation

### Token Request
```http
POST https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token
Content-Type: application/x-www-form-urlencoded
Authorization: Basic {base64(client_id:client_secret)}

client_id=76eoun5sgc9oja997hiag15fu4
grant_type=client_credentials
scope=https://api.oforce.com/api https://api.oforce.com/internal-api
```

### Token Response
```json
{
  "access_token": "eyJraWQiOiJ6OE9j...",
  "token_type": "Bearer",
  "expires_in": 3600
}
```

### API Request
```http
GET https://api.uat.oforce.com/contractors/{guid}/phones?x-api-key={settlement-guid}
Authorization: Bearer {access_token}
Content-Type: application/json
```

## Dev Environment

**Cognito User Pool:** `us-east-1_FcYpU8nTw` (dev.api.userpool)

**Available Clients:**
- Internal API Client: `gul4mn8d9stjkvchqf0m69q40`
- Public API Client: `2uhopb3enba3t953pd2c5pht0f`
- ICM: `4phj38slso2opann8i8r26ip7p`

**Note:** UAT OAuth client (`76eoun5sgc9oja997hiag15fu4`) does NOT exist in the dev Cognito pool accessible via AWS SSO.

### Retrieving Client Details
```bash
aws cognito-idp describe-user-pool-client \
  --user-pool-id us-east-1_FcYpU8nTw \
  --client-id <CLIENT_ID> \
  --profile dev \
  --region us-east-1
```

**Note:** Client secrets are not returned and must be retrieved from AWS Secrets Manager or .env files.

## AWS SSO Configuration

**Start URL:** https://d-9067a41ae1.awsapps.com/start/#
**Region:** us-east-1
**Account:** 381491828258 (Dev/Lower Envs)
**Role:** Developers-LowerEnvs

## Database Lookup

OAuth client authorization is validated via the `bbd_staging.dbo.CognitoClientLookup` table:

```sql
SELECT * FROM bbd_staging.dbo.CognitoClientLookup
WHERE CognitoClientId = '76eoun5sgc9oja997hiag15fu4'
```

| Field | Value | Meaning |
|-------|-------|---------|
| CognitoClientID | 76eoun5sgc9oja997hiag15fu4 | OAuth client identifier |
| InternalClient | true | Bypass settlement client restrictions |
| SettlementClientID | 0 | When InternalClient=true, means access to all clients |
| PublicClient | false | Not a public-facing client |
| Vendor | false | Not a vendor client |

## Troubleshooting

### 401 Unauthorized
- Token not obtained or expired
- Wrong token endpoint URL
- Invalid client credentials

### 403 Forbidden - "You do not have access to any Settlement Clients"
- OAuth client has `SettlementClientID = 0` AND `InternalClient = false`
- Missing or incorrect `x-api-key` query parameter
- Client not registered in CognitoClientLookup table

### Token Endpoint Variations
- **Correct UAT:** `https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`
- **Alternative (may redirect):** `https://auth.uat.oforce.com/oauth2/token`
- **DO NOT USE:** Old/incorrect endpoints from documentation
