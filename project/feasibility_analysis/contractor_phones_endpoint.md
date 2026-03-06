# Feasibility Analysis: `/contractors/{contractor_id}/phones` GET Endpoint

**Endpoint:** `GET /contractors/{contractor_id}/phones`
**Current API:** api.contractors
**Request Volume:** 824,000 requests
**Priority:** Tier 1 (High Traffic)
**Analysis Date:** 2026-03-05

---

## 1. CURRENT IMPLEMENTATION

### 1.1 Controller Implementation
**File:** `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorsController.cs` (Lines 301-326)

```csharp
[AllowAnonymous]
[HttpGet("{contractor_id}/phones")]
[ProducesResponseType(typeof(PhoneDto), 200)]
[ProducesResponseType(typeof(void), 404)]
public Task<IActionResult> GetPhonesByGuid(AttributeResponse attributeResponse, Guid contractor_id, [FromQuery] int? icmClientId = null)
{
    return RequireSettlementClientId(Optional(icmClientId), attributeResponse, async stmClientId =>
    {
        try
        {
            var contractorGuidEntity = await _contractorGuidsService.GetContractorGuidEntityByGuid(contractor_id);
            if (contractorGuidEntity == null) return NotFound();

            var icIds = await _contractorsService.GetIcIds(contractorGuidEntity, stmClientId);
            if (icIds.Count == 0) return NotFound();

            var results = await _icmService.GetPhoneNumbers(icIds);
            return Ok(results);
        }
        catch (Exception e)
        {
            return StatusCode((int)HttpStatusCode.InternalServerError, e);
        }
    });
}
```

### 1.2 Data Flow
1. **Input:** Contractor GUID + optional ICM Client ID
2. **Lookup contractor_guid:** Resolve GUID to ContractorGuidEntity
3. **Resolve IC IDs:** Get list of IC IDs (internal contractor IDs) for the contractor
4. **Query ICM database:** Retrieve phone numbers from legacy ICM database
5. **Return:** List of PhoneDto objects

### 1.3 Data Source Query
**File:** `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/IcmRepository.cs` (Lines 20-48)

The query joins multiple ICM tables:
- `Phones` - Phone numbers table
- `Contacts` - Contact records
- `UserContacts` - Links users to contacts
- `Users` - User records
- `UserExternalSystemIds` - Maps IC IDs (ExternalId) to Users

```sql
select distinct p.number, p.extension, p.type
from Phones p
inner join Contacts c on c.Id = p.ContactId
inner join UserContacts uc on uc.ContactId = c.Id
inner join Users u on u.Id = uc.UserId
inner join UserExternalSystemIds ue on ue.UserId = u.Id and ue.Type = 0
where ue.ExternalId in ({icIds})
```

**Key Filter:** `ue.Type = 0` indicates contractor external IDs

---

## 2. RESPONSE SHAPE

### 2.1 DTO Structure
**File:** `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/PhoneDto.cs`

```csharp
public class PhoneDto
{
    public string Type { get; set; }
    public string Number { get; set; }
    public string Extension { get; set; }
}
```

### 2.2 Phone Type Enumeration
**File:** `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/IcmPhoneType.cs`

```csharp
public enum IcmPhoneType: short
{
    Business = 0,
    Mobile = 1,
    Home = 2,
    Fax = 3
}
```

### 2.3 Sample Response
```json
[
    {
        "type": "Mobile",
        "number": "555-123-4567",
        "extension": null
    },
    {
        "type": "Business",
        "number": "555-987-6543",
        "extension": "123"
    },
    {
        "type": "Home",
        "number": "555-555-5555",
        "extension": null
    }
]
```

**Response Characteristics:**
- Returns **array** of phone numbers (not single object)
- Includes all phone types associated with the contractor
- Extension field is nullable
- Type is returned as **string** (enum name, not numeric value)

---

## 3. TARGET SCHEMA MAPPING

### 3.1 PartyContact Entity
**File:** `/Users/johndavenport/Documents/github/OforceMacroServices/Shared/BaseShared/Data/Entities/PartyContact.cs`

```csharp
[Table("party_contact")]
public class PartyContact : BaseDataEntity
{
    [Column("party_id")]
    public Guid PartyId { get; set; }

    [Column("contact_type")]
    [MaxLength(50)]
    public string ContactType { get; set; } // EMAIL, PHONE_MOBILE, PHONE_HOME, PHONE_SUPPORT

    [Column("value")]
    [MaxLength(255)]
    public string Value { get; set; } // Phone number or email

    [Column("status")]
    [MaxLength(20)]
    public string Status { get; set; } = "ACTIVE"; // ACTIVE, INACTIVE, VERIFIED

    [Column("is_primary")]
    public bool IsPrimary { get; set; } = false;

    // Inherited from BaseDataEntity:
    // - id (GUID)
    // - created_at (DateTimeOffset)
    // - updated_at (DateTimeOffset)
}
```

