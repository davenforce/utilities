# GUID Migration Strategy

## Problem

When contractors are migrated from UAT to OMS, they receive **NEW GUIDs** in the OMS party table. The OLD UAT GUIDs are preserved in the `xwalk_bridge` table for backward compatibility lookups.

## Discovery (ENG-24310)

During implementation of GET /contractors/{contractor_id}, we discovered:

1. **UAT contractors use OLD GUIDs** (e.g., `8890386A-C471-4359-4437-08DCC8FFCFFF`)
2. **OMS contractors use NEW GUIDs** (e.g., `00413d47-4818-47c4-bc71-5c5e4b0e2262`)
3. **xwalk_bridge stores the mapping** between OLD and NEW GUIDs

## xwalk_bridge Structure

```sql
CREATE TABLE xwalk_bridge (
    party_id UUID NOT NULL,              -- NEW OMS GUID (party.id)
    id_type VARCHAR(50) NOT NULL,        -- Type of external ID
    external_id VARCHAR(255) NOT NULL,   -- OLD external system ID
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    PRIMARY KEY (party_id, id_type, external_id)
);
```

### ID Types

| id_type | Purpose | Example |
|---------|---------|---------|
| `CONTRACTOR_GUID` | Maps OLD UAT contractor_guid to NEW OMS party_id | `8890386A...` → `00413d47...` |
| `IC_ID` | Maps IC numeric ID to OMS party_id | `846147` → `00413d47...` |
| `USER_NUMERIC_ID` | Maps ICM user numeric ID to OMS party_id | `4966720` → `00413d47...` |

## Implementation Pattern

### API Endpoint Design

**Accept OLD UAT GUID and translate via xwalk_bridge:**

```csharp
public async Task<ContractorOutDto?> GetContractorAsync(Guid contractorId)
{
    // Look up OLD UAT contractor_guid in xwalk_bridge to get NEW OMS party_id
    var xwalk = await _partyContext.XwalkBridges
        .Where(x => x.IdType == "CONTRACTOR_GUID" &&
                    x.ExternalId == contractorId.ToString().ToUpper())
        .FirstOrDefaultAsync();

    if (xwalk == null)
        return null; // Contractor not found

    // Query party schema using the NEW OMS party_id
    var contractor = await _partyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.XwalkBridges)
        .Where(p => p.Id == xwalk.PartyId && p.PartyType == "PERSON")
        .FirstOrDefaultAsync();

    if (contractor == null)
        return null;

    return MapToContractorOutDto(contractor);
}
```

### Return OLD GUID in Response

**For backward compatibility, return the OLD UAT GUID in the response:**

```csharp
private ContractorOutDto MapToContractorOutDto(Party party)
{
    // Get OLD UAT contractor_guid from xwalk_bridge
    var oldContractorGuid = party.XwalkBridges
        .Where(x => x.IdType == "CONTRACTOR_GUID")
        .OrderByDescending(x => x.CreatedAt)
        .FirstOrDefault();

    return new ContractorOutDto
    {
        // Use OLD UAT GUID for backward compatibility
        Id = oldContractorGuid != null
            ? Guid.Parse(oldContractorGuid.ExternalId)
            : party.Id,

        // ... map other fields
    };
}
```

## Testing Strategy

### Option 1: Use OLD UAT GUIDs in Tests (Recommended)

**Tests use OLD UAT GUIDs from fixtures:**
- Fixtures recorded from UAT use OLD GUIDs
- Tests send OLD GUID to API
- API translates via xwalk_bridge
- Response returns OLD GUID (matches fixture expectation)

### Option 2: Use NEW OMS GUIDs in Tests

**Tests use NEW OMS GUIDs:**
- Query OMS dev to get NEW GUIDs
- Create new fixtures with NEW GUIDs
- Tests send NEW GUID to API
- API queries party directly (no xwalk lookup)

**Option 1 is recommended** because:
- No fixture re-recording needed
- Backward compatible with existing clients
- Tests validate xwalk_bridge lookup works

## Database Queries

### Find NEW GUID from OLD GUID

```sql
SELECT
    p.id as new_oms_guid,
    xw.external_id as old_uat_guid,
    p.legal_name
FROM party p
INNER JOIN xwalk_bridge xw ON p.id = xw.party_id
WHERE xw.id_type = 'CONTRACTOR_GUID'
  AND UPPER(xw.external_id) = 'OLD-GUID-HERE';
```

### Find OLD GUID from NEW GUID

```sql
SELECT
    xw.external_id as old_uat_guid,
    p.id as new_oms_guid,
    p.legal_name
FROM party p
INNER JOIN xwalk_bridge xw ON p.id = xw.party_id
WHERE xw.id_type = 'CONTRACTOR_GUID'
  AND p.id = 'NEW-GUID-HERE';
```

### Check xwalk_bridge Statistics

```sql
SELECT id_type, COUNT(*) as count
FROM xwalk_bridge
GROUP BY id_type
ORDER BY count DESC;
```

## Key Insights

1. **Migration Scope**: ~96% of contractors have xwalk_bridge entries (14,821 out of 15,388)
2. **Multiple Mappings**: Each contractor has 3+ xwalk entries (CONTRACTOR_GUID, IC_ID, USER_NUMERIC_ID)
3. **Case Sensitivity**: Always use `UPPER()` when comparing GUIDs in xwalk_bridge
4. **Performance**: xwalk_bridge queries add ~50-100ms latency vs direct party lookup

## Future Considerations

### Supporting Both OLD and NEW GUIDs

To support both OLD and NEW GUIDs in the same endpoint:

```csharp
// Try direct lookup first (NEW GUID)
var contractor = await _partyContext.Parties
    .Where(p => p.Id == contractorId)
    .FirstOrDefaultAsync();

if (contractor != null)
    return MapToContractorOutDto(contractor);

// Fallback: Try xwalk lookup (OLD GUID)
var xwalk = await _partyContext.XwalkBridges
    .Where(x => x.IdType == "CONTRACTOR_GUID" &&
                x.ExternalId == contractorId.ToString().ToUpper())
    .FirstOrDefaultAsync();

if (xwalk == null)
    return null;

contractor = await _partyContext.Parties
    .Where(p => p.Id == xwalk.PartyId)
    .FirstOrDefaultAsync();

return contractor == null ? null : MapToContractorOutDto(contractor);
```

This approach provides:
- Fast path for NEW GUIDs (one query)
- Backward compatibility for OLD GUIDs (two queries)
- Gradual migration path for clients
