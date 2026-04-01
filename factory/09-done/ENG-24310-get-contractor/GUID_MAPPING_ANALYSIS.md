# GUID Mapping Analysis: UAT → OMS Migration

## Key Finding

**Contractors were migrated from UAT to OMS dev, but received NEW GUIDs**. The old UAT GUID is preserved in `xwalk_bridge` for backward compatibility lookups.

## Detailed Correlation

### Alex Hutchinson

| System | Field | Value |
|--------|-------|-------|
| **UAT tbl_ICS** | contractor_guid | `8890386A-C471-4359-4437-08DCC8FFCFFF` |
| | IC Numeric ID (UID) | 1118 |
| | Client ID | 1178 (Yzer - test client) |
| | Email | a.hutchinson1980@m5company.com |
| | IC Status | 1 (ACTIVE) |
| **OMS party** | id (NEW GUID) | `00413d47-4818-47c4-bc71-5c5e4b0e2262` |
| | IC Numeric ID | 846147 ⚠️ DIFFERENT |
| | Client ID (external_id) | 846147 ⚠️ DIFFERENT |
| | Email | a.hutchinson1980@hotmail.com ⚠️ DIFFERENT |
| | Status | ACTIVE |
| **xwalk_bridge** | party_id | `00413d47...` (NEW) |
| | external_id | `8890386A...` (OLD) |
| | id_type | CONTRACTOR_GUID |

### LORENA HERNANDEZ REYES

| System | Field | Value |
|--------|-------|-------|
| **UAT tbl_ICS** | contractor_guid | `6338C31D-F0BE-406A-C4BB-08DC8F85A810` |
| | IC Numeric ID | 1208 |
| | Client ID | 1178 (Yzer) |
| | Email | hdezreyeslorena01@m5company.com |
| | IC Status | 2 (INACTIVE) |
| **OMS party** | id (NEW GUID) | `002d091f-9061-4df9-97d9-31aa1e18b9af` |
| | IC Numeric ID | 817564 ⚠️ DIFFERENT |
| | Client ID | 817564 ⚠️ DIFFERENT |
| | Email | hdezreyeslorena01@gmail.com ⚠️ DIFFERENT |
| | Status | INACTIVE |

### Tyreese Lofton

| System | Field | Value |
|--------|-------|-------|
| **UAT tbl_ICS** | contractor_guid | `2F47B3D4-D9D7-467A-012C-08DC01AB57B8` |
| | IC Numeric ID | 1226 |
| | Client ID | 1178 (Yzer) |
| | Email | loftontyreese3@m5company.com |
| | IC Status | 2 (INACTIVE) |
| **OMS party** | id (NEW GUID) | `0054e939-415c-457a-a7f2-cd6f0f7d4481` |
| | IC Numeric ID | 745471 ⚠️ DIFFERENT |
| | Client ID | 745471 ⚠️ DIFFERENT |
| | Email | loftontyreese3@gmail.com ⚠️ DIFFERENT |
| | Status | INACTIVE |

## Critical Observations

### 1. GUID Migration Strategy

**All contractors received NEW OMS GUIDs** during migration:
- Old UAT GUID stored in `xwalk_bridge.external_id` (where `id_type = 'CONTRACTOR_GUID'`)
- Old UAT GUID also in `party_attributes.legacy_ids.contractor_guid`
- New OMS GUID is the primary key in `party.id`

**Why new GUIDs?**
- Clean separation between legacy and OMS systems
- Prevents GUID collisions across environments
- Allows bidirectional lookups via xwalk_bridge

### 2. IC Numeric ID Changes

**IC numeric IDs are COMPLETELY DIFFERENT**:

| Contractor | UAT IC_ID | OMS IC_ID | Delta |
|------------|-----------|-----------|-------|
| Alex | 1118 | 846147 | +844,029 |
| Lorena | 1208 | 817564 | +816,356 |
| Tyreese | 1226 | 745471 | +744,245 |

