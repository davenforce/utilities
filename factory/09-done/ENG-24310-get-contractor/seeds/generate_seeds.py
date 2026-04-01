#!/usr/bin/env python3
"""
Generate SQL seed scripts from fixture recordings.
Creates INSERT statements for both Settlement (MSSQL) and OMS (PostgreSQL).
"""

import json
import os
import sys
from pathlib import Path
from datetime import datetime

def escape_sql(value, dialect='postgres'):
    """Escape a value for SQL insertion."""
    if value is None:
        return 'NULL'
    if isinstance(value, bool):
        return 'TRUE' if value else 'FALSE'
    if isinstance(value, (int, float)):
        return str(value)
    # Escape single quotes
    escaped = str(value).replace("'", "''")
    return f"'{escaped}'"

def generate_settlement_seed(fixture_data, out_file):
    """Generate Settlement SQL Server INSERT statements."""
    db = fixture_data.get('databaseState', {})
    tbl_ic = db.get('tblIc', {})
    ic_locations = db.get('icLocations', [])
    locations = db.get('locations', [])

    if not tbl_ic:
        return

    # tbl_ICS INSERT
    out_file.write(f"""
-- Contractor: {tbl_ic.get('firstName', '')} {tbl_ic.get('lastName', '')}
INSERT INTO tbl_ICS (ID, SID, CONTRACTOR_GUID, CLIENT_ID, HOME_CLIENT_ID, IC_STATUS,
    CONTRACT_DATE, TERMINATION_DATE, FNAME, LNAME, EMAIL, SSN, MODIFIED_ON)
VALUES (
    {escape_sql(tbl_ic.get('id'))},
    {escape_sql(tbl_ic.get('sid'))},
    {escape_sql(tbl_ic.get('contractorGuid'))},
    {escape_sql(tbl_ic.get('clientId'))},
    {escape_sql(tbl_ic.get('homeClientId'))},
    {escape_sql(tbl_ic.get('icStatus'))},
    {escape_sql(tbl_ic.get('contractDate'))},
    {escape_sql(tbl_ic.get('terminationDate'))},
    {escape_sql(tbl_ic.get('firstName'))},
    {escape_sql(tbl_ic.get('lastName'))},
    {escape_sql(tbl_ic.get('email'))},
    {escape_sql(tbl_ic.get('ssn'))},
    {escape_sql(tbl_ic.get('modifiedOn'))}
);
""")

    # tbl_ICLocation INSERTs
    for loc in ic_locations:
        out_file.write(f"""INSERT INTO tbl_ICLocation (ID, FK_IC, FK_CLIENT, ADDR1, ADDR2, CITY, STATE, ZIP, CELL_PHONE, IS_ACTIVE)
VALUES (
    {escape_sql(loc.get('id'))},
    {escape_sql(loc.get('fkIc'))},
    {escape_sql(loc.get('fkClient'))},
    {escape_sql(loc.get('addr1'))},
    {escape_sql(loc.get('addr2'))},
    {escape_sql(loc.get('city'))},
    {escape_sql(loc.get('state'))},
    {escape_sql(loc.get('zip'))},
    {escape_sql(loc.get('cellPhone'))},
    {escape_sql(loc.get('isActive', 1))}
);
""")

