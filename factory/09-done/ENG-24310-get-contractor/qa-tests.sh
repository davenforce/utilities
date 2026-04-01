#!/bin/bash
# ENG-24310: GET /contractors/{contractor_id} QA Test Script
#
# Prerequisites:
#   1. PostgreSQL running locally with oms_qa database
#   2. MSSQL running via Docker (api_factory-mssql-1) with settlement_qa database
#   3. Data seeded: cd tools/QASeeder && dotnet run
#   4. API running: cd Servers/API && dotnet run
#
# Usage: ./qa-tests.sh [base_url]
#   Default base_url: http://localhost:5173

set -e

BASE_URL="${1:-http://localhost:5173}"
PASS=0
FAIL=0

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_pass() { echo -e "${GREEN}✅ PASS${NC}: $1"; PASS=$((PASS+1)); }
log_fail() { echo -e "${RED}❌ FAIL${NC}: $1"; FAIL=$((FAIL+1)); }
log_test() { echo -e "\n${YELLOW}=== $1 ===${NC}"; }

# ------------------------------------------------------------------------------
# Get JWT token from Cognito
# Uses UAT Cognito user pool for authentication
# ------------------------------------------------------------------------------
COGNITO_TOKEN_URL="https://api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token"
COGNITO_CLIENT_ID="${COGNITO_CLIENT_ID}"
COGNITO_CLIENT_SECRET="${COGNITO_CLIENT_SECRET}"
COGNITO_SCOPE="https://api.oforce.com/api"

log_test "Getting Cognito Token"
TOKEN_RESPONSE=$(curl -s -X POST "$COGNITO_TOKEN_URL" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials" \
  -d "client_id=$COGNITO_CLIENT_ID" \
  -d "client_secret=$COGNITO_CLIENT_SECRET" \
  -d "scope=$COGNITO_SCOPE")

TOKEN=$(echo "$TOKEN_RESPONSE" | jq -r '.access_token')
if [ -z "$TOKEN" ] || [ "$TOKEN" = "null" ]; then
    echo "Failed to get Cognito token"
    echo "Response: $TOKEN_RESPONSE"
    exit 1
fi
echo "Token acquired: ${TOKEN:0:50}..."
AUTH_HEADER="Authorization: Bearer $TOKEN"

# Health check
log_test "Health Check"
if curl -sf "$BASE_URL/health_check" > /dev/null; then
    log_pass "Server is healthy"
else
    echo "Server not responding at $BASE_URL"
    exit 1
fi

# ------------------------------------------------------------------------------
# HAPPY PATH TESTS
# ------------------------------------------------------------------------------

log_test "TEST 1: Active SUB contractor returns complete data"
# Alex Hutchinson - Active YZER contractor, type=SUB
# Expected: 200 with of_id, names, email, address, status=1, type=subcontractor
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
if echo "$RESP" | jq -e '.id == "8890386a-c471-4359-4437-08dcc8ffcfff"' > /dev/null && \
   echo "$RESP" | jq -e '.first_name == "Alex"' > /dev/null && \
   echo "$RESP" | jq -e '.type == "subcontractor"' > /dev/null && \
   echo "$RESP" | jq -e '.status == 1' > /dev/null; then
    log_pass "SUB contractor returns correct data"
    echo "  of_id: $(echo "$RESP" | jq -r '.of_id')"
    echo "  name: $(echo "$RESP" | jq -r '.first_name + " " + .last_name')"
    echo "  type: $(echo "$RESP" | jq -r '.type')"
else
    log_fail "SUB contractor data incorrect"
    echo "$RESP" | jq '{id, first_name, type, status}'
fi

log_test "TEST 2: MASTER contractor returns own GUID as master_contractor_id"
# Quantez Black - type=MASTER
# Expected: type=master, tin populated, master_contractor_id = own GUID
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/b364b671-bb78-4a3e-3580-08daf809d09e")
if echo "$RESP" | jq -e '.type == "master"' > /dev/null && \
   echo "$RESP" | jq -e '.tin != null' > /dev/null && \
   echo "$RESP" | jq -e '.master_contractor_id | ascii_downcase == "b364b671-bb78-4a3e-3580-08daf809d09e"' > /dev/null; then
    log_pass "MASTER contractor returns correct data"
    echo "  tin: $(echo "$RESP" | jq -r '.tin')"
    echo "  master_contractor_id: $(echo "$RESP" | jq -r '.master_contractor_id')"
else
    log_fail "MASTER contractor data incorrect"
    echo "$RESP" | jq '{type, tin, master_contractor_id}'
fi

log_test "TEST 3: DIRECT sole proprietor treated as master"
# Essie Shelton - type=DIRECT with is_sole_proprietor=true
# Expected: type=master (not direct), tin populated, master_contractor_id = own GUID
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/c4568657-dd66-47b8-02ee-08d932ce98de")
if echo "$RESP" | jq -e '.type == "master"' > /dev/null && \
   echo "$RESP" | jq -e '.tin != null' > /dev/null; then
    log_pass "DIRECT sole proprietor returns type=master"
    echo "  type: $(echo "$RESP" | jq -r '.type')"
    echo "  tin: $(echo "$RESP" | jq -r '.tin')"
else
    log_fail "DIRECT sole proprietor not treated as master"
    echo "$RESP" | jq '{type, tin, master_contractor_id}'
fi

log_test "TEST 4: SUB contractor has tin=null and master_contractor_id populated"
# Alex Hutchinson - type=SUB
# Expected: tin=null (SUB doesn't have own TIN), master_contractor_id points to master
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
if echo "$RESP" | jq -e '.tin == null' > /dev/null && \
   echo "$RESP" | jq -e '.master_contractor_id != null' > /dev/null; then
    log_pass "SUB contractor has null TIN and master reference"
    echo "  tin: $(echo "$RESP" | jq -r '.tin')"
    echo "  master_contractor_id: $(echo "$RESP" | jq -r '.master_contractor_id')"
else
    log_fail "SUB contractor TIN/master_contractor_id incorrect"
    echo "$RESP" | jq '{tin, master_contractor_id}'
fi

log_test "TEST 5: Contractor with location data"
# Alex Hutchinson - has location assigned via tbl_IC_LOCATIONS
# Expected: location and locations[] populated
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
if echo "$RESP" | jq -e '.location != ""' > /dev/null && \
   echo "$RESP" | jq -e '.locations | length > 0' > /dev/null; then
    log_pass "Contractor has location data"
    echo "  location: $(echo "$RESP" | jq -r '.location')"
    echo "  locations: $(echo "$RESP" | jq -c '.locations')"
else
    log_fail "Contractor missing location data"
    echo "$RESP" | jq '{location, locations}'
fi

# ------------------------------------------------------------------------------
# EDGE CASE TESTS
# ------------------------------------------------------------------------------

log_test "TEST 6: Non-existent GUID returns 404"
# Random valid GUID that doesn't exist in database
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "$AUTH_HEADER" "$BASE_URL/contractors/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee" || true)
if [ "$HTTP_CODE" = "404" ]; then
    log_pass "Non-existent GUID returns 404"
