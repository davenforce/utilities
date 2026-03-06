# Feasibility Analysis: GET /contractors/{contractor_id}

**Endpoint:** `GET /contractors/{contractor_id}`
**Traffic:** 1.3M requests (1.0% of total traffic)
**Priority:** Tier 1 - High Value
**Analyzed:** 2026-03-05

---

## 1. CURRENT IMPLEMENTATION ANALYSIS

### 1.1 Endpoint Signature
```
GET /contractors/{contractor_id}
```

**Path Parameters:**
- `contractor_id` (Guid, required): The unique contractor identifier

**Query Parameters:**
- `icmClientId` (int?, optional): ICM client identifier for multi-tenant filtering
- `enrollment_id` (Guid?, optional): Filters contract roles by specific enrollment

**Response:** `ContractorOutDto` (200), 400 (bad request), 404 (not found)

**Source File:** `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorsController.cs` (Lines 203-224)

### 1.2 Current Flow

The endpoint orchestrates data from **4 distinct data sources**:

```csharp
public Task<IActionResult> Get(
    AttributeResponse attributeResponse,
    Guid contractor_id,
    [FromQuery] int? icmClientId = null,
    [FromQuery] Guid? enrollment_id = null)
{
    return RequireSettlementClientId(Optional(icmClientId), attributeResponse, async stmClientIds =>
    {
        var contractor = await _contractorsService.GetContractor(contractor_id, stmClientIds, enrollment_id);
        if (contractor == null) return NotFound();
        return Ok(contractor);
    });
}
```

**Data Aggregation in `ContractorsService.GetContractor()` (Lines 250-279):**

1. **Settlement Database** (`tbl_ICS` table)
   - Fetches IC entities by contractor GUID and settlement client IDs
   - Gets OFID, basic contractor info, address, status, dates
   - Handles multiple ICs per contractor (data duplication issue)
   - Joins: `Client`, `Rollup`, `Locations`

2. **ICM Database** (enrollment/contract roles)
   - **Conditional:** Only called if `enrollment_id` is provided
   - Queries contract roles from `Contracts` table via `IcmService.GetContractRoles()`
   - SQL: `SELECT ic.ID, ct.Roles FROM Settlement_tbl_ICS ic LEFT JOIN Contracts ct ON ct.contractorguid = ic.contractor_guid`
   - Returns role string (e.g., "Driver", "Owner-Operator")

3. **AWS DynamoDB** (`contractor_guids` table)
   - Fetches contractor identity info by GUID
   - Contains: SSN (encrypted), last name, DOB, profile photo URI
   - Service: `ContractorGuidsService.GetContractorGuidEntityByGuid()`

4. **ICM Database** (contractor info)
   - Fetches additional contractor details
   - Gets: DOT number, FMCSA number, driver's license info, account ID
   - Service: `IcmService.GetContractorInfo()`

5. **Settlement Database** (master contractor lookup)
   - Fetches master contractor GUID if contractor is a subcontractor
   - Queries via rollup_id relationship

### 1.3 Response Shape

**ContractorOutDto** (35 fields):