**Root cause**: UAT uses TEST/SYNTHETIC IDs while OMS uses PRODUCTION IDs from the real IC Pay system.

### 3. Client ID Mapping

**UAT uses test client (Yzer = 1178)**:
- All 3 contractors: `CLIENTID = 1178`

**OMS uses production client IDs**:
- Alex: `external_id = 846147`
- Lorena: `external_id = 817564`
- Tyreese: `external_id = 745471`

**These are DIFFERENT production clients**, not Yzer. The contractors are the same people but associated with their real production clients in OMS.

### 4. Email Masking

**UAT emails are MASKED**:
- Pattern: `{username}@m5company.com`
- Example: `a.hutchinson1980@m5company.com`

**OMS emails are REAL**:
- Pattern: Real email addresses
- Example: `a.hutchinson1980@hotmail.com`

This confirms UAT has test/masked data for privacy, while OMS has production data.

### 5. xwalk_bridge Structure

```sql
SELECT * FROM xwalk_bridge WHERE party_id = '00413d47-4818-47c4-bc71-5c5e4b0e2262';
```

| party_id | id_type | external_id |
|----------|---------|-------------|
| 00413d47... (NEW) | CONTRACTOR_GUID | 8890386A... (OLD) |
| 00413d47... (NEW) | IC_ID | 846147 |
| 00413d47... (NEW) | USER_NUMERIC_ID | 4966720 |

**Multiple xwalk entries per contractor** linking:
- NEW OMS party GUID → OLD UAT contractor GUID
- NEW OMS party GUID → IC numeric ID (production)
- NEW OMS party GUID → User numeric ID (ICM)

## Migration Data Flow

```
UAT tbl_ICS                        OMS party + xwalk_bridge
┌─────────────────────┐           ┌─────────────────────────────┐
│ contractor_guid:    │           │ party.id:                   │
│ 8890386A... (OLD)   │──────────>│ 00413d47... (NEW)           │
│                     │           │                             │
│ UID: 1118 (test)    │     ╳     │ IC_ID: 846147 (production)  │
│ CLIENTID: 1178      │     ╳     │ external_id: 846147         │
│ Email: @m5company   │     ╳     │ Email: @hotmail.com         │
└─────────────────────┘           └─────────────────────────────┘
                                           │
                                           v
                                  ┌─────────────────────┐
                                  │ xwalk_bridge        │
                                  │ party_id: 00413d47  │
                                  │ id_type: CONTRACTOR_GUID │
                                  │ external_id: 8890386A (OLD) │
                                  └─────────────────────┘
```

## Implementation Impact

### API Endpoint Design Decision

**Question**: Should `GET /contractors/{contractor_id}` accept:
1. **OLD UAT GUID** (backward compatible)
2. **NEW OMS GUID** (forward-looking)
3. **BOTH** (flexible)

### Option A: Accept OLD UAT GUID (Backward Compatible)

**Implementation**:
```csharp
public async Task<ContractorOutDto?> GetContractorAsync(Guid contractorId)
{
    // First try xwalk lookup (OLD GUID → NEW GUID)
    var xwalk = await _partyContext.XwalkBridges
        .Where(x => x.IdType == "CONTRACTOR_GUID" &&
                    x.ExternalId == contractorId.ToString().ToUpper())
        .FirstOrDefaultAsync();

    var partyId = xwalk?.PartyId ?? contractorId; // Fallback to direct lookup

    var contractor = await _partyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.XwalkBridges)
        .Where(p => p.Id == partyId && p.PartyType == "PERSON")
        .FirstOrDefaultAsync();

    return contractor == null ? null : MapToContractorOutDto(contractor);
}
```

**Pros**:
- Maintains backward compatibility with existing clients using OLD GUIDs
- Fixtures can use OLD UAT GUIDs as recorded
- No breaking changes for consumers