### 3.2 Type Mapping

| Legacy ICM Type | ICM Enum Value | Target ContactType | Notes |
|----------------|----------------|-------------------|-------|
| Business | 0 | PHONE_SUPPORT | Business/support line |
| Mobile | 1 | PHONE_MOBILE | Primary mobile |
| Home | 2 | PHONE_HOME | Home phone |
| Fax | 3 | PHONE_FAX | Fax number (if schema supports) |

**Gap Identified:** Target schema documentation lists `PHONE_MOBILE`, `PHONE_HOME`, `PHONE_SUPPORT` but not `PHONE_FAX` or `PHONE_BUSINESS`. Need to verify if:
1. Schema includes `PHONE_BUSINESS` and `PHONE_FAX` types
2. Should map Business → `PHONE_BUSINESS` or `PHONE_SUPPORT`
3. How to handle Fax numbers

### 3.3 Extension Handling

**Challenge:** The target `PartyContact.Value` field stores the phone number as a single string. The legacy system has a separate `Extension` field.

**Options:**
1. **Concatenate**: Store as "555-123-4567 ext 123" in Value field
2. **JSONB attributes**: Use party_attributes JSONB for extension metadata
3. **Separate record**: Create additional PartyContact record with type `PHONE_EXTENSION`
4. **Drop extensions**: Lose extension data (not recommended for business phones)

**Recommendation:** Use concatenation pattern "number ext extension" when extension exists, or add `contact_details` JSONB column to PartyContact for structured metadata.

---

## 4. DATA CONTEXT

### 4.1 Target Context
**PartyContext** (Read/Write)
- Primary context for Party and PartyContact entities
- File: `/Users/johndavenport/Documents/github/OforceMacroServices/Shared/BaseShared/Data/Contexts/ReadWrite/PartyContext.cs`

### 4.2 Query Pattern
Query would follow this pattern:

```csharp
var phones = await _partyContext.PartyContacts
    .Where(pc => pc.PartyId == contractorPartyId
              && pc.ContactType.StartsWith("PHONE_")
              && pc.Status == "ACTIVE")
    .OrderByDescending(pc => pc.IsPrimary)
    .ThenBy(pc => pc.ContactType)
    .ToListAsync();
```

### 4.3 Required Lookup
**Challenge:** The endpoint receives a `contractor_id` (GUID) but needs to:
1. Resolve contractor GUID → Party.Id
2. Query PartyContacts for that Party

**Resolution Strategy:**
- Assume contractor_id maps directly to Party.Id in new system
- Or maintain contractor_guid → party_id mapping during migration
- Verify Party.external_id field can store legacy contractor GUID

---

## 5. GRAPHQL QUERY DESIGN

### 5.1 Proposed Query Structure

```graphql
query GetContractorPhones($contractorId: UUID!) {
  contractor(id: $contractorId) {
    id
    party {
      id
      contacts(filter: { contactTypeStartsWith: "PHONE_", status: ACTIVE }) {
        contactType
        value
        isPrimary
        status
      }
    }
  }
}
```

### 5.2 Alternative: Direct Party Query

```graphql
query GetPartyPhones($partyId: UUID!) {
  party(id: $partyId) {
    id
    contacts(
      where: {
        contactType: { startsWith: "PHONE_" },
        status: { eq: "ACTIVE" }
      }
    ) {
      contactType
      value
      isPrimary
      status
      createdAt
      updatedAt
    }
  }
}
```

### 5.3 Response Transformation

GraphQL response needs transformation to match legacy API shape:

```typescript
// GraphQL Response
{
  "party": {
    "contacts": [
      { "contactType": "PHONE_MOBILE", "value": "555-123-4567", "isPrimary": true },
      { "contactType": "PHONE_HOME", "value": "555-555-5555", "isPrimary": false }
    ]
  }
}

// Transform to Legacy Response
[
  { "type": "Mobile", "number": "555-123-4567", "extension": null },
  { "type": "Home", "number": "555-555-5555", "extension": null }
]
```

**Transformation Logic:**
1. Map `contactType` → `type` (strip "PHONE_" prefix, capitalize first letter)
2. Parse `value` for extension (if format is "number ext extension")
3. Split into `number` and `extension` fields
4. Filter to only PHONE_ contact types

