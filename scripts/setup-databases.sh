#!/bin/bash
set -e

# Setup development databases for local testing
# Creates necessary databases and tables for APIs

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}API Factory - Database Setup${NC}"
echo "======================================"
echo ""

# Start database containers
echo -e "${YELLOW}Starting database containers...${NC}"
docker-compose up -d mssql postgres

# Wait for databases to be ready
echo -e "${YELLOW}Waiting for MSSQL to be ready...${NC}"
timeout 60 bash -c 'until docker-compose exec -T mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "DevPassword123!" -C -Q "SELECT 1" > /dev/null 2>&1; do sleep 2; done' || {
    echo -e "${RED}✗ MSSQL failed to start${NC}"
    exit 1
}
echo -e "${GREEN}✓ MSSQL ready${NC}"

echo -e "${YELLOW}Waiting for PostgreSQL to be ready...${NC}"
timeout 60 bash -c 'until docker-compose exec -T postgres pg_isready -U postgres > /dev/null 2>&1; do sleep 2; done' || {
    echo -e "${RED}✗ PostgreSQL failed to start${NC}"
    exit 1
}
echo -e "${GREEN}✓ PostgreSQL ready${NC}"

# Create MSSQL databases
echo ""
echo -e "${YELLOW}Creating MSSQL databases...${NC}"

docker-compose exec -T mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "DevPassword123!" -C -Q "
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'contractors_dev')
BEGIN
    CREATE DATABASE contractors_dev;
    PRINT 'Created contractors_dev database';
END
ELSE
BEGIN
    PRINT 'contractors_dev database already exists';
END
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'settlements_dev')
BEGIN
    CREATE DATABASE settlements_dev;
    PRINT 'Created settlements_dev database';
END
ELSE
BEGIN
    PRINT 'settlements_dev database already exists';
END
GO
"

echo -e "${GREEN}✓ MSSQL databases created${NC}"

# Create PostgreSQL databases
echo ""
echo -e "${YELLOW}Creating PostgreSQL databases...${NC}"

docker-compose exec -T postgres psql -U postgres -c "
SELECT 'CREATE DATABASE integrations_dev'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'integrations_dev')
\gexec
"

docker-compose exec -T postgres psql -U postgres -c "
SELECT 'CREATE DATABASE webhooks_dev'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'integrations_dev')
\gexec
"

echo -e "${GREEN}✓ PostgreSQL databases created${NC}"

# Summary
echo ""
echo "======================================"
echo -e "${GREEN}Database setup complete!${NC}"
echo ""
echo "Connection strings:"
echo ""
echo "MSSQL (contractors, settlements):"
echo "  Server=localhost,1433;Database=contractors_dev;User Id=sa;Password=DevPassword123!;TrustServerCertificate=True;"
echo ""
echo "PostgreSQL (integrations, webhooks, settlements):"
echo "  Host=localhost;Port=5432;Database=settlements_dev;Username=postgres;Password=DevPassword123!;"
echo ""
echo "Adminer (database UI):"
echo "  http://localhost:8080"
echo "  Server: mssql or postgres"
echo "  Username: sa (mssql) or postgres (postgres)"
echo "  Password: DevPassword123!"
echo ""
echo "To start adminer: docker-compose --profile tools up -d adminer"
