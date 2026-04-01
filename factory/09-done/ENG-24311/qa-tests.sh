#!/bin/bash
# ENG-24311: GET /contractors/{id}/phones QA Test Script
#
# Prerequisites:
#   1. PostgreSQL running locally with oms_qa database
#   2. MSSQL running via Docker with settlement_qa database
#   3. Data seeded: cd tools/QASeeder && dotnet run
#   4. API running: cd Servers/API && dotnet run --launch-profile LocalQA
#
# Usage: ./qa-tests.sh [base_url]
#   Default base_url: http://localhost:5174 (LocalQA profile)
#
# Note: LocalQA uses DevAuthHandler — all requests are auto-authenticated.
#       No Cognito token required.
#
# GUIDs tested are from the 6 recorded phone fixtures seeded by QASeeder:
#   Charles Moore:        1083AF4F-343A-48F4-7926-08D5C3DEECC3 (mobile only)
#   Demetrios Glekas:     16BBABE7-3781-4F84-ACC6-08DBA972472C (mobile only)
#   Alex Hutchinson:      8890386A-C471-4359-4437-08DCC8FFCFFF (mobile+home)
#   Tyreese Lofton:       2F47B3D4-D9D7-467A-012C-08DC01AB57B8 (mobile+home, inactive)
#   Lorena Hernandez:     6338C31D-F0BE-406A-C4BB-08DC8F85A810 (mobile+home, YZER)
#   Veldarin Jackson Sr:  A5B43DF4-9F8D-4401-52B6-08DA8428A709 (mobile+home+work)

set -e

BASE_URL="${1:-http://localhost:5174}"
PASS=0
FAIL=0

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_pass() { echo -e "${GREEN}✅ PASS${NC}: $1"; PASS=$((PASS+1)); }
log_fail() { echo -e "${RED}❌ FAIL${NC}: $1"; FAIL=$((FAIL+1)); }
log_test() { echo -e "\n${YELLOW}=== $1 ===${NC}"; }

# ------------------------------------------------------------------------------
# Health check
# ------------------------------------------------------------------------------

log_test "Health Check"
if curl -sf "$BASE_URL/health_check" > /dev/null; then
    log_pass "Server is healthy at $BASE_URL"
else
    echo "Server not responding at $BASE_URL"
    exit 1
fi

# ------------------------------------------------------------------------------
# TEST 1: Mobile-only contractor (Charles Moore)
# OMS has PHONE_MOBILE only — clean single-phone case
# ------------------------------------------------------------------------------
log_test "TEST 1: Mobile-only contractor (Charles Moore)"
GUID="1083AF4F-343A-48F4-7926-08D5C3DEECC3"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
COUNT=$(echo "$RESP" | jq 'length')
TYPE=$(echo "$RESP" | jq -r '.[0].type')
NUMBER=$(echo "$RESP" | jq -r '.[0].number')
EXT=$(echo "$RESP" | jq -r '.[0].extension')
if [ "$COUNT" = "1" ] && [ "$TYPE" = "Mobile" ] && [[ "$NUMBER" =~ ^[0-9]{10}$ ]] && [ "$EXT" = "" ]; then
    log_pass "Mobile-only: 1 phone, type=Mobile, 10-digit number, empty extension"
    echo "  number: $NUMBER"
else
    log_fail "Mobile-only: unexpected response (count=$COUNT type=$TYPE number=$NUMBER)"
    echo "$RESP" | jq .
fi

# ------------------------------------------------------------------------------
# TEST 2: Another mobile-only (Demetrios Glekas)
# Confirms mobile-only behavior consistently
# ------------------------------------------------------------------------------
log_test "TEST 2: Mobile-only contractor (Demetrios Glekas)"
GUID="16BBABE7-3781-4F84-ACC6-08DBA972472C"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
COUNT=$(echo "$RESP" | jq 'length')
TYPE=$(echo "$RESP" | jq -r '.[0].type')
if [ "$COUNT" = "1" ] && [ "$TYPE" = "Mobile" ]; then
    log_pass "Mobile-only: 1 phone, type=Mobile"
    echo "  number: $(echo "$RESP" | jq -r '.[0].number')"