---

## 6. IMPLEMENTATION ARCHITECTURE

### 6.1 Proxy Pattern (Recommended)

```
[REST Endpoint]
    ↓
[API Factory Controller]
    ↓
[GraphQL Client] → HTTP → [OforceMacroServices GraphQL]
    ↓
[Response Transformer]
    ↓
[Legacy REST Response]
```

### 6.2 Controller Pseudocode

```csharp
[HttpGet("contractors/{contractor_id}/phones")]
public async Task<IActionResult> GetContractorPhones(Guid contractor_id)
{
    // 1. Resolve contractor_id to party_id (if needed)
    var partyId = await ResolveContractorToParty(contractor_id);

    // 2. Build GraphQL query
    var query = @"
        query($partyId: UUID!) {
            party(id: $partyId) {
                contacts(where: { contactType: { startsWith: ""PHONE_"" }, status: { eq: ""ACTIVE"" } }) {
                    contactType
                    value
                    isPrimary
                }
            }
        }";

    // 3. Execute GraphQL query
    var response = await _graphqlClient.QueryAsync(query, new { partyId });

    // 4. Transform response
    var phones = TransformToPhoneDtos(response.Data.Party.Contacts);

    // 5. Return legacy format
    return Ok(phones);
}

private List<PhoneDto> TransformToPhoneDtos(List<PartyContactGql> contacts)
{
    return contacts.Select(c => {
        var (number, extension) = ParsePhoneValue(c.Value);
        return new PhoneDto {
            Type = MapContactTypeToPhoneType(c.ContactType),
            Number = number,
            Extension = extension
        };
    }).ToList();
}

private string MapContactTypeToPhoneType(string contactType)
{
    return contactType switch {
        "PHONE_MOBILE" => "Mobile",
        "PHONE_HOME" => "Home",
        "PHONE_SUPPORT" => "Business",
        "PHONE_BUSINESS" => "Business",
        "PHONE_FAX" => "Fax",
        _ => contactType.Replace("PHONE_", "")
    };
}

private (string number, string extension) ParsePhoneValue(string value)
{
    var parts = value.Split(" ext ", StringSplitOptions.TrimEntries);
    return parts.Length == 2
        ? (parts[0], parts[1])
        : (value, null);
}
```

---

## 7. COMPLEXITY ASSESSMENT

### 7.1 Technical Complexity: **MEDIUM**

**Complexity Factors:**

| Factor | Rating | Notes |
|--------|--------|-------|
| Data Mapping | Medium | Phone type enum mapping is straightforward, but extension handling requires decisions |
| Query Complexity | Low | Simple filter query on PartyContact |
| Response Transformation | Medium | Need to parse phone values and map types |
| Authentication | Low | Standard OAuth/API key passthrough |
| Business Logic | Low | No complex calculations, just data retrieval |
| Error Handling | Low | Standard 404/500 patterns |

### 7.2 Migration Complexity: **MEDIUM-HIGH**

**Migration Challenges:**

1. **Extension Data Structure** (High Impact)
   - Current: Separate field
   - Target: Embedded in value string or requires schema change
   - Decision needed on approach

2. **Phone Type Mapping** (Medium Impact)
   - Need to verify all phone types supported in target schema
   - Fax number handling unclear

3. **IC ID Resolution** (High Impact)
   - Current system uses IC IDs (integers) from multiple settlement clients
   - New system uses Party GUIDs
   - Must ensure migration preserves contractor_guid → party_id mapping

4. **Multiple IC IDs per Contractor** (Medium Impact)
   - Legacy contractors can have multiple IC IDs across clients
   - Need to ensure all phone numbers are consolidated under single Party

5. **Data Migration** (High Impact)
   - Must migrate all phone numbers from ICM.Phones → PartyContact
   - Must deduplicate if contractor has same phone in multiple IC IDs
   - Must set isPrimary appropriately

---

## 8. RISKS AND MITIGATION

### 8.1 Data Completeness Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Phone numbers not migrated for some contractors | High | Low | Pre-migration validation; reconciliation report |
| Extension data lost | Medium | Medium | Decide on extension storage strategy early; migrate before cutover |
| Duplicate phones if contractor has multiple IC IDs | Low | Medium | Deduplication logic in migration; set most recent as primary |
| Fax numbers not supported in new schema | Low | Low | Verify schema; add PHONE_FAX type if needed |