```csharp
{
    // Identity
    "Id": "guid",                          // contractor_guid (primary)
    "OfId": "string",                      // comma-separated OF IDs (e.g., "12345,67890")
    "ContractorNumericId": int?,           // tbl_ICS.ID
    "AccountId": Guid?,                    // ICM account_id
    "ExternalId": "string",                // Client-specific ID

    // Personal Info
    "FirstName": "string",
    "LastName": "string",
    "MiddleName": "string",
    "DateOfBirth": DateTime?,
    "Email": "string",
    "Ssn": "string",                       // From AWS DynamoDB (decrypted)

    // Business Info
    "CompanyName": "string",               // From Rollup if applicable
    "Type": "string",                      // "direct", "master", "subcontractor"
    "MasterContractorId": "string",        // Master contractor GUID if sub
    "Tin": "string",                       // Business TIN from Rollup

    // Address
    "Address1": "string",
    "Address2": "string",
    "City": "string",
    "State": "string",
    "Country": "string",
    "PostalCode": "string",

    // Location
    "Location": "string",                  // Primary location name
    "Locations": ["string"],               // All location names

    // Professional Info
    "DepartmentOfTransportationNumber": "string",
    "MotorCarrierNumber": "string",
    "DriversLicenseNumber": "string",
    "DriversLicenseState": "string",
    "DriversLicenseExpirationDate": DateTime?,

    // Status & Dates
    "Status": int,                         // IC status code
    "ContractedOn": DateTime?,
    "TerminationDate": DateTime?,
    "ExpectedTerminationDate": DateTime?,
    "ModifiedAt": DateTime?,

    // Other
    "ProfilePhotoUri": "string",
    "InsuredId": Guid?,
    "ContractRole": "string"               // Only if enrollment_id provided
}
```

### 1.4 Key Business Logic

**Contractor Type Determination:**
```csharp
private static string GetContractorType(IcEntity icEntity, ContractorGuidEntity contractorGuidEntity)
{
    if (icEntity?.RollupId == 0)
        return "direct";  // Individual contractor

    return string.Equals(icEntity?.Rollup?.OwnerSsn, icEntity.SocialSecurityNumber)
        ? "master"        // Owns the business
        : "subcontractor"; // Works under master
}
```

**Multi-OFID Handling:**
- Same contractor can have multiple OF IDs across clients
- Response concatenates all OF IDs as comma-separated string
- Query deduplicates by contractor GUID but preserves OFID mapping

**Authorization:**
- Settlement client ID resolution from OAuth client ID or API key
- Row-level security based on client access
- AllowAnonymous flag (relies on downstream validation)

---

## 2. TARGET SCHEMA MAPPING

### 2.1 Entity Mapping to Party Model

| Current Source | Current Field | Target Entity | Target Field/Pattern |
|---------------|---------------|---------------|---------------------|
| **Identity** |
| tbl_ICS | contractor_guid | Party | id (primary key) |
| tbl_ICS | SID (OFID) | Party | external_id OR party_attributes.source.ofid |
| contractor_guids | id | Party | id (same GUID) |
| tbl_ICS | ClientSpecificID | Party | external_id |
| **Personal Information** |
| tbl_ICS | FNAME, LNAME, MNAME | Party | legal_name (formatted) + party_attributes.person |
| tbl_ICS | DOB | Party | party_attributes.person.date_of_birth |
| tbl_ICS | Email | PartyContact | value (contact_type = EMAIL) |
| contractor_guids | government_id | Party | party_attributes.identity.government_id (encrypted) |
| **Address** |
| tbl_ICS | ADDR1, ADDR2, CITY, STATE, ZIP, DDCountry | PartyAddress | line1, line2, city, state_province, postal_code, country |
| **Business Information** |
| tbl_ROLLUPS | CompanyName | Party | legal_name (if ORGANIZATION) |
| tbl_ROLLUPS | TaxId | Party | party_attributes.identity.tax_id |
| Calculated | Type (direct/master/sub) | PartyRelationship | relationship_type = MASTER_SUB_CONTRACTOR |
| **Professional Info** |
| ICM Dynamic3 | DotNumber | Party | party_attributes.work.dot_number |
| ICM Dynamic3 | FmcsaNumber | Party | party_attributes.work.fmcsa_number |
| ICM Dynamic3 | DriversLicense* | Party | party_attributes.identity.drivers_license |
| **Status & Dates** |
| tbl_ICS | ICSTATUS | Party | status (mapped to ACTIVE/INACTIVE/etc.) |
| tbl_ICS | CONTDATE | ContractParty | effective_date OR party_attributes.work.contract_start |
| tbl_ICS | TERMDATE | ContractParty | end_date OR party_attributes.work.termination_date |
| tbl_ICS | TERMDELAY | Party | party_attributes.work.expected_termination_date |
| **Location** |
| tbl_LocationICS | Location | PartyRelationship | relationship_type = WORKS_AT_LOCATION |
| **Other** |
| contractor_guids | profile_photo_uri | Party | party_attributes.presentation.profile_photo_uri |
| tbl_ICS | insured_id | Party | party_attributes.work.insured_id |
| Contracts | Roles | ContractParty | role_details.role_name OR enrollment_data.role |