**Cons**:
- Extra database lookup (xwalk_bridge query)
- Perpetuates use of legacy IDs
- Ambiguous: Is the GUID new or old?

### Option B: Accept NEW OMS GUID Only (Breaking Change)

**Implementation**:
```csharp
public async Task<ContractorOutDto?> GetContractorAsync(Guid contractorId)
{
    var contractor = await _partyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.XwalkBridges)
        .Where(p => p.Id == contractorId && p.PartyType == "PERSON")
        .FirstOrDefaultAsync();

    return contractor == null ? null : MapToContractorOutDto(contractor);
}
```

**Pros**:
- Clean, forward-looking design
- No xwalk lookup overhead
- Clear semantics: GUID is the OMS party ID

**Cons**:
- Breaking change for existing clients
- Requires GUID translation layer/migration for consumers
- Recorded fixtures from UAT use OLD GUIDs

### Option C: Accept BOTH (Recommended)

**Implementation**: Try direct lookup first, fallback to xwalk
```csharp
public async Task<ContractorOutDto?> GetContractorAsync(Guid contractorId)
{
    // Try direct lookup first (NEW GUID)
    var contractor = await _partyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.XwalkBridges)
        .Where(p => p.Id == contractorId && p.PartyType == "PERSON")
        .FirstOrDefaultAsync();

    if (contractor != null)
        return MapToContractorOutDto(contractor);

    // Fallback: Try xwalk lookup (OLD GUID)
    var xwalk = await _partyContext.XwalkBridges
        .Where(x => x.IdType == "CONTRACTOR_GUID" &&
                    x.ExternalId == contractorId.ToString().ToUpper())
        .FirstOrDefaultAsync();

    if (xwalk == null)
        return null; // Not found

    contractor = await _partyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.XwalkBridges)
        .Where(p => p.Id == xwalk.PartyId && p.PartyType == "PERSON")
        .FirstOrDefaultAsync();

    return contractor == null ? null : MapToContractorOutDto(contractor);
}
```

**Pros**:
- Backward compatible (accepts OLD GUIDs)
- Forward compatible (accepts NEW GUIDs)
- Minimal overhead (xwalk only if first lookup fails)
- Fixtures can use OLD UAT GUIDs initially
- Clients can migrate to NEW GUIDs over time

**Cons**:
- Slightly more complex logic
- Two potential code paths to test

## Recommendation

**Use Option C: Accept BOTH OLD and NEW GUIDs**

**Rationale**:
1. **Testing**: Can use existing fixtures recorded from UAT with OLD GUIDs
2. **Migration path**: Clients can gradually transition from OLD → NEW
3. **Performance**: Direct lookup is tried first (fast path for NEW GUIDs)
4. **Compatibility**: No breaking changes

## Testing Strategy

### For Integration Tests

**Use OLD UAT GUIDs** (from recorded fixtures):
- Tests query API with OLD GUID (e.g., `8890386A...`)
- API translates via xwalk_bridge to NEW GUID (e.g., `00413d47...`)
- API returns contractor data
- Test validates response matches fixture

**Fixtures remain unchanged**:
- `scenarios.json` continues using OLD UAT GUIDs
- Recorded JSON fixtures use OLD UAT GUIDs
- Tests pass with xwalk lookup

### For Future Tests

**Use NEW OMS GUIDs**:
- Query OMS dev party table for NEW GUIDs
- Record new fixtures using NEW GUIDs
- Tests use direct party lookup (faster)

## xwalk_bridge Statistics

```sql
SELECT id_type, COUNT(*) FROM xwalk_bridge GROUP BY id_type;
```

| id_type | count |
|---------|-------|
| USER_NUMERIC_ID | 15,388 |
| CONTRACTOR_GUID | 14,821 |
| IC_ID | 14,821 |
| ICP_TERMINAL_LOCATION_ID | 174 |

**Total contractors with xwalk mapping**: 14,821 out of 15,388 total parties (96.3%)