else
    log_fail "Expected 404, got $HTTP_CODE"
fi

log_test "TEST 7: Malformed GUID returns 400"
# Invalid GUID format should fail validation
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "$AUTH_HEADER" "$BASE_URL/contractors/not-a-valid-guid" || true)
if [ "$HTTP_CODE" = "400" ]; then
    log_pass "Malformed GUID returns 400"
else
    log_fail "Expected 400, got $HTTP_CODE"
fi

log_test "TEST 8: Empty GUID returns 400"
# Guid.Empty should be rejected
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "$AUTH_HEADER" "$BASE_URL/contractors/00000000-0000-0000-0000-000000000000" || true)
if [ "$HTTP_CODE" = "400" ]; then
    log_pass "Empty GUID returns 400"
else
    log_fail "Expected 400, got $HTTP_CODE"
fi

# ------------------------------------------------------------------------------
# PII VERIFICATION TESTS
# ------------------------------------------------------------------------------

log_test "TEST 9: SSN returns last 4 digits only (decryption working)"
# Alex Hutchinson - has encrypted SSN in tbl_ICS
# Expected: ssn field contains exactly 4 digits
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
SSN=$(echo "$RESP" | jq -r '.ssn')
if [[ "$SSN" =~ ^[0-9]{4}$ ]]; then
    log_pass "SSN returns 4 digits: $SSN"
else
    log_fail "SSN format incorrect: '$SSN' (expected 4 digits)"
fi

log_test "TEST 10: Drivers license returns last 4 digits"
# Alex Hutchinson - has drivers_license_last4 in party_attributes
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
DL=$(echo "$RESP" | jq -r '.drivers_license_number')
if [[ "$DL" =~ ^[0-9]{4}$ ]] || [ "$DL" = "" ] || [ "$DL" = "null" ]; then
    log_pass "Drivers license format correct: '$DL'"
else
    log_fail "Drivers license format incorrect: '$DL'"
fi

# ------------------------------------------------------------------------------
# DATA INTEGRITY TESTS
# ------------------------------------------------------------------------------

log_test "TEST 11: Address fields populated correctly"
# Alex Hutchinson - has primary address
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
if echo "$RESP" | jq -e '.address1 != ""' > /dev/null && \
   echo "$RESP" | jq -e '.city != ""' > /dev/null && \
   echo "$RESP" | jq -e '.state != ""' > /dev/null; then
    log_pass "Address fields populated"
    echo "  address: $(echo "$RESP" | jq -r '.address1 + ", " + .city + ", " + .state + " " + .postal_code')"
else
    log_fail "Address fields missing"
    echo "$RESP" | jq '{address1, city, state, postal_code}'
fi

log_test "TEST 12: Email populated"
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
EMAIL=$(echo "$RESP" | jq -r '.email')
if [[ "$EMAIL" == *"@"* ]]; then
    log_pass "Email populated: $EMAIL"
else
    log_fail "Email missing or invalid: '$EMAIL'"
fi

log_test "TEST 13: Contracted date populated"
RESP=$(curl -sf -H "$AUTH_HEADER" "$BASE_URL/contractors/8890386a-c471-4359-4437-08dcc8ffcfff")
if echo "$RESP" | jq -e '.contracted_on != null' > /dev/null; then
    log_pass "Contracted date: $(echo "$RESP" | jq -r '.contracted_on')"
else
    log_fail "Contracted date missing"
fi

# ------------------------------------------------------------------------------
# SUMMARY
# ------------------------------------------------------------------------------

echo -e "\n${YELLOW}======================================${NC}"
echo -e "${YELLOW}QA TEST SUMMARY${NC}"
echo -e "${YELLOW}======================================${NC}"
echo -e "${GREEN}Passed: $PASS${NC}"
echo -e "${RED}Failed: $FAIL${NC}"
echo -e "Total:  $((PASS + FAIL))"

if [ $FAIL -eq 0 ]; then
    echo -e "\n${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "\n${RED}Some tests failed.${NC}"
    exit 1
fi