### 2.2 Complex Mappings

**Multiple OFIDs:**
- **Current:** Concatenated string "123,456"
- **Target:** Store in `party_attributes.source.ofids` as JSON array `[123, 456]`
- **Alternative:** Create multiple Party records with PartyRelationship linking them (SAME_AS relationship)

**Master/Sub Relationships:**
- **Current:** RollupId + OwnerSsn comparison
- **Target:** `PartyRelationship` with:
  - `relationship_type` = "MASTER_SUB_CONTRACTOR"
  - `from_party_id` = master contractor
  - `to_party_id` = subcontractor
  - `relationship_details` = `{"rollup_id": 123}`

**Contract Roles (enrollment_id filter):**
- **Current:** Joined from `Contracts` table via enrollment_id
- **Target:** Query `ContractParty` table:
  ```sql
  SELECT cp.role_details
  FROM contract_party cp
  JOIN contract c ON c.id = cp.contract_id
  JOIN enrollment e ON e.contract_id = c.id
  WHERE cp.party_id = @contractor_id
    AND e.id = @enrollment_id
  ```

### 2.3 Data Availability Assessment

| Data Element | Current Source | Target Availability | Migration Status | Notes |
|-------------|----------------|---------------------|------------------|-------|
| contractor_guid | tbl_ICS | **Available** | Party.id | Direct mapping |
| OFID(s) | tbl_ICS | **Available** | Party.external_id or party_attributes | Need OFID storage pattern decision |
| Name fields | tbl_ICS | **Available** | Party.legal_name + party_attributes.person | Requires name parsing/formatting |
| Email | tbl_ICS | **Available** | PartyContact | Requires contact record creation |
| SSN/TIN | contractor_guids, tbl_ROLLUPS | **Available** | Party.party_attributes.identity | Already encrypted, maintain encryption |
| Address | tbl_ICS | **Available** | PartyAddress | Requires address record creation |
| DOT/FMCSA | ICM Dynamic3 | **Needs Migration** | Party.party_attributes.work | ICM data must be migrated to Party JSONB |
| Driver's License | ICM Dynamic3 | **Needs Migration** | Party.party_attributes.identity | ICM data must be migrated to Party JSONB |
| Status/Dates | tbl_ICS | **Available** | Party.status + party_attributes.work | Status enum mapping needed |
| Location(s) | tbl_LocationICS | **Partial** | PartyRelationship | Requires location Party records + relationships |
| Master contractor | tbl_ROLLUPS | **Partial** | PartyRelationship | Requires relationship migration |
| Contract roles | Contracts (ICM) | **Partial** | ContractParty | Requires contract migration to ContractParty |
| Profile photo | contractor_guids | **Available** | Party.party_attributes | Direct mapping |
| InsuredId | tbl_ICS | **Available** | Party.party_attributes | Direct mapping |

**Critical Gaps:**
1. **ICM Dynamic3 data** not yet migrated to Party JSONB
2. **Location relationships** not established
3. **Contract/enrollment data** not fully migrated to new Contract/Enrollment entities
4. **Master/sub relationships** not created as PartyRelationships

---

## 3. GRAPHQL QUERY DESIGN

### 3.1 Proposed GraphQL Query

