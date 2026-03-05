#!/bin/bash
set -e

# Extract Swagger from .NET DLLs without starting the API
# This bypasses the need for database/OAuth configuration

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Extracting Contractors API Swagger from DLL${NC}"

# Build the Docker image (which builds the DLL)
echo -e "${YELLOW}Building Docker image...${NC}"
docker build \
  --platform linux/amd64 \
  -t contractors-api-builder \
  -f Dockerfile.contractors \
  ../api.contractors

# Create a temporary container and copy the DLL out
echo -e "${YELLOW}Copying DLL from image...${NC}"
CONTAINER_ID=$(docker create contractors-api-builder)
docker cp "$CONTAINER_ID:/app/out" ./temp-dll-output
docker rm "$CONTAINER_ID"

# Check if swagger.json already exists in the output (some APIs generate it during build)
if [ -f "./temp-dll-output/swagger.json" ]; then
    echo -e "${GREEN}✓ Found swagger.json in build output${NC}"
    cp ./temp-dll-output/swagger.json ./project/specs/contractors-api.json
    rm -rf ./temp-dll-output
    ls -lh ./project/specs/contractors-api.json
    exit 0
fi

echo -e "${YELLOW}swagger.json not in build output, checking runtime swagger generation...${NC}"
echo -e "${YELLOW}Note: Contractors API requires OAuth config to start.${NC}"
echo -e "${YELLOW}For now, you may need to:${NC}"
echo -e "${YELLOW}1. Fetch from UAT: curl https://contractors-api.uat.oforce.com/swagger/v1/swagger.json${NC}"
echo -e "${YELLOW}2. Or add minimal OAuth config to docker-compose.yml${NC}"

rm -rf ./temp-dll-output