### 8.2 Performance Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| 824K requests may overwhelm GraphQL endpoint | High | Medium | Implement caching layer; rate limiting; load testing |
| Contractor → Party lookup adds latency | Medium | Medium | Cache contractor_guid → party_id mappings |
| N+1 query if resolving multiple contractors | Low | Low | Use DataLoader pattern in GraphQL |

### 8.3 Compatibility Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Clients expect exact same response format | High | High | **Thorough response transformation with unit tests** |
| Phone number formatting differences | Medium | Medium | Normalize phone formats during migration |
| Extension field missing breaks client parsing | Medium | Low | Always include extension field (null if empty) |
| Type names case-sensitive in client code | Low | Medium | Match exact casing from legacy API |

---

## 9. EFFORT ESTIMATE

### 9.1 Development Tasks

| Task | Effort | Dependencies |
|------|--------|--------------|
| **GraphQL Query Development** | 2 hours | PartyContact schema verification |
| - Create query type in ContractorQueries.cs | 0.5 hours | - |
| - Implement service method in ContractorService | 1 hour | - |
| - Add unit tests | 0.5 hours | - |
| **API Factory Controller** | 4 hours | GraphQL endpoint ready |
| - Create ContractorPhonesController | 1 hour | - |
| - Implement GraphQL client call | 1 hour | GraphQL client library setup |
| - Response transformation logic | 1.5 hours | - |
| - Unit tests for transformation | 0.5 hours | - |
| **Extension Handling Decision & Implementation** | 3 hours | Architecture decision |
| - Schema change if needed | 1 hour | DBA approval |
| - Migration script adjustment | 1.5 hours | - |
| - Update transformation logic | 0.5 hours | - |
| **Authentication/Authorization** | 2 hours | - |
| - Implement settlement client ID validation | 1 hour | - |
| - OAuth/API key passthrough | 1 hour | - |
| **Integration Testing** | 4 hours | - |
| - End-to-end tests | 2 hours | Test environment |
| - Performance testing (824K req load) | 2 hours | Load testing tools |
| **Documentation** | 2 hours | - |
| - API documentation | 1 hour | - |
| - Migration notes | 1 hour | - |

**Total Development Effort:** ~17 hours (2-3 days for one developer)

### 9.2 Migration Tasks

| Task | Effort | Dependencies |
|------|--------|--------------|
| **Data Analysis** | 4 hours | Database access |
| - Analyze ICM phone data | 2 hours | - |
| - Identify duplicates across IC IDs | 1 hour | - |
| - Validate phone number formats | 1 hour | - |
| **Migration Script** | 6 hours | Extension strategy decision |
| - Write phone migration SQL/script | 3 hours | - |
| - Implement deduplication logic | 2 hours | - |
| - Dry run and validation | 1 hour | - |
| **Data Reconciliation** | 3 hours | Migration complete |
| - Verify record counts | 1 hour | - |
| - Spot-check phone numbers | 1 hour | - |
| - Generate reconciliation report | 1 hour | - |

**Total Migration Effort:** ~13 hours (1.5-2 days)

### 9.3 Total Effort: **30 hours (4-5 days)**

**Team Composition:**
- Backend Developer: 3 days (GraphQL + API Factory)
- Data Engineer: 2 days (Migration + reconciliation)

---

## 10. MIGRATION PREREQUISITES

### 10.1 Schema Decisions
- [ ] **CRITICAL:** Decide on extension storage approach
  - Option A: Concatenate in value field ("555-1234 ext 123")
  - Option B: Add contact_details JSONB column to PartyContact
  - Option C: Create separate contact_type for extensions
- [ ] Verify phone contact types in target schema
  - Confirm PHONE_BUSINESS and PHONE_FAX exist
  - Or define mapping strategy if missing
- [ ] Define isPrimary logic for contractors with multiple phones

### 10.2 Data Mapping
- [ ] Verify contractor_guid → Party.id mapping exists
- [ ] Confirm Party.external_id stores contractor GUID for lookup
- [ ] Define deduplication rules for phones across multiple IC IDs

### 10.3 Infrastructure
- [ ] GraphQL endpoint for PartyContact queries deployed
- [ ] GraphQL client library configured in API Factory
- [ ] Caching strategy for contractor → party lookups
- [ ] Rate limiting configured for 824K request volume

### 10.4 Testing
- [ ] Test data prepared with various phone scenarios
  - Contractor with no phones
  - Contractor with multiple phones
  - Contractor with extensions
  - Contractor with multiple IC IDs
- [ ] Load testing environment set up
- [ ] Response validation test suite