```graphql
query GetContractorById($contractorId: UUID!, $enrollmentId: UUID) {
  party(id: $contractorId) {
    id
    partyType
    legalName
    status
    externalId
    createdAt
    updatedAt

    # Parse party_attributes JSONB
    partyAttributes {
      partySubtype

      person {
        firstName
        middleName
        lastName
        dateOfBirth
      }

      organization {
        companyName
        businessType
      }

      identity {
        governmentId  # SSN/SIN
        taxId         # TIN/EIN
        driversLicense {
          number
          state
          expirationDate
        }
      }

      work {
        dotNumber
        fmcsaNumber
        contractStartDate
        terminationDate
        expectedTerminationDate
        insuredId
      }

      source {
        ofids
      }

      presentation {
        profilePhotoUri
      }
    }

    # Primary email
    contacts(filter: { contactType: EMAIL, isPrimary: true }) {
      value
      status
    }

    # Primary address
    addresses(filter: { addressType: HOME, isPrimary: true }) {
      line1
      line2
      city
      stateProvince
      postalCode
      country
      status
    }

    # Location relationships
    locationRelationships: relationshipsFrom(
      filter: { relationshipType: WORKS_AT_LOCATION, status: ACTIVE }
    ) {
      toParty {
        id
        legalName  # Location name
      }
    }

    # Master contractor relationship
    masterContractor: relationshipsTo(
      filter: { relationshipType: MASTER_SUB_CONTRACTOR, status: ACTIVE }
    ) {
      fromParty {
        id
        legalName
      }
    }

    # Contract role (if enrollment_id provided)
    contractParties(filter: { enrollmentId: $enrollmentId }) {
      roleDetails
      contract {
        id
        contractDetails
      }
    }

    # User account info
    userAccounts {
      accountId
      status
    }
  }
}
```

### 3.2 Alternative: REST Proxy Pattern

Since Party queries don't exist yet in OforceMacroServices GraphQL, the migration hub would:

1. **Receive REST request:** `GET /contractors/{contractor_id}?enrollment_id={uuid}`
2. **Query multiple GraphQL servers:**
   - Query Party data directly from `OMS_CoreReadOnlyContext` (EF Core)
   - Or build new GraphQL endpoint in Contractor Server
3. **Transform response** to match existing `ContractorOutDto` shape
4. **Return to client** with no breaking changes

**Pseudo-implementation:**
```csharp
[HttpGet("{contractor_id}")]
public async Task<IActionResult> GetContractorById(
    Guid contractor_id,
    [FromQuery] Guid? enrollment_id = null)
{
    // Option A: Direct EF Core query
    var party = await _readOnlyContext.Parties
        .Include(p => p.Addresses)
        .Include(p => p.Contacts)
        .Include(p => p.RelationshipsFrom)
        .Include(p => p.RelationshipsTo)
        .Include(p => p.ContractParties)
        .ThenInclude(cp => cp.Contract)
        .FirstOrDefaultAsync(p => p.Id == contractor_id);

    if (party == null) return NotFound();

    // Option B: GraphQL HTTP call
    var graphqlResponse = await _graphqlClient.QueryAsync<PartyResponse>(
        GetContractorByIdQuery,
        new { contractorId = contractor_id, enrollmentId = enrollment_id }
    );

    // Transform to ContractorOutDto
    var dto = MapPartyToContractorOutDto(party, enrollment_id);

    return Ok(dto);
}
```

### 3.3 Query Optimization Considerations

**DataLoaders (recommended):**
- `PartyAddressesDataLoader` - Batch load addresses
- `PartyContactsDataLoader` - Batch load contacts
- `PartyRelationshipsDataLoader` - Batch load relationships
- `ContractPartiesDataLoader` - Batch load contract roles

**Indexes required:**
```sql
CREATE INDEX idx_party_external_id ON party(external_id);
CREATE INDEX idx_party_attributes_ofids ON party USING gin((party_attributes->'source'->'ofids'));
CREATE INDEX idx_party_contact_party_type ON party_contact(party_id, contact_type, is_primary);
CREATE INDEX idx_party_address_party_type ON party_address(party_id, address_type, is_primary);
CREATE INDEX idx_party_relationship_from_type ON party_relationship(from_party_id, relationship_type, status);
CREATE INDEX idx_party_relationship_to_type ON party_relationship(to_party_id, relationship_type, status);
CREATE INDEX idx_contract_party_enrollment ON contract_party(party_id, enrollment_id);
```