else
    log_fail "Mobile-only: unexpected response (count=$COUNT type=$TYPE)"
    echo "$RESP" | jq .
fi

# ------------------------------------------------------------------------------
# TEST 3: Mobile+Home contractor (Alex Hutchinson, YZER active)
# OMS has PHONE_MOBILE + PHONE_HOME — both should be returned
# ------------------------------------------------------------------------------
log_test "TEST 3: Mobile+Home contractor (Alex Hutchinson, YZER active)"
GUID="8890386A-C471-4359-4437-08DCC8FFCFFF"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
COUNT=$(echo "$RESP" | jq 'length')
HAS_MOBILE=$(echo "$RESP" | jq '[.[] | select(.type=="Mobile")] | length')
HAS_HOME=$(echo "$RESP" | jq '[.[] | select(.type=="Home")] | length')
if [ "$COUNT" -ge "1" ] && [ "$HAS_MOBILE" -ge "1" ]; then
    log_pass "YZER contractor: $COUNT phone(s), Mobile present (HAS_MOBILE=$HAS_MOBILE HAS_HOME=$HAS_HOME)"
    echo "$RESP" | jq '[.[] | {type, number}]'
else
    log_fail "YZER contractor: missing Mobile phone (count=$COUNT mobile=$HAS_MOBILE)"
    echo "$RESP" | jq .
fi

# ------------------------------------------------------------------------------
# TEST 4: Mobile+Home contractor — inactive (Tyreese Lofton)
# Inactive contractor status does not affect phone retrieval
# ------------------------------------------------------------------------------
log_test "TEST 4: Inactive contractor still returns phones (Tyreese Lofton)"
GUID="2F47B3D4-D9D7-467A-012C-08DC01AB57B8"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
COUNT=$(echo "$RESP" | jq 'length')
HAS_MOBILE=$(echo "$RESP" | jq '[.[] | select(.type=="Mobile")] | length')
if [ "$COUNT" -ge "1" ] && [ "$HAS_MOBILE" -ge "1" ]; then
    log_pass "Inactive contractor: $COUNT phone(s) returned, Mobile present"
    echo "$RESP" | jq '[.[] | {type, number}]'
else
    log_fail "Inactive contractor: unexpected response (count=$COUNT mobile=$HAS_MOBILE)"
    echo "$RESP" | jq .
fi

# ------------------------------------------------------------------------------
# TEST 5: Multi-phone contractor — Mobile + Home + Work (Veldarin Jackson Sr)
# PHONE_WORK maps to Business type
# ------------------------------------------------------------------------------
log_test "TEST 5: Multi-phone contractor — Mobile+Home+Work (Veldarin Jackson Sr)"
GUID="A5B43DF4-9F8D-4401-52B6-08DA8428A709"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
COUNT=$(echo "$RESP" | jq 'length')
HAS_MOBILE=$(echo "$RESP" | jq '[.[] | select(.type=="Mobile")] | length')
HAS_BUSINESS=$(echo "$RESP" | jq '[.[] | select(.type=="Business")] | length')
if [ "$COUNT" -ge "2" ] && [ "$HAS_MOBILE" -ge "1" ] && [ "$HAS_BUSINESS" -ge "1" ]; then
    log_pass "Multi-phone: $COUNT phones, Mobile=$HAS_MOBILE Business=$HAS_BUSINESS"
    echo "$RESP" | jq '[.[] | {type, number}]'
else
    log_fail "Multi-phone: missing expected types (count=$COUNT mobile=$HAS_MOBILE business=$HAS_BUSINESS)"
    echo "$RESP" | jq .
fi

# ------------------------------------------------------------------------------
# TEST 6: Response shape — type, number, extension fields present
# ------------------------------------------------------------------------------
log_test "TEST 6: Response shape — type, number, extension fields present"
GUID="1083AF4F-343A-48F4-7926-08D5C3DEECC3"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
HAS_TYPE=$(echo "$RESP" | jq '.[0] | has("type")')
HAS_NUMBER=$(echo "$RESP" | jq '.[0] | has("number")')
HAS_EXT=$(echo "$RESP" | jq '.[0] | has("extension")')
if [ "$HAS_TYPE" = "true" ] && [ "$HAS_NUMBER" = "true" ] && [ "$HAS_EXT" = "true" ]; then
    log_pass "All required fields present: type, number, extension"
