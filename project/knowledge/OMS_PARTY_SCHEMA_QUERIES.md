# OMS Party Schema Query Reference

## Connection Details

### Database Information
- **Host:** `dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com`
- **Port:** `5432`
- **Database:** `oms_core` (NOT `oms`)
- **Username:** `postgres`
- **Password:** (from AWS Secrets Manager or local env)

### Connection Methods

#### Using psql
```bash
PGPASSWORD='<password>' psql \
  -h dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com \
  -p 5432 \
  -U postgres \
  -d oms_core
```

#### Connection String (for .NET/EF Core)
```
Host=dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com;
Port=5432;
Database=oms_core;
Username=postgres;
Password=<password>;
Maximum Pool Size=25
```

## Party Table Schema

```sql
\d party
```

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid | Primary key (party GUID) |
| `party_type` | varchar(20) | "PERSON" (contractor) or "ORGANIZATION" (client) |
| `legal_name` | varchar(500) | Legal name of the party (NOT party_name) |
| `status` | varchar(20) | "ACTIVE", "INACTIVE", etc. |
| `external_id` | varchar(255) | Legacy client_id or ic_id |
| `party_attributes` | jsonb | Additional party metadata |
| `created_at` | timestamptz | Creation timestamp |
| `updated_at` | timestamptz | Last update timestamp |

### Important Notes
- **Use `legal_name`, NOT `party_name`** (party_name doesn't exist)
- **`external_id`** maps to legacy `client_id` for clients or `ic_id` for contractors
- Indexes exist on: `id`, `external_id`, `status`, `party_type`

## Useful Queries

### 1. Find Migrated Clients with Contractor Counts

```sql
-- Get clients that have been migrated to OMS (party schema)
-- Shows clients with active contractor relationships

SELECT DISTINCT
    p.id as client_party_id,
    p.legal_name as client_name,
    p.external_id as legacy_client_id,
    COUNT(pr.id) as contractor_count
FROM party p
LEFT JOIN party_relationship pr ON p.id = pr.to_party_id
WHERE p.party_type = 'ORGANIZATION'
  AND p.status = 'ACTIVE'
  AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
GROUP BY p.id, p.legal_name, p.external_id
HAVING COUNT(pr.id) > 0
ORDER BY contractor_count DESC
LIMIT 10;
```

**Result (as of 2026-03-18):**
| client_party_id | client_name | legacy_client_id | contractor_count |
|-----------------|-------------|------------------|------------------|
| e1437635-b605-4a57-a3ed-23527f5efc37 | Xpedited Delivers, LLC | 1454 | 9820 |
| 1c724978-bb37-4186-b87e-677e81e92a3c | Yzer 3PL LLC | 1178 | 2949 |
| ed5f6dbc-da93-4ec1-beb2-fd08ed880746 | TForce | 1069 | 2641 |
| 502eb6ff-c0b4-4b43-8f21-1408af8d3d5e | T & T Logistics LLC | 1579 | 60 |

### 2. Count Active Contractors (People)

```sql
SELECT COUNT(*)
FROM party
WHERE party_type = 'PERSON'
  AND status = 'ACTIVE';
```

**Result:** 3,551 active contractors

### 3. Get Contractors for a Specific Client

```sql
-- Get all contractors for a client by client_id (external_id)
SELECT
    contractor.id as contractor_party_id,
    contractor.legal_name as contractor_name,
    contractor.external_id as legacy_ic_id,
    contractor.status,
    pr.relationship_type,
    pr.created_at as relationship_created
FROM party client
INNER JOIN party_relationship pr ON client.id = pr.to_party_id
INNER JOIN party contractor ON pr.from_party_id = contractor.id
WHERE client.external_id = '1178'  -- Yzer client_id
  AND client.party_type = 'ORGANIZATION'
  AND pr.relationship_type = 'CONTRACTED_BY_CLIENT'
  AND contractor.party_type = 'PERSON'
  AND contractor.status = 'ACTIVE'
ORDER BY contractor.legal_name
LIMIT 10;
```

### 4. Get Client Details by External ID

```sql
-- Look up a client by their legacy client_id
SELECT
    id as party_id,
    legal_name,
    external_id as client_id,
    status,
    party_attributes
FROM party
WHERE external_id = '1178'
  AND party_type = 'ORGANIZATION';
```

### 5. Find Contractor by External ID (IC ID)

```sql
-- Look up a contractor by their legacy ic_id
SELECT
    id as party_id,
    legal_name,
    external_id as ic_id,
    status,
    party_attributes
FROM party
WHERE external_id = '846147'
  AND party_type = 'PERSON';
```

## Party Relationship Types

The `party_relationship` table links parties together with specific relationship types:

```sql
\d party_relationship
```

### Common Relationship Types
- **`CONTRACTED_BY_CLIENT`** - Contractor is contracted by a client
  - `from_party_id`: Contractor (PERSON)
  - `to_party_id`: Client (ORGANIZATION)

### Query All Relationship Types

```sql
SELECT DISTINCT relationship_type
FROM party_relationship
ORDER BY relationship_type;
```

## Related Tables

### party_contact
Phone numbers, emails, and other contact information
```sql
SELECT * FROM party_contact WHERE party_id = '<party-guid>';
```

### party_address
Physical addresses for parties
```sql
SELECT * FROM party_address WHERE party_id = '<party-guid>';
```

### xwalk_bridge
Cross-walk between legacy IDs and new party IDs
```sql
SELECT * FROM xwalk_bridge WHERE party_id = '<party-guid>';
```

### party_vehicle
Vehicle information for contractors
```sql
SELECT * FROM party_vehicle WHERE party_id = '<party-guid>';
```

## Troubleshooting

### Error: "column p.party_name does not exist"
**Problem:** Trying to use `party_name` instead of `legal_name`

**Solution:** Use `legal_name` in all queries

### Error: "Invalid object name 'party'"
**Problem:** Connected to wrong database (ICM SQL Server instead of OMS PostgreSQL)

**Solution:** Ensure you're connected to `oms_core` database on PostgreSQL

### Error: "password authentication failed"
**Problem:** VPN not connected or wrong credentials

**Solution:**
1. Connect to VPN
2. Verify password from AWS Secrets Manager or `.env.local`

### Empty Results for Clients
**Problem:** Looking for `status = 'active'` (lowercase) when it's `'ACTIVE'` (uppercase)

**Solution:** Use uppercase for status values: `'ACTIVE'`, `'INACTIVE'`

## Performance Tips

1. **Use Indexes:** Queries on `external_id`, `status`, and `party_type` are indexed
2. **Limit Results:** Always use `LIMIT` for exploratory queries
3. **Filter Early:** Apply `party_type` and `status` filters in WHERE clause before joins
4. **Count with HAVING:** Use `HAVING COUNT(*)` instead of subqueries when possible

## Integration with FixtureRecorder

The FixtureRecorder tool uses these queries to determine which clients have been migrated to OMS:

```bash
cd tools/FixtureRecorder
dotnet run
```

Scenarios are configured in `scenarios.json` with `clientId` matching the `external_id` from the party table.

## See Also

- ENG-24314: Contractor GUIDs endpoint migration
- ENG-24310: /contractor-guids spike (database vs GraphQL approaches)
- `docs/database_vs_gql/` - Spike implementation documentation