---

## 4. DATA MIGRATION REQUIREMENTS

### 4.1 Pre-Migration Data Preparation

**Phase 1: Party Records Creation**
- Migrate all `tbl_ICS` contractors to `party` table
- Set `party_type` = "PERSON" (or "ORGANIZATION" for business contractors)
- Populate `party_attributes` JSONB with:
  - `person` block (firstName, lastName, middleName, dateOfBirth)
  - `identity` block (governmentId from contractor_guids, taxId from rollups)
  - `work` block (contract dates, status, insuredId)
  - `source` block (ofids array)
- Handle duplicates (multiple ICs with same contractor_guid)

**Phase 2: Related Entities**
- Create `PartyContact` records for each IC email
- Create `PartyAddress` records for each IC address
- Migrate ICM Dynamic3 data (DOT, FMCSA, DL) into `party_attributes.work` and `party_attributes.identity`

**Phase 3: Relationships**
- Create `PartyRelationship` records for:
  - Master/sub relationships (MASTER_SUB_CONTRACTOR)
  - Location assignments (WORKS_AT_LOCATION)
  - Client contracts (CONTRACTED_BY_CLIENT)

**Phase 4: Contract Data**
- Ensure Contract records exist in new `contract` table
- Create `ContractParty` records linking contractors to contracts
- Populate `role_details` JSONB with contract role info

### 4.2 Migration Scripts

**Script 1: Migrate Contractor to Party**
```sql
INSERT INTO party (id, party_type, legal_name, status, external_id, party_attributes, created_at, updated_at)
SELECT
    contractor_guid,
    'PERSON' as party_type,
    CONCAT_WS(' ', FNAME, MNAME, LNAME) as legal_name,
    CASE
        WHEN ICSTATUS = 1 THEN 'ACTIVE'
        WHEN ICSTATUS = 2 THEN 'INACTIVE'
        ELSE 'UNKNOWN'
    END as status,
    SID::text as external_id,
    jsonb_build_object(
        'party_subtype', 'CONTRACTOR',
        'person', jsonb_build_object(
            'first_name', FNAME,
            'middle_name', MNAME,
            'last_name', LNAME,
            'date_of_birth', DOB
        ),
        'identity', jsonb_build_object(
            'government_id', cg.government_id,
            'tax_id', r.TaxId
        ),
        'work', jsonb_build_object(
            'contract_start_date', CONTDATE,
            'termination_date', TERMDATE,
            'expected_termination_date', TERMDELAY,
            'insured_id', insured_id
        ),
        'source', jsonb_build_object(
            'ofids', (
                SELECT json_agg(DISTINCT SID)
                FROM Settlement_tbl_ICS ic2
                WHERE ic2.contractor_guid = ic.contractor_guid
            )
        ),
        'presentation', jsonb_build_object(
            'profile_photo_uri', cg.profile_photo_uri
        )
    ) as party_attributes,
    NOW() as created_at,
    ic.MODIFYDATE as updated_at
FROM Settlement_tbl_ICS ic
LEFT JOIN contractor_guids cg ON cg.id = ic.contractor_guid
LEFT JOIN tbl_ROLLUPS r ON r.id = ic.ROLLUPID
WHERE ic.contractor_guid IS NOT NULL
ON CONFLICT (id) DO UPDATE SET
    party_attributes = EXCLUDED.party_attributes,
    updated_at = EXCLUDED.updated_at;
```