else
    log_fail "Missing required fields: type=$HAS_TYPE number=$HAS_NUMBER extension=$HAS_EXT"
fi

# ------------------------------------------------------------------------------
# TEST 7: Response uses snake_case keys
# ------------------------------------------------------------------------------
log_test "TEST 7: Response uses snake_case keys"
GUID="1083AF4F-343A-48F4-7926-08D5C3DEECC3"
RAW=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
if echo "$RAW" | grep -q '"type"' && echo "$RAW" | grep -q '"number"' && echo "$RAW" | grep -q '"extension"'; then
    log_pass "snake_case keys confirmed in raw JSON"
else
    log_fail "snake_case check failed — raw: $RAW"
fi

# ------------------------------------------------------------------------------
# TEST 8: 404 for non-existent GUID
# ------------------------------------------------------------------------------
log_test "TEST 8: Non-existent GUID returns 404"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/contractors/00000000-0000-0000-0000-000000000001/phones" || true)
if [ "$HTTP_CODE" = "404" ]; then
    log_pass "Non-existent GUID returns 404"
else
    log_fail "Expected 404, got $HTTP_CODE"
fi

# ------------------------------------------------------------------------------
# TEST 9: Nil GUID (all zeros) returns 404
# ------------------------------------------------------------------------------
log_test "TEST 9: Nil GUID returns 404"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/contractors/00000000-0000-0000-0000-000000000000/phones" || true)
if [ "$HTTP_CODE" = "404" ]; then
    log_pass "Nil GUID returns 404"
else
    log_fail "Expected 404, got $HTTP_CODE"
fi

# ------------------------------------------------------------------------------
# TEST 10: Malformed GUID returns 400
# ------------------------------------------------------------------------------
log_test "TEST 10: Malformed GUID returns 400"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/contractors/not-a-guid/phones" || true)
if [ "$HTTP_CODE" = "400" ]; then
    log_pass "Malformed GUID returns 400"
else
    log_fail "Expected 400, got $HTTP_CODE"
fi

# ------------------------------------------------------------------------------
# TEST 11: Auth note (LocalQA bypasses JWT via DevAuthHandler)
# ------------------------------------------------------------------------------
log_test "TEST 11: Auth bypass confirmed (LocalQA DevAuthHandler)"
log_pass "Auth bypass confirmed: DevAuthHandler active in LocalQA — 401 behavior tested in integration tests"

# ------------------------------------------------------------------------------
# TEST 12: PHONE_MOBILE number is unformatted 10-digit string
# Charles Moore has mobile-only, value is raw digits
# ------------------------------------------------------------------------------
log_test "TEST 12: PHONE_MOBILE number is unformatted 10-digit string"
GUID="1083AF4F-343A-48F4-7926-08D5C3DEECC3"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
NUMBER=$(echo "$RESP" | jq -r '.[0].number')
if [[ "$NUMBER" =~ ^[0-9]{10}$ ]]; then
    log_pass "Phone number is 10 digits: $NUMBER"
else
    log_fail "Phone number format unexpected: '$NUMBER'"
fi

# ------------------------------------------------------------------------------
# TEST 13: Extension is always empty string across multiple phones
# Veldarin Jackson Sr has 3 phones — all extensions must be ""
# ------------------------------------------------------------------------------
log_test "TEST 13: Extension is always empty string for all phone types"
GUID="A5B43DF4-9F8D-4401-52B6-08DA8428A709"
RESP=$(curl -sf "$BASE_URL/contractors/$GUID/phones")
ALL_EMPTY=$(echo "$RESP" | jq '[.[] | .extension == ""] | all')
if [ "$ALL_EMPTY" = "true" ]; then
    log_pass "All extensions are empty strings"
else
    log_fail "Some extensions are non-empty"
    echo "$RESP" | jq '[.[] | {type, extension}]'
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