---

## 11. ROLLOUT STRATEGY

### 11.1 Phase 1: Migration Preparation (Week 1)
1. Finalize extension handling approach
2. Migrate phone data from ICM → PartyContact
3. Validate data completeness and accuracy
4. Create contractor_guid → party_id mapping

### 11.2 Phase 2: Development (Week 2)
1. Develop GraphQL query in OforceMacroServices
2. Develop API Factory proxy controller
3. Unit and integration testing
4. Performance testing with simulated 824K load

### 11.3 Phase 3: Staged Rollout (Week 3)
1. **Day 1-2:** Deploy to development environment
2. **Day 3-4:** Deploy to QA; internal testing
3. **Day 5:** Deploy to staging; external client testing
4. **Day 6-7:** Canary deployment to production (10% traffic)

### 11.4 Phase 4: Full Production (Week 4)
1. Monitor canary metrics (latency, error rate, data accuracy)
2. Gradually increase to 50% traffic
3. Full cutover if metrics are green
4. Keep legacy endpoint available for 2 weeks as fallback

### 11.5 Success Metrics
- **Latency:** P95 < 200ms (match current performance)
- **Error Rate:** < 0.1% (excluding valid 404s)
- **Data Accuracy:** 100% match on spot-checks
- **Uptime:** 99.9% availability

---

## 12. RECOMMENDATIONS

### 12.1 Proceed with Migration: **YES**

**Rationale:**
- Straightforward data mapping with minor complexity
- High traffic endpoint benefits from new architecture
- Clear migration path with manageable risks
- Reasonable effort estimate (4-5 days)

### 12.2 Priority: **HIGH**
- 824K requests make this a high-impact migration
- Simple endpoint is good candidate for early migration
- Builds pattern for other contact-related endpoints

### 12.3 Critical Action Items
1. **Immediate:** Decide on extension storage strategy (blocks development)
2. **Week 1:** Verify phone type mappings in target schema
3. **Week 1:** Validate contractor_guid → party_id mapping
4. **Week 2:** Begin data migration preparation

### 12.4 Dependencies
- **Blocks:** None (can proceed independently)
- **Blocked By:**
  - PartyContact schema must be deployed
  - Contractor GUID → Party ID mapping must exist
- **Synergy with:**
  - Other contact endpoints (emails, addresses)
  - Contractor detail endpoint (may include phone summary)

---

## 13. APPENDIX

### 13.1 Related Endpoints
These endpoints may share similar patterns:
- `GET /contractors/{contractor_id}/emails` (if exists)
- `GET /contractors/{contractor_id}/addresses`
- `GET /contractors/{contractor_id}` (includes contact summary)

### 13.2 Sample Test Cases

**Test Case 1: Contractor with Multiple Phones**
```json
Input: contractor_id = "123e4567-e89b-12d3-a456-426614174000"
Expected Output:
[
  { "type": "Mobile", "number": "555-123-4567", "extension": null },
  { "type": "Business", "number": "555-987-6543", "extension": "100" },
  { "type": "Home", "number": "555-555-5555", "extension": null }
]
```

**Test Case 2: Contractor with No Phones**
```json
Input: contractor_id = "123e4567-e89b-12d3-a456-426614174001"
Expected Output: []
HTTP Status: 200 (empty array, not 404)
```

**Test Case 3: Invalid Contractor**
```json
Input: contractor_id = "00000000-0000-0000-0000-000000000000"
Expected Output: null
HTTP Status: 404
```

### 13.3 Database Schema References

**Legacy ICM Schema:**
```
Phones
  - Id (int, PK)
  - Number (varchar)
  - Extension (varchar, nullable)
  - Type (smallint) -- IcmPhoneType enum
  - ContactId (int, FK to Contacts)

UserExternalSystemIds
  - UserId (int, FK to Users)
  - ExternalId (varchar) -- IC ID
  - Type (int) -- 0 = Contractor
```

**Target OMS Schema:**
```
party_contact
  - id (uuid, PK)
  - party_id (uuid, FK to party)
  - contact_type (varchar(50)) -- PHONE_MOBILE, PHONE_HOME, etc.
  - value (varchar(255)) -- Phone number (possibly with extension)
  - status (varchar(20)) -- ACTIVE, INACTIVE, VERIFIED
  - is_primary (boolean)
  - created_at (timestamptz)
  - updated_at (timestamptz)
```

---

**Analysis Completed By:** Claude (AI Assistant)
**Review Status:** Pending human review
**Next Steps:** Decision on extension handling approach + schema verification
