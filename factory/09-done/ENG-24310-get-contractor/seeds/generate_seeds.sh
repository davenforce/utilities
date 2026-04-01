#!/bin/bash
# Generate SQL seed scripts from fixture data

FIXTURES_DIR="$1"
OUTPUT_DIR="$(dirname "$0")"

if [ -z "$FIXTURES_DIR" ]; then
  echo "Usage: $0 <fixtures-directory>"
  echo "Example: $0 /path/to/Tests/APITest/Fixtures/Data"
  exit 1
fi

echo "-- OMS PostgreSQL Seeds" > "$OUTPUT_DIR/oms_seed.sql"
echo "-- Generated from fixture recordings" >> "$OUTPUT_DIR/oms_seed.sql"
echo "-- $(date)" >> "$OUTPUT_DIR/oms_seed.sql"
echo "" >> "$OUTPUT_DIR/oms_seed.sql"

echo "-- Settlement SQL Server Seeds" > "$OUTPUT_DIR/settlement_seed.sql"
echo "-- Generated from fixture recordings" >> "$OUTPUT_DIR/settlement_seed.sql"
echo "-- $(date)" >> "$OUTPUT_DIR/settlement_seed.sql"
echo "" >> "$OUTPUT_DIR/settlement_seed.sql"

for fixture in "$FIXTURES_DIR"/*.json; do
  echo "Processing: $(basename "$fixture")"
  
  # Extract contractor GUID
  GUID=$(jq -r '.metadata.entityId' "$fixture")
  
  # Extract tbl_ICS data for Settlement
  jq -r --arg guid "$GUID" '
    .databaseState.tblIc | 
    "INSERT INTO tbl_ICS (CONTRACTOR_GUID, FNAME, LNAME, EMAIL, SSN, ADDR1, ADDR2, CITY, STATE, ZIP, CELL_PHONE, CLIENT_ID, STATUS, IC_TYPE, CONTRACTED, ROLLUP_ID) VALUES (" +
    "'"'"'\($guid)'"'"', " +
    "'"'"'\(.fName // "")'"'"', " +
    "'"'"'\(.lName // "")'"'"', " +
    "'"'"'\(.email // "")'"'"', " +
    "'"'"'\(.ssn // "")'"'"', " +
    "'"'"'\(.addr1 // "")'"'"', " +
    "'"'"'\(.addr2 // "")'"'"', " +
    "'"'"'\(.city // "")'"'"', " +
    "'"'"'\(.state // "")'"'"', " +
    "'"'"'\(.zip // "")'"'"', " +
    "'"'"'\(.cellPhone // "")'"'"', " +
    "\(.clientId // 0), " +
    "\(.status // 1), " +
    "\(.icType // 1), " +
    "'"'"'\(.contracted // "2020-01-01")'"'"', " +
    "\(.rollupId // 0)" +
    ");"
  ' "$fixture" >> "$OUTPUT_DIR/settlement_seed.sql"
  
  # Extract party data for OMS
  PARTY_ID=$(jq -r '.databaseState.party.id' "$fixture")
  jq -r --arg partyId "$PARTY_ID" '
    .databaseState.party |
    "INSERT INTO party (id, party_type, status, created_at, updated_at) VALUES (" +
    "'"'"'\($partyId)'"'"', " +
    "'"'"'\(.partyType // "INDIVIDUAL")'"'"', " +
    "'"'"'\(.status // "ACTIVE")'"'"', " +
    "NOW(), NOW());"
  ' "$fixture" >> "$OUTPUT_DIR/oms_seed.sql"
  
  # Extract xwalk_bridge
  jq -r --arg partyId "$PARTY_ID" '
    .databaseState.xwalkBridge[] |
    "INSERT INTO xwalk_bridge (party_id, id_type, external_id, status) VALUES (" +
    "'"'"'\($partyId)'"'"', " +
    "'"'"'\(.idType)'"'"', " +
    "'"'"'\(.externalId)'"'"', " +
    "'"'"'ACTIVE'"'"');"
  ' "$fixture" >> "$OUTPUT_DIR/oms_seed.sql"
  
  # Extract addresses
  jq -r --arg partyId "$PARTY_ID" '
    .databaseState.addresses[]? |
    "INSERT INTO party_address (party_id, line1, line2, city, state, postal_code, country, is_primary, status) VALUES (" +
    "'"'"'\($partyId)'"'"', " +
    "'"'"'\(.line1 // "")'"'"', " +
    "'"'"'\(.line2 // "")'"'"', " +
    "'"'"'\(.city // "")'"'"', " +
    "'"'"'\(.state // "")'"'"', " +
    "'"'"'\(.postalCode // "")'"'"', " +
    "'"'"'\(.country // "US")'"'"', " +
    "\(.isPrimary // false), " +
    "'"'"'\(.status // "ACTIVE")'"'"');"
  ' "$fixture" >> "$OUTPUT_DIR/oms_seed.sql" 2>/dev/null
  
  echo "" >> "$OUTPUT_DIR/oms_seed.sql"
  echo "" >> "$OUTPUT_DIR/settlement_seed.sql"
done

echo "Generated:"
echo "  - $OUTPUT_DIR/oms_seed.sql"
echo "  - $OUTPUT_DIR/settlement_seed.sql"