**Script 2: Migrate ICM Data to Party Attributes**
```sql
UPDATE party p
SET party_attributes = jsonb_set(
    jsonb_set(
        party_attributes,
        '{work}',
        (party_attributes->'work')::jsonb || jsonb_build_object(
            'dot_number', d3.DotNumber,
            'fmcsa_number', d3.FmcsaNumber
        )
    ),
    '{identity}',
    (party_attributes->'identity')::jsonb || jsonb_build_object(
        'drivers_license', jsonb_build_object(
            'number', d3.DriversLicenseNumber,
            'state', d3.DriversLicenseState,
            'expiration_date', d3.DriversLicenseExpirationDate
        )
    )
)
FROM ICM_Dynamic3Business d3
JOIN Settlement_tbl_ICS ic ON ic.ID = d3.IC_ID
WHERE p.id = ic.contractor_guid;
```

**Script 3: Create PartyRelationships for Master/Sub**
```sql
INSERT INTO party_relationship (id, from_party_id, to_party_id, relationship_type, status, relationship_details, created_at, updated_at)
SELECT
    gen_random_uuid(),
    master.contractor_guid as from_party_id,
    sub.contractor_guid as to_party_id,
    'MASTER_SUB_CONTRACTOR' as relationship_type,
    'ACTIVE' as status,
    jsonb_build_object('rollup_id', r.id) as relationship_details,
    NOW(),
    NOW()
FROM Settlement_tbl_ICS sub
JOIN tbl_ROLLUPS r ON r.id = sub.ROLLUPID
JOIN Settlement_tbl_ICS master ON master.SSN = r.OwnerSsn AND master.ROLLUPID = r.id
WHERE sub.ROLLUPID != 0
  AND sub.SSN != r.OwnerSsn;
```

### 4.3 Data Validation

**Post-migration checks:**
1. Verify all contractors have Party records: `COUNT(DISTINCT contractor_guid) = COUNT(party WHERE party_subtype = 'CONTRACTOR')`
2. Verify OFID arrays populated correctly
3. Verify ICM data migrated to JSONB attributes
4. Verify master/sub relationships created
5. Verify address/contact records created
6. Validate encryption maintained for SSN/TIN

---

## 5. RISKS & MITIGATION

### 5.1 High-Risk Areas

| Risk | Impact | Likelihood | Mitigation |
|------|--------|-----------|------------|
| **Data migration incomplete** | HIGH | MEDIUM | Phased rollout with feature flags; maintain dual-write during transition |
| **JSONB query performance** | HIGH | MEDIUM | Add GIN indexes on JSONB fields; use materialized views if needed |
| **Multiple OFIDs breaking clients** | MEDIUM | LOW | Maintain comma-separated string in response during transition |
| **ICM data not migrated** | HIGH | HIGH | **BLOCKER** - Must complete ICM data migration first |
| **Encryption key mismatch** | HIGH | LOW | Validate encryption/decryption in migration scripts |
| **Master/sub logic differs** | MEDIUM | MEDIUM | Thorough testing of relationship queries |
| **Contract role query fails** | MEDIUM | MEDIUM | Maintain fallback to legacy Contracts table |
| **GraphQL N+1 queries** | MEDIUM | HIGH | Implement DataLoaders for all related entities |
| **Authorization bypass** | HIGH | LOW | Port settlement client ID logic to GraphQL resolvers |

### 5.2 Mitigation Strategies

**Strategy 1: Hybrid Query Pattern**
- Query new Party schema for available data
- Fall back to legacy tbl_ICS for missing ICM data
- Gradually reduce legacy queries as migration completes

**Strategy 2: Dual-Write Period**
- Write updates to both old and new schemas
- Validate data consistency
- Switch reads to new schema when validated

**Strategy 3: Feature Flags**
- Use Flagsmith to control rollout
- Enable per-client or per-percentage
- Quick rollback if issues detected

**Strategy 4: Response Transformation Layer**
- Build robust mapping between Party and ContractorOutDto
- Handle null/missing data gracefully
- Log discrepancies for analysis

---

## 6. COMPLEXITY ASSESSMENT

### 6.1 Technical Complexity: **HIGH**

