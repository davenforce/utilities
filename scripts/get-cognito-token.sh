#!/bin/bash
# Get a Cognito JWT access token via client_credentials grant.
# Sources credentials from project/secrets/appsettings.Development.json.
#
# Usage:
#   source scripts/get-cognito-token.sh   # sets $TOKEN and $AUTH_HEADER
#   curl -H "$AUTH_HEADER" http://localhost:5173/contractors/...
#
# Or standalone:
#   TOKEN=$(bash scripts/get-cognito-token.sh)

# Resolve factory root — works whether sourced or executed directly
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
FACTORY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SECRETS_FILE="$FACTORY_ROOT/project/secrets/appsettings.Development.json"

if [ ! -f "$SECRETS_FILE" ]; then
    echo "ERROR: Secrets file not found: $SECRETS_FILE" >&2
    exit 1
fi

COGNITO_TOKEN_URL=$(python3 -c "import json; print(json.load(open('$SECRETS_FILE'))['Cognito']['TokenEndpoint'])")
COGNITO_CLIENT_ID=$(python3 -c "import json; print(json.load(open('$SECRETS_FILE'))['Cognito']['ClientId'])")
COGNITO_CLIENT_SECRET=$(python3 -c "import json; print(json.load(open('$SECRETS_FILE'))['Cognito']['ClientSecret'])")
COGNITO_SCOPE=$(python3 -c "import json; print(json.load(open('$SECRETS_FILE'))['Cognito']['Scope'])")

TOKEN_RESPONSE=$(curl -s -X POST "$COGNITO_TOKEN_URL" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials" \
  -d "client_id=$COGNITO_CLIENT_ID" \
  -d "client_secret=$COGNITO_CLIENT_SECRET" \
  -d "scope=$COGNITO_SCOPE")

TOKEN=$(echo "$TOKEN_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('access_token',''))" 2>/dev/null)

if [ -z "$TOKEN" ]; then
    echo "ERROR: Failed to get Cognito token" >&2
    echo "Response: $TOKEN_RESPONSE" >&2
    exit 1
fi

# If sourced, export variables. If run standalone, print token.
export TOKEN
export AUTH_HEADER="Authorization: Bearer $TOKEN"

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    # Running standalone — print token
    echo "$TOKEN"
fi
