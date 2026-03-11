#!/bin/bash
set -e

echo "=== UAT Fixture Recording Workflow ==="
echo ""

# Load UAT environment variables
if [ -f "../api.contractors/.env.local" ]; then
    echo "✓ Loading UAT credentials from api.contractors/.env.local"
    export $(cat ../api.contractors/.env.local | grep -v '^#' | xargs)
else
    echo "❌ .env.local not found in api.contractors/"
    exit 1
fi

echo ""
echo "Step 1: Starting api.contractors locally with UAT databases..."
echo "----------------------------------------"

# Start api.contractors in background
cd ../api.contractors
ASPNETCORE_ENVIRONMENT=UAT \
    contractors__database__connection="Server=${SQLSERVER_UAT_HOST};Database=contractors_uat;User Id=${SQLSERVER_UAT_USERNAME};Password=${SQLSERVER_UAT_PASSWORD};MultipleActiveResultSets=true;TrustServerCertificate=${SQLSERVER_UAT_TRUST_SERVER_CERTIFICATE};" \
    api__database__connection="Server=${SQLSERVER_UAT_HOST};Database=${SQLSERVER_UAT_DATABASE};User Id=${SQLSERVER_UAT_USERNAME};Password=${SQLSERVER_UAT_PASSWORD};MultipleActiveResultSets=true;TrustServerCertificate=${SQLSERVER_UAT_TRUST_SERVER_CERTIFICATE};" \
    icm__database__connection="Server=${SQLSERVER_UAT_HOST};Database=icm_uat;User Id=${SQLSERVER_UAT_USERNAME};Password=${SQLSERVER_UAT_PASSWORD};MultipleActiveResultSets=true;TrustServerCertificate=${SQLSERVER_UAT_TRUST_SERVER_CERTIFICATE};" \
    dotnet run --project src/Api.Contractors/Api.Contractors.csproj &

API_PID=$!
echo "✓ API started (PID: $API_PID)"

# Wait for API to be ready
echo ""
echo "Waiting for API to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:5000/health > /dev/null 2>&1 || \
       curl -s http://localhost:5000 > /dev/null 2>&1; then
        echo "✓ API is ready!"
        break
    fi

    if [ $i -eq 30 ]; then
        echo "❌ API failed to start within 30 seconds"
        kill $API_PID 2>/dev/null || true
        exit 1
    fi

    echo "  Waiting... ($i/30)"
    sleep 1
done

echo ""
echo "Step 2: Recording fixtures..."
echo "----------------------------------------"

# Run the recorder
cd ../api_factory/tools/FixtureRecorder
dotnet run

RECORDER_EXIT=$?

echo ""
echo "Step 3: Cleanup..."
echo "----------------------------------------"

# Stop the API
echo "Stopping api.contractors..."
kill $API_PID 2>/dev/null || true
wait $API_PID 2>/dev/null || true
echo "✓ API stopped"

echo ""
if [ $RECORDER_EXIT -eq 0 ]; then
    echo "✅ Recording complete! Check fixtures/recorded/yzer/contractors/phones/"
    exit 0
else
    echo "❌ Recording failed"
    exit $RECORDER_EXIT
fi