**Factors:**
- **Multi-source data aggregation:** 4+ data sources (Settlement, ICM, DynamoDB, rollups)
- **Complex JSONB mapping:** Requires extracting/composing nested party_attributes
- **Relationship traversal:** Master/sub and location relationships
- **Conditional logic:** enrollment_id parameter changes query significantly
- **Encryption handling:** SSN/TIN encryption must be maintained
- **OFID array handling:** Change from comma-separated string to structured data

**Complexity Breakdown:**
- Data mapping: **7/10** (complex JSONB, multiple sources)
- Query design: **6/10** (relationship traversal, conditional filtering)
- Performance optimization: **8/10** (JSONB indexes, DataLoaders critical)
- Migration: **9/10** (ICM data migration blocker, relationship creation)
- Testing: **7/10** (many edge cases: multi-OFID, master/sub, encryption)

### 6.2 Business Logic Complexity: **MEDIUM**

**Factors:**
- **Contractor type determination:** Direct/master/subcontractor logic
- **Multi-client OFID handling:** Same contractor across multiple clients
- **Settlement client authorization:** Row-level security logic
- **Status mapping:** IC status codes to Party status enums
- **Date handling:** Multiple date fields with different meanings

### 6.3 Dependencies

**Blockers:**
1. **ICM data migration** - Must migrate Dynamic3 Business/User data to Party JSONB
2. **Location Party records** - Must create Party records for all locations
3. **Contract migration** - Must have Contract and ContractParty tables populated
4. **Relationship creation** - Must establish master/sub and location PartyRelationships

**Prerequisites:**
1. Party table fully populated with contractor data
2. PartyAddress and PartyContact records created
3. JSONB indexes created on party_attributes
4. DataLoaders implemented for related entities
5. GraphQL Party queries implemented (or direct EF Core access)

**Downstream Impact:**
- Other contractor endpoints depend on this pattern
- Client applications expect exact ContractorOutDto shape
- Settlement client authorization must work identically

---

## 7. EFFORT ESTIMATE

### 7.1 Development Tasks

| Task | Effort | Dependencies |
|------|--------|--------------|
| **Data Migration** | | |
| Write migration scripts (Party, Address, Contact) | 2 days | None |
| Migrate ICM data to Party JSONB | 3 days | ICM schema analysis |
| Create PartyRelationships (master/sub, location) | 2 days | Party migration complete |
| Validate migration data quality | 1 day | All migrations run |
| **Backend Development** | | |
| Design GraphQL Party query (or EF Core approach) | 1 day | Target schema review |
| Implement Party query resolver/DataLoaders | 3 days | Migration complete |
| Build REST proxy controller | 2 days | GraphQL query ready |
| Implement Party-to-ContractorOutDto mapper | 2 days | Query working |
| Port authorization logic | 1 day | Mapper complete |
| Handle enrollment_id filtering | 1 day | Contract data available |
| **Testing** | | |
| Unit tests (mapper, business logic) | 2 days | Code complete |
| Integration tests (query, authorization) | 2 days | Code complete |
| Load testing (JSONB performance) | 1 day | Integration tests pass |
| Data validation (old vs new) | 2 days | Deployed to staging |
| **Deployment** | | |
| Feature flag setup | 0.5 days | Code deployed |
| Staged rollout (1% → 100%) | 1 week | Testing complete |
| Monitoring & adjustments | Ongoing | Rollout started |

**Total Development:** 12-14 days (2-3 sprint cycles)
**Total with Migration Blockers:** 16-20 days (requires ICM migration first)

### 7.2 Resource Requirements

- **Backend Engineer:** 1 FTE for 2-3 weeks
- **Database Engineer:** 0.5 FTE for migration scripts & validation
- **QA Engineer:** 0.5 FTE for testing
- **DevOps:** 0.25 FTE for deployment & monitoring

---

## 8. RECOMMENDATION

### 8.1 Migration Approach: **PHASED MIGRATION (Recommended)**