def generate_oms_seed(fixture_data, out_file):
    """Generate OMS PostgreSQL INSERT statements."""
    db = fixture_data.get('databaseState', {})
    party = db.get('party', {})
    xwalk = db.get('xwalkBridge', {})
    addresses = db.get('addresses', [])
    contacts = db.get('contacts', [])

    if not party:
        return

    party_id = party.get('id')

    # party INSERT
    out_file.write(f"""
-- Contractor: {fixture_data.get('metadata', {}).get('scenarioName', 'unknown')}
INSERT INTO party (id, party_type, status, external_id, party_attributes, created_at, updated_at)
VALUES (
    {escape_sql(party_id)}::uuid,
    {escape_sql(party.get('partyType', 'PERSON'))},
    {escape_sql(party.get('status', 'ACTIVE'))},
    {escape_sql(party.get('externalId'))},
    {escape_sql(party.get('partyAttributes'))}::jsonb,
    {escape_sql(party.get('createdAt', datetime.now().isoformat()))},
    {escape_sql(party.get('updatedAt', datetime.now().isoformat()))}
) ON CONFLICT (id) DO NOTHING;
""")

    # xwalk_bridge INSERT
    if xwalk:
        out_file.write(f"""INSERT INTO xwalk_bridge (party_id, external_id, id_type, created_at)
VALUES (
    {escape_sql(xwalk.get('partyId'))}::uuid,
    {escape_sql(xwalk.get('externalId'))},
    {escape_sql(xwalk.get('idType', 'CONTRACTOR_GUID'))},
    {escape_sql(xwalk.get('createdAt', datetime.now().isoformat()))}
) ON CONFLICT DO NOTHING;
""")

    # party_address INSERTs
    for addr in addresses:
        out_file.write(f"""INSERT INTO party_address (id, party_id, line1, line2, city, state_province, country, postal_code, is_primary, status, created_at)
VALUES (
    {escape_sql(addr.get('id'))}::uuid,
    {escape_sql(addr.get('partyId'))}::uuid,
    {escape_sql(addr.get('line1'))},
    {escape_sql(addr.get('line2'))},
    {escape_sql(addr.get('city'))},
    {escape_sql(addr.get('stateProvince'))},
    {escape_sql(addr.get('country', 'USA'))},
    {escape_sql(addr.get('postalCode'))},
    {escape_sql(addr.get('isPrimary', False))},
    {escape_sql(addr.get('status', 'ACTIVE'))},
    {escape_sql(addr.get('createdAt', datetime.now().isoformat()))}
) ON CONFLICT (id) DO NOTHING;
""")

    # party_contact INSERTs
    for contact in contacts:
        out_file.write(f"""INSERT INTO party_contact (id, party_id, contact_type, contact_value, is_primary, status, created_at)
VALUES (
    {escape_sql(contact.get('id'))}::uuid,
    {escape_sql(contact.get('partyId'))}::uuid,
    {escape_sql(contact.get('contactType'))},
    {escape_sql(contact.get('contactValue'))},
    {escape_sql(contact.get('isPrimary', False))},
    {escape_sql(contact.get('status', 'ACTIVE'))},
    {escape_sql(contact.get('createdAt', datetime.now().isoformat()))}
) ON CONFLICT (id) DO NOTHING;
""")

def main():
    if len(sys.argv) < 2:
        print("Usage: python generate_seeds.py <fixtures-directory>")
        print("Example: python generate_seeds.py /path/to/Tests/APITest/Fixtures/Data")
        sys.exit(1)

    fixtures_dir = Path(sys.argv[1])
    output_dir = Path(__file__).parent

    if not fixtures_dir.exists():
        print(f"Error: Fixtures directory not found: {fixtures_dir}")
        sys.exit(1)

    settlement_file = output_dir / "settlement_seed.sql"
    oms_file = output_dir / "oms_seed.sql"

    with open(settlement_file, 'w') as settlement_out, open(oms_file, 'w') as oms_out:
        # Headers
        settlement_out.write(f"""-- Settlement SQL Server Seed Data
-- Generated: {datetime.now().isoformat()}
-- Source: Fixture recordings from UAT

SET IDENTITY_INSERT tbl_ICS ON;
SET IDENTITY_INSERT tbl_ICLocation ON;

""")

        oms_out.write(f"""-- OMS PostgreSQL Seed Data
-- Generated: {datetime.now().isoformat()}
-- Source: Fixture recordings from UAT

""")

        # Process each fixture
        fixture_count = 0
        for fixture_file in sorted(fixtures_dir.glob("*.json")):
            print(f"Processing: {fixture_file.name}")

            with open(fixture_file) as f:
                fixture_data = json.load(f)

            generate_settlement_seed(fixture_data, settlement_out)
            generate_oms_seed(fixture_data, oms_out)
            fixture_count += 1

        # Footers
        settlement_out.write("""
SET IDENTITY_INSERT tbl_ICS OFF;
SET IDENTITY_INSERT tbl_ICLocation OFF;

PRINT 'Settlement seed complete';
""")

        oms_out.write("""
-- Verify seed
SELECT COUNT(*) as party_count FROM party;
SELECT COUNT(*) as xwalk_count FROM xwalk_bridge WHERE id_type = 'CONTRACTOR_GUID';
""")

    print(f"\nGenerated {fixture_count} contractor seeds:")
    print(f"  - {settlement_file}")
    print(f"  - {oms_file}")

if __name__ == "__main__":
    main()
