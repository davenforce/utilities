#!/bin/bash
set -e

# Extract Swagger/OpenAPI specs from running Docker containers
# Usage: ./scripts/extract-swagger-specs.sh [contractors|settlements|all]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SPECS_DIR="$PROJECT_ROOT/project/specs"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}API Factory - Swagger Spec Extractor${NC}"
echo "======================================="
echo ""

# Create specs directory if it doesn't exist
mkdir -p "$SPECS_DIR"

# Function to wait for API to be ready
wait_for_api() {
    local url=$1
    local name=$2
    local max_attempts=30
    local attempt=0

    echo -e "${YELLOW}Waiting for $name to be ready...${NC}"

    while [ $attempt -lt $max_attempts ]; do
        if curl -sf "$url" > /dev/null 2>&1; then
            echo -e "${GREEN}✓ $name is ready${NC}"
            return 0
        fi
        attempt=$((attempt + 1))
        echo -n "."
        sleep 2
    done

    echo -e "${RED}✗ $name failed to start after $max_attempts attempts${NC}"
    return 1
}

# Function to extract swagger spec
extract_spec() {
    local url=$1
    local output_file=$2
    local name=$3

    echo -e "${YELLOW}Extracting $name spec...${NC}"

    if curl -sf "$url" -o "$output_file"; then
        local size=$(du -h "$output_file" | cut -f1)
        echo -e "${GREEN}✓ Saved: $output_file ($size)${NC}"

        # Validate it's valid JSON
        if jq empty "$output_file" 2>/dev/null; then
            echo -e "${GREEN}✓ Valid JSON${NC}"
        else
            echo -e "${RED}✗ Warning: File may not be valid JSON${NC}"
        fi
    else
        echo -e "${RED}✗ Failed to extract $name spec${NC}"
        return 1
    fi
}

# Parse command line argument
TARGET=${1:-all}

case $TARGET in
    contractors|all)
        echo ""
        echo "Starting Contractors API..."
        docker-compose --profile contractors up -d contractors-api

        if wait_for_api "http://localhost:5001/swagger/v1/swagger.json" "Contractors API"; then
            extract_spec \
                "http://localhost:5001/swagger/v1/swagger.json" \
                "$SPECS_DIR/contractors-api.json" \
                "Contractors API"
        fi

        if [ "$TARGET" != "all" ]; then
            docker-compose --profile contractors down
        fi
        ;;
esac

case $TARGET in
    settlements|all)
        echo ""
        echo "Starting Settlements API..."
        docker-compose --profile settlements up -d settlements-api

        if wait_for_api "http://localhost:5002/swagger/v1/swagger.json" "Settlements API"; then
            extract_spec \
                "http://localhost:5002/swagger/v1/swagger.json" \
                "$SPECS_DIR/settlements-api.json" \
                "Settlements API"
        fi

        if [ "$TARGET" != "all" ]; then
            docker-compose --profile settlements down
        fi
        ;;
esac

case $TARGET in
    integrations|all)
        echo ""
        echo "Starting Integrations API..."
        docker-compose --profile integrations up -d integrations-api

        if wait_for_api "http://localhost:4001/api/swagger" "Integrations API"; then
            extract_spec \
                "http://localhost:4001/api/swagger" \
                "$SPECS_DIR/integrations-api-runtime.json" \
                "Integrations API"
        fi

        if [ "$TARGET" != "all" ]; then
            docker-compose --profile integrations down
        fi
        ;;
esac

case $TARGET in
    webhooks|all)
        echo ""
        echo "Starting Webhooks API..."
        docker-compose --profile webhooks up -d webhooks-api

        if wait_for_api "http://localhost:4002/api/swagger" "Webhooks API"; then
            extract_spec \
                "http://localhost:4002/api/swagger" \
                "$SPECS_DIR/webhooks-api-runtime.json" \
                "Webhooks API"
        fi

        if [ "$TARGET" != "all" ]; then
            docker-compose --profile webhooks down
        fi
        ;;
esac

# Shutdown all services if we started all
if [ "$TARGET" = "all" ]; then
    echo ""
    echo -e "${YELLOW}Stopping all services...${NC}"
    docker-compose --profile all down
fi

echo ""
echo "======================================="
echo -e "${GREEN}Extraction complete!${NC}"
echo ""
echo "Specs saved to: $SPECS_DIR"
ls -lh "$SPECS_DIR"/*.json 2>/dev/null || echo "No specs found"