**Phase 1: Foundation (Weeks 1-2)**
- Complete ICM data migration to Party JSONB (BLOCKER)
- Create all Party, PartyAddress, PartyContact records
- Establish PartyRelationship records
- Validate data quality

**Phase 2: Backend Implementation (Weeks 3-4)**
- Build GraphQL Party query or direct EF Core access
- Implement REST proxy in API Factory
- Build Party-to-ContractorOutDto transformer
- Port authorization logic
- Comprehensive testing

**Phase 3: Gradual Rollout (Weeks 5-6)**
- Deploy with feature flag (disabled)
- Enable for internal testing (1-5%)
- Monitor performance & correctness
- Gradually increase to 100%
- Deprecate old endpoint

**Phase 4: Optimization (Week 7+)**
- Analyze JSONB query performance
- Add additional indexes if needed
- Optimize DataLoaders
- Remove legacy code

### 8.2 Go/No-Go Decision: **GO (with conditions)**

**Recommend proceeding IF:**
1. ✅ ICM data migration is prioritized and funded
2. ✅ Team has bandwidth for 2-3 week effort
3. ✅ Business accepts phased rollout approach
4. ✅ Monitoring & rollback plan in place

**DO NOT proceed IF:**
1. ❌ ICM migration not planned/funded (BLOCKER)
2. ❌ Must have immediate migration (too many dependencies)
3. ❌ Cannot tolerate 2-3 week project timeline

### 8.3 Alternative: Defer Until After ICM Migration

**If ICM migration is not ready:**
- Keep endpoint in legacy api.contractors
- Proxy through API Factory without schema change
- Revisit after ICM data fully migrated
- Reduce risk but delays consolidation benefits

---

## 9. SUCCESS METRICS

**Migration Success:**
- ✅ 100% response parity (old vs new endpoint)
- ✅ Zero data loss or corruption
- ✅ P95 latency < 200ms (same or better than current)
- ✅ Zero authorization bypasses
- ✅ Feature flag rollout completes without rollback

**Data Quality:**
- ✅ All contractors have Party records
- ✅ All ICM data migrated to JSONB
- ✅ All relationships established correctly
- ✅ Encryption maintained for PII

**Performance:**
- ✅ JSONB query performance acceptable (<100ms)
- ✅ No N+1 query issues
- ✅ DataLoaders reduce query count by >80%

---

## 10. APPENDIX

### 10.1 Current Data Sources

**Settlement Database (SQL Server):**
- `Settlement_tbl_ICS` - Main contractor records
- `tbl_ROLLUPS` - Business entities (master contractors)
- `tbl_LocationICS` - Location assignments
- `tbl_Clients` - Client information

**ICM Database (SQL Server):**
- `ICM_Dynamic3Business` - Business profiles (DOT, FMCSA)
- `ICM_Dynamic6User` - User profiles (DL info)
- `Contracts` - Contract/enrollment data

**AWS DynamoDB:**
- `contractor_guids` - Global contractor identity (SSN, GUID)

### 10.2 Key Files

- Controller: `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorsController.cs`
- Service: `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorsService.cs`
- DTO: `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorOutDto.cs`
- Entity: `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/IcEntity.cs`
- Target Schema: `/Users/johndavenport/Documents/github/api_factory/project/feasibility_analysis/TARGET_SCHEMA_REFERENCE.md`

### 10.3 Related Endpoints

This analysis informs migration of related endpoints:
- `GET /contractors` (list endpoint)
- `PUT /contractors/{contractor_id}` (update endpoint)
- `GET /contractors/{contractor_id}/ic_ids`
- `GET /contractors/{contractor_id}/rollup_ids`
- `GET /contractors/{contractor_id}/phones`
- `GET /contractors/{contractor_id}/deposit-options`
- `GET /contractors/{contractor_id}/clients`

All share similar Party data access patterns.

---

**Document Version:** 1.0
**Last Updated:** 2026-03-05
**Author:** API Factory Migration Team
**Status:** Ready for Review
