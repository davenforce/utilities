#!/bin/bash
# QA Tests for ENG-24550: GET /contractors/{contractor_id}/deposit-options
# Run against local dev server (http://localhost:5173)
#
# Prerequisites:
#   1. Local databases seeded: cd OforceMacroServices/tools/QASeeder && dotnet run
#   2. API running: cd OforceMacroServices/Servers/API && dotnet run
#   3. Cognito creds in project/secrets/appsettings.Development.json
set -euo pipefail

API_BASE="${1:-http://localhost:5173}"
PASS=0
FAIL=0
SKIP=0
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
FACTORY_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# Handle running from factory root vs qa directory
if [ ! -f "$FACTORY_ROOT/scripts/get-cognito-token.sh" ]; then
    FACTORY_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
fi
FIXTURES_DIR="/Users/johndavenport/Documents/github/OforceMacroServices/Tests/APITest/Fixtures/Data/contractor-deposit-options"

echo "=== ENG-24550 QA: GET /contractors/{id}/deposit-options ==="
echo ""

# Get Cognito token
echo "--- Auth ---"
TOKEN=$(bash "$FACTORY_ROOT/scripts/get-cognito-token.sh")
AUTH="-H \"Authorization: Bearer $TOKEN\""
echo "  ✓ Cognito token acquired"
echo ""

# Health check
echo "--- Health Check ---"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$API_BASE/health_check")
if [ "$HTTP_CODE" != "200" ]; then
    echo "FATAL: API not running at $API_BASE (got $HTTP_CODE)"
    exit 1
fi
echo "  ✓ API healthy"
echo ""

# ── Recorded Scenarios ──────────────────────────────────────────────────
echo "--- Recorded Scenarios ($(ls "$FIXTURES_DIR"/*.json 2>/dev/null | wc -l | tr -d ' ') fixtures) ---"

for fixture in "$FIXTURES_DIR"/*.json; do
    fname=$(basename "$fixture")
    guid=$(python3 -c "import json; print(json.load(open('$fixture'))['metadata']['entityId'])")
    expected_count=$(python3 -c "import json; print(len(json.load(open('$fixture'))['expectedResponse']))")

    response=$(curl -s -w "\n%{http_code}" -H "Authorization: Bearer $TOKEN" "$API_BASE/contractors/$guid/deposit-options")
    http_code=$(echo "$response" | tail -1)
    body=$(echo "$response" | sed '$d')

    if [ "$http_code" != "200" ]; then
        echo "  ✗ $fname — HTTP $http_code (expected 200)"
        FAIL=$((FAIL+1))
        continue
    fi

    actual_count=$(echo "$body" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
    if [ "$actual_count" != "$expected_count" ]; then
        echo "  ✗ $fname — array length $actual_count (expected $expected_count)"
        FAIL=$((FAIL+1))
        continue
    fi

    # Spot check: verify clientId matches
    actual_client=$(echo "$body" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d[0].get('client_id',0) if d else 0)" 2>/dev/null)
    expected_client=$(python3 -c "import json; d=json.load(open('$fixture'))['expectedResponse']; print(d[0].get('clientId',0) if d else 0)")
    if [ "$actual_client" != "$expected_client" ]; then
        echo "  ✗ $fname — client_id=$actual_client (expected $expected_client)"
        FAIL=$((FAIL+1))
        continue
    fi

    echo "  ✓ $fname — 200, $actual_count item(s), client=$actual_client"
    PASS=$((PASS+1))
done

echo ""
echo "Scenarios: $PASS passed, $FAIL failed"
echo ""

# ── Exploratory Tests ───────────────────────────────────────────────────
echo "--- Exploratory Tests ---"

# 404 for non-existent GUID
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" "$API_BASE/contractors/00000000-0000-0000-0000-000000000001/deposit-options")
if [ "$HTTP_CODE" = "404" ]; then
    echo "  ✓ 404 for non-existent GUID"
    PASS=$((PASS+1))
else
    echo "  ✗ Non-existent GUID returned $HTTP_CODE (expected 404)"
    FAIL=$((FAIL+1))
fi

# 400 for empty GUID
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $TOKEN" "$API_BASE/contractors/00000000-0000-0000-0000-000000000000/deposit-options")
if [ "$HTTP_CODE" = "400" ] || [ "$HTTP_CODE" = "404" ]; then
    echo "  ✓ Empty GUID returns $HTTP_CODE"
    PASS=$((PASS+1))
else
    echo "  ✗ Empty GUID returned $HTTP_CODE (expected 400 or 404)"
    FAIL=$((FAIL+1))
fi

# Response is JSON array
FIRST_GUID=$(python3 -c "import json,os; f=sorted(os.listdir('$FIXTURES_DIR'))[0]; print(json.load(open(os.path.join('$FIXTURES_DIR',f)))['metadata']['entityId'])")
BODY=$(curl -s -H "Authorization: Bearer $TOKEN" "$API_BASE/contractors/$FIRST_GUID/deposit-options")
IS_ARRAY=$(echo "$BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print('yes' if isinstance(d, list) else 'no')" 2>/dev/null || echo "no")
if [ "$IS_ARRAY" = "yes" ]; then
    echo "  ✓ Response is JSON array"
    PASS=$((PASS+1))
else
    echo "  ✗ Response is not a JSON array"
    FAIL=$((FAIL+1))
fi

# snake_case field names
HAS_SNAKE=$(echo "$BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print('yes' if d and 'client_id' in d[0] else 'no')" 2>/dev/null || echo "no")
if [ "$HAS_SNAKE" = "yes" ]; then
    echo "  ✓ Response uses snake_case field names"
    PASS=$((PASS+1))
else
    echo "  ✗ Response does not use snake_case"
    FAIL=$((FAIL+1))
fi

# All 21 fields present
FIELD_COUNT=$(echo "$BODY" | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d[0].keys()) if d else 0)" 2>/dev/null || echo "0")
if [ "$FIELD_COUNT" -ge "21" ]; then
    echo "  ✓ Response has $FIELD_COUNT fields (≥21 expected)"
    PASS=$((PASS+1))
else
    echo "  ✗ Response has $FIELD_COUNT fields (expected ≥21)"
    FAIL=$((FAIL+1))
fi

# Performance: response time
TIME=$(curl -s -o /dev/null -w "%{time_total}" -H "Authorization: Bearer $TOKEN" "$API_BASE/contractors/$FIRST_GUID/deposit-options")
TIME_MS=$(python3 -c "print(int(float('$TIME') * 1000))")
if [ "$TIME_MS" -lt "2000" ]; then
    echo "  ✓ Response time: ${TIME_MS}ms (<2000ms)"
    PASS=$((PASS+1))
else
    echo "  ✗ Response time: ${TIME_MS}ms (>2000ms)"
    FAIL=$((FAIL+1))
fi

echo ""
echo "=== RESULTS ==="
echo "Total: $((PASS+FAIL)) tests"
echo "Passed: $PASS"
echo "Failed: $FAIL"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "QA FAILED"
    exit 1
else
    echo ""
    echo "QA PASSED ✓"
fi
