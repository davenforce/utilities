# Feasibility Analysis: `/contractors` GET Endpoint Migration

**Endpoint**: `GET /contractors`
**Source API**: api.contractors
**Current Implementation**: `/Users/johndavenport/Documents/github/api.contractors/src/Api.Contractors/ContractorsController.cs`
**Traffic**: 2.8M requests (2.1% of total traffic)
**Analysis Date**: 2026-03-05
**Complexity Rating**: **MEDIUM**

---

## ⚠️ CRITICAL MIGRATION CONSTRAINT

**NO LEGACY TABLE QUERIES**: This migration will **ONLY** query the new PARTY schema in OforceMacroServices. We will **NOT** query:
- ❌ TBL_ICS (Settlement database)
- ❌ ICM tables (ICM database)
- ❌ DynamoDB (ContractorGuids)
- ❌ Any other legacy data sources

**Data Migration is a Hard Prerequisite**: ALL contractor data must be migrated to PARTY schema BEFORE implementing the REST API endpoints.

**Query Sources (Allowed)**:
- ✅ `party` table
- ✅ `party_address` table
- ✅ `party_contact` table
- ✅ `contract` table
- ✅ `party_relationship` table
- ✅ `xwalk_bridge` table (for legacy ID lookups)
- ✅ `user_account` table

---

## 1. CURRENT IMPLEMENTATION ANALYSIS (Legacy - For Reference Only)

### 1.1 Controller Method Signature
```csharp
[HttpGet]
[AllowAnonymous]
public async Task<IActionResult> Get(
    AttributeResponse attributeResponse,
    [FromQuery(Name = "count")] int count,
    [FromQuery(Name = "offset")] int offset,
    [FromQuery] int? icmClientId = null,
    [FromQuery(Name = "external_id")] string external_id = null,
    [FromQuery] int? of_id = null,
    [FromQuery] DateTime? createdBefore = null,
    [FromQuery] DateTime? createdAfter = null,
    [FromQuery] DateTime? updatedAfter = null)
```

### 1.2 Query Parameters

| Parameter | Type | Required | Purpose | Default |
|-----------|------|----------|---------|---------|
| `count` | int | No | Number of contractors to return | 500 (DefaultCount) |
| `offset` | int | No | Zero-based pagination offset | 0 (DefaultOffset) |
| `icmClientId` | int? | No | ICM client identifier for filtering | null |
| `external_id` | string | No | Client-specific contractor ID | null |
| `of_id` | int? | No | Openforce ID filter | null |
| `createdBefore` | DateTime? | No | Filter by contract date <= this date | null |
| `createdAfter` | DateTime? | No | Filter by contract date >= this date | null |
| `updatedAfter` | DateTime? | No | Filter by modified date >= this date | null |

**Max count**: 1000 (enforced by `Constants.MaxCount`)
**Authentication**: AllowAnonymous (but requires client ACL via `RequireSettlementClientId`)

### 1.3 Response Shape (ContractorOutDto)

The endpoint returns an array of `ContractorOutDto` objects with the following structure:

```json
{
  "Id": "guid",                              // Contractor GUID
  "OfId": "string",                          // Comma-separated OF IDs (1234,5678)
  "ContractorNumericId": 12345,              // Settlement IC ID
  "AccountId": "guid",                       // ICM Account ID
  "FirstName": "string",
  "LastName": "string",
  "MiddleName": "string",
  "Email": "string",
  "DateOfBirth": "2000-01-01T00:00:00Z",
  "Address1": "string",
  "Address2": "string",
  "City": "string",
  "State": "string",
  "Country": "USA",
  "PostalCode": "string",
  "CompanyName": "string",                   // From tbl_ROLLUPS
  "DepartmentOfTransportationNumber": "string",
  "MotorCarrierNumber": "string",
  "ProfilePhotoUri": "string",               // From AWS DynamoDB
  "DriversLicenseNumber": "string",          // From ICM tables
  "DriversLicenseState": "string",
  "DriversLicenseExpirationDate": "2025-12-31T00:00:00Z",
  "TerminationDate": "2025-01-01T00:00:00Z",
  "ContractedOn": "2024-01-01T00:00:00Z",
  "ExpectedTerminationDate": "2025-06-30T00:00:00Z",
  "Status": 1,                               // 1=Active, 2=Inactive, etc.
  "Location": "Location Name",               // First location
  "Locations": ["Location1", "Location2"],   // All locations
  "Ssn": "encrypted",                        // From AWS DynamoDB
  "Tin": "encrypted",                        // From tbl_ROLLUPS
  "InsuredId": "guid",
  "ExternalId": "client-specific-id",
  "ModifiedAt": "2026-03-01T00:00:00Z",
  "Type": "direct|master|subcontractor",     // Computed based on RollupId
  "MasterContractorId": "guid",              // If subcontractor
  "ContractRole": "Driver"                   // Only if enrollment_id provided
}
```

### 1.4 Data Sources

The endpoint aggregates data from **5 distinct sources**:

#### A. **Settlement Database** (`tbl_ICS` table)
- **DbContext**: `ContractorsDbContext`
- **Primary Entity**: `IcEntity`
- **Fields Retrieved**:
  - Basic info: Id, OfId, ContractorId (GUID), StmClientId, ExternalId
  - Personal: FirstName, LastName, MiddleName, DateOfBirth, Email
  - Address: Address1, Address2, City, State, PostalCode, Country
  - Dates: ContractedOn, ModifiedOn, TerminationDate, ExpectedTerminationDate
  - Status: Status (ICSTATUS column)
  - Phones: Phone1, Phone2
  - Identifiers: SocialSecurityNumber (encrypted), TaxId, RollupId, InsuredId
- **Joins**:
  - `tbl_CLIENTS`: Client name, CountryCode, Frequency
  - `tbl_ROLLUPS`: CompanyName, TaxId, OwnerSsn (for master/sub logic)
  - `tbl_LOCATION_IC` → `tbl_LOCATIONS`: Location names

#### B. **ICM Database** (ICM_* tables)
- **DbContext**: `IcmDbContext`
- **Service**: `IcmService`
- **Tables**:
  - `ICM_IndependentContractors`: External IDs, mapping
  - `ICM_Clients`: ICM client mapping
  - `ICM_ClientLocations`: Location hierarchy
  - ICM dynamic tables (business/user profiles)
- **Fields Retrieved** (`IcmContractorInfoEntity`):
  - `AccountId`: User account GUID
  - `DotNumber`: DOT number
  - `FmcsaNumber`: Motor Carrier number
  - `DriversLicenseNumber`
  - `DriversLicenseState`
  - `DriversLicenseExpirationDate`

#### C. **AWS DynamoDB** (ContractorGuids)
- **Service**: `ContractorGuidsService`
- **Fields Retrieved** (`ContractorGuidEntity`):
  - `Id`: Contractor GUID
  - `GovernmentId`: SSN (encrypted with TripleDES2K)
  - `ProfilePhotoUri`: Photo URL
  - `CountryCode`, `DateOfBirth`, `LastName`: For matching IC IDs

#### D. **Enrollment System** (Optional)
- **Service**: `IcmService.GetContractRoles()`
- **Only retrieved if** `enrollment_id` parameter is provided
- **Field**: `ContractRole` (Driver, Helper, etc.)

#### E. **Authorization Layer**
- **OAuth Client ID** or **X-API-KEY** header
- **Mapped to**: Settlement Client IDs via hardcoded logic or database lookup
- **Controls**: Which contractors are visible (row-level security)

---

## 2. DATA MAPPING TO TARGET SCHEMA

### 2.1 Target Entities in OforceMacroServices

The new schema uses the following entities:

#### **Party** (Unified Contractor Identity)
- **Table**: `party`
- **DbContext**: `PartyContext` (read/write) or `OMS_CoreReadOnlyContext` (read-only)
- **Key Fields**:
  - `id`: GUID (primary key)
  - `party_type`: PERSON (for contractors)
  - `legal_name`: Full name
  - `status`: ACTIVE, INACTIVE, PENDING
  - `external_id`: Maps to OfId or ExternalId
  - `party_attributes`: JSONB with extensible data
    - `person.first_name`
    - `person.last_name`
    - `person.middle_name`
    - `person.date_of_birth`
    - `identity.ssn`
    - `identity.drivers_license_number`
    - `identity.drivers_license_state`
    - `identity.drivers_license_expiration_date`
    - `work.dot_number`
    - `work.motor_carrier_number`
    - `organization.company_name` (for master contractors)
  - `created_at`, `updated_at`: Timestamps

#### **PartyAddress**
- **Table**: `party_address`
- **Fields**:
  - `party_id`: FK to Party
  - `address_type`: HOME, HEADQUARTERS
  - `line1`, `line2`, `city`, `state_province`, `postal_code`, `country`
  - `status`: ACTIVE, INACTIVE
  - `is_primary`: Boolean
  - `effective_date`, `end_date`: For history tracking

#### **PartyContact**
- **Table**: `party_contact`
- **Fields**:
  - `party_id`: FK to Party
  - `contact_type`: EMAIL, PHONE_MOBILE, PHONE_HOME
  - `value`: Email or phone number
  - `status`: ACTIVE, INACTIVE
  - `is_primary`: Boolean

#### **Contract** (New OMS Contracts Table)
- **Table**: `contract`
- **DbContext**: `ContractContext`
- **Fields**:
  - `id`: GUID
  - `contractor_party_id`: FK to Party
  - `client_party_id`: FK to Party (client)
  - `type`: DIRECT, MASTER, SUBCONTRACTOR
  - `status`: ACTIVE, INACTIVE, PENDING
  - `contract_date`: Start date
  - `termination_date`: End date
  - `expected_termination_date`
  - `contract_details`: JSONB with role, location, etc.

#### **ContractView** (vw_Contract)
- **Purpose**: Pre-joined view for GraphQL queries
- **Available in**: `GetContracts()` GraphQL query
- **Fields**: See `ContractView.cs` - includes contractor name, business name, OF ID, status, dates, etc.

#### **UserAccount**
- **Table**: `user_account`
- **DbContext**: `UserContext`
- **Links**: Party to authentication system
- **Field**: `party_id` (maps to AccountId)

### 2.2 Field Mapping Table

| Current Field | Source | Target Entity | Target Field | Notes |
|---------------|--------|---------------|--------------|-------|
| `Id` | tbl_ICS.contractor_guid | Party | `id` | Direct mapping |
| `OfId` | tbl_ICS.SID | Party | `external_id` | Or `party_attributes.legacy.of_id` |
| `FirstName` | tbl_ICS.FNAME | Party | `party_attributes.person.first_name` | |
| `LastName` | tbl_ICS.LNAME | Party | `party_attributes.person.last_name` | |
| `MiddleName` | tbl_ICS.MNAME | Party | `party_attributes.person.middle_name` | |
| `Email` | tbl_ICS.Email | PartyContact | `value` (type=EMAIL) | |
| `DateOfBirth` | tbl_ICS.DOB | Party | `party_attributes.person.date_of_birth` | |
| `Address1` | tbl_ICS.ADDR1 | PartyAddress | `line1` | |
| `Address2` | tbl_ICS.ADDR2 | PartyAddress | `line2` | |
| `City` | tbl_ICS.CITY | PartyAddress | `city` | |
| `State` | tbl_ICS.STATE | PartyAddress | `state_province` | |
| `PostalCode` | tbl_ICS.ZIP | PartyAddress | `postal_code` | |
| `Country` | tbl_CLIENTS.CountryCode | PartyAddress | `country` | |
| `CompanyName` | tbl_ROLLUPS.CompanyName | Party | `party_attributes.organization.company_name` | For master contractors |
| `Status` | tbl_ICS.ICSTATUS | Contract | `status` (map 1→ACTIVE, 2→INACTIVE) | |
| `ContractedOn` | tbl_ICS.CONTDATE | Contract | `contract_date` | |
| `TerminationDate` | tbl_ICS.TERMDATE | Contract | `termination_date` | |
| `ExpectedTerminationDate` | tbl_ICS.TERMDELAY | Contract | `expected_termination_date` | |
| `ModifiedAt` | tbl_ICS.MODIFYDATE | Party | `updated_at` | |
| `Location` | tbl_LOCATIONS.Location | Contract | `contract_details.location_name` | Or PartyRelationship |
| `Locations` | Multiple tbl_LOCATIONS | Multiple PartyRelationship | `relationship_type=WORKS_AT_LOCATION` | |
| `Ssn` | DynamoDB | Party | `party_attributes.identity.ssn` | Encrypted |
| `Tin` | tbl_ROLLUPS.TaxId | Party | `party_attributes.identity.tax_id` | For businesses |
| `Type` | Computed from RollupId | Contract | `type` (DIRECT/MASTER/SUBCONTRACTOR) | |
| `MasterContractorId` | tbl_ROLLUPS.OwnerSsn → GUID | Contract | `master_contract_id` | Or PartyRelationship |
| `ContractRole` | ICM enrollment data | Contract | `contract_details.roles` | JSONB array |
| `DotNumber` | ICM tables | Party | `party_attributes.work.dot_number` | |
| `MotorCarrierNumber` | ICM tables | Party | `party_attributes.work.motor_carrier_number` | |
| `DriversLicenseNumber` | ICM tables | Party | `party_attributes.identity.drivers_license_number` | |
| `DriversLicenseState` | ICM tables | Party | `party_attributes.identity.drivers_license_state` | |
| `DriversLicenseExpirationDate` | ICM tables | Party | `party_attributes.identity.drivers_license_expiration_date` | |
| `ProfilePhotoUri` | DynamoDB | Party | `party_attributes.media.profile_photo_uri` | |
| `InsuredId` | tbl_ICS.insured_id | Contract | `contract_details.insured_id` | |
| `ExternalId` | tbl_ICS.ClientSpecificID | Party | `external_id` | Client-facing ID |
| `AccountId` | ICM tables | UserAccount | `id` | Links Party to authentication |
| `Phone1`, `Phone2` | tbl_ICS | PartyContact | `value` (type=PHONE_HOME/PHONE_MOBILE) | |

---

## 3. TARGET GRAPHQL QUERY DESIGN

### 3.1 Existing GraphQL Endpoint

The OforceMacroServices **Contractor Server** already provides a `GetContracts()` query that is **partially suitable**:

**File**: `/Users/johndavenport/Documents/github/OforceMacroServices/Servers/Contractor/GraphQL/Queries/ContractsQueries.cs`

```graphql
query GetContracts(
  $clientId: Guid
  $locationId: FilterByGuid
  $enrollmentPackageId: FilterByGuid
  $contractType: ContractType
  $contractRole: [ContractRole!]
  $contractStatus: [ContractStatus!]
  $masterOfId: [Int!]
  $contractorName: [String!]
  $businessId: [Int!]
  $businessName: [String!]
  $ofId: [Int!]
  $clientCode: [String!]
  $contractorStatus: [AdvancedContractorStatus!]
) {
  getContracts(
    clientId: $clientId
    locationId: $locationId
    enrollmentPackageId: $enrollmentPackageId
    contractType: $contractType
    contractRole: $contractRole
    contractStatus: $contractStatus
    masterOfId: $masterOfId
    contractorName: $contractorName
    businessId: $businessId
    businessName: $businessName
    ofId: $ofId
    clientCode: $clientCode
    contractorStatus: $contractorStatus
  ) {
    nodes {
      id
      accountId
      contractorGuid
      clientId
      clientName
      enrollmentPackageName
      masterContractorGuid
      masterContractorId
      masterContractId
      masterBusinessName
      masterOfId
      masterLocationId
      masterEnrollmentId
      enrollmentId
      contractType
      contractRole
      contractStatus
      contractorStatus
      createdDate
      updatedDate
      externalId
      enrollmentPackageId
      locationId
      locationName
      masterContractorName
      businessName
      icId
      contractorId
      contractDate
      originalContractDate
      subLocationMatchingRequired
      contractor {
        id
        clientId
        ofId
        clientCode
        accountId
        contractorId
        contractorGuid
        contractDate
        firstName
        lastName
        businessName
        businessId
        status
      }
    }
    pageInfo {
      hasNextPage
      hasPreviousPage
      startCursor
      endCursor
    }
    totalCount
  }
}
```

### 3.2 Gap Analysis: GetContracts vs. /contractors Endpoint

| Feature | GetContracts (OMS) | /contractors (Current) | Gap |
|---------|-------------------|------------------------|-----|
| Pagination | Cursor-based (max 200/page) | Offset-based (max 1000/page) | ✅ Needs transformation |
| Filters | ofId, clientId, contractorName, status | ofId, externalId, icmClientId, dates | ⚠️ Missing date filters |
| Date Filters | None | createdBefore, createdAfter, updatedAfter | ❌ **MISSING** |
| Contractor Details | Basic (firstName, lastName, ofId) | Full (address, phone, license, etc.) | ❌ **MISSING** |
| Address Data | Not included | Full address (line1, line2, city, state, etc.) | ❌ **MISSING** |
| Contact Data | Not included | Email, Phone1, Phone2 | ❌ **MISSING** |
| License Data | Not included | DL number, state, expiration | ❌ **MISSING** |
| DOT/MC Numbers | Not included | DOT, FMCSA numbers | ❌ **MISSING** |
| Profile Photo | Not included | ProfilePhotoUri | ❌ **MISSING - do not port** |
| SSN/TIN | Not included | Encrypted SSN, TIN | ❌ **MISSING** |
| Master/Sub Logic | MasterContractorId, MasterOfId | Type (direct/master/sub), MasterContractorId | ✅ Present |
| Location Data | locationName (single) | Location, Locations (array) | ⚠️ Partial |
| Authorization | Policy-based (ReadContractors) | Client ACL (stmClientId) | ⚠️ Needs mapping |

### 3.3 Required New GraphQL Query

To fully support the `/contractors` endpoint, we need **EITHER**:

**Option A: Extend GetContracts Query**
- Add date filtering parameters: `contractedBefore`, `contractedAfter`, `updatedAfter`
- Extend `ContractorInfo` nested type to include:
  - Full address fields
  - Contact methods (email, phones)
  - License details
  - DOT/MC numbers
  - Profile photo
  - Encrypted PII (SSN, TIN) - if authorized
- Add support for `externalId` filter

**Option B: Create New GetContractors Query**
```graphql
query GetContractors(
  $clientId: Guid!
  $count: Int = 500
  $offset: Int = 0
  $externalId: String
  $ofId: Int
  $createdBefore: DateTime
  $createdAfter: DateTime
  $updatedAfter: DateTime
) {
  getContractors(
    clientId: $clientId
    count: $count
    offset: $offset
    externalId: $externalId
    ofId: $ofId
    createdBefore: $createdBefore
    createdAfter: $createdAfter
    updatedAfter: $updatedAfter
  ) {
    # Full ContractorOutDto shape
  }
}
```

### 3.4 Data Retrieval Strategy

**PARTY Schema Only - No Legacy Queries**

All data will be retrieved from the new PARTY schema tables. **No queries to TBL_ICS, ICM, or DynamoDB.**

**Single Query Approach** (Recommended):

```sql
-- Query PARTY schema with all needed joins
SELECT
    p.id,
    p.legal_name,
    p.status,
    p.party_attributes,
    pa.line1 AS address1,
    pa.line2 AS address2,
    pa.city,
    pa.state_province AS state,
    pa.postal_code,
    pa.country,
    pc_email.value AS email,
    pc_phone_mobile.value AS phone_mobile,
    pc_phone_home.value AS phone_home,
    c.contract_date AS contracted_on,
    c.termination_date,
    c.expected_termination_date,
    c.status AS contract_status,
    c.type AS contract_type,
    c.contract_details,
    pr_master.from_party_id AS master_party_id,
    xwalk_ic.external_id AS ic_id,
    xwalk_guid.external_id AS contractor_guid,
    ua.id AS account_id
FROM party p
JOIN contract c ON c.contractor_party_id = p.id
LEFT JOIN party_address pa
    ON pa.party_id = p.id
    AND pa.is_primary = true
    AND pa.status = 'ACTIVE'
LEFT JOIN party_contact pc_email
    ON pc_email.party_id = p.id
    AND pc_email.contact_type = 'EMAIL'
    AND pc_email.is_primary = true
LEFT JOIN party_contact pc_phone_mobile
    ON pc_phone_mobile.party_id = p.id
    AND pc_phone_mobile.contact_type = 'PHONE_MOBILE'
LEFT JOIN party_contact pc_phone_home
    ON pc_phone_home.party_id = p.id
    AND pc_phone_home.contact_type = 'PHONE_HOME'
LEFT JOIN party_relationship pr_master
    ON pr_master.to_party_id = p.id
    AND pr_master.relationship_type = 'MASTER_SUB_CONTRACTOR'
LEFT JOIN xwalk_bridge xwalk_ic
    ON xwalk_ic.party_id = p.id
    AND xwalk_ic.id_type = 'IC_ID'
LEFT JOIN xwalk_bridge xwalk_guid
    ON xwalk_guid.party_id = p.id
    AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN user_account ua
    ON ua.party_id = p.id
WHERE c.client_party_id = :client_party_id
  -- Apply filters from query params
ORDER BY p.legal_name
LIMIT :count OFFSET :offset
```

**Key Data Sources:**

1. ✅ **party** table: Names, status, party_attributes (DOT, license, SSN, etc.)
2. ✅ **party_address** table: Address fields
3. ✅ **party_contact** table: Email and phones
4. ✅ **contract** table: Contract dates, status, type, details
5. ✅ **party_relationship** table: Master/sub relationships
6. ✅ **xwalk_bridge** table: Legacy IDs (IC_ID, CONTRACTOR_GUID)
7. ✅ **user_account** table: Authentication account ID

**All fields from party_attributes JSONB:**
- `person.first_name`, `person.last_name`, `person.middle_name`
- `person.date_of_birth`
- `identity.ssn`, `identity.tax_id`
- `identity.drivers_license_number`, `identity.drivers_license_state`, `identity.drivers_license_expiration_date`
- `work.dot_number`, `work.motor_carrier_number`
- `media.profile_photo_uri`
- `organization.company_name` (for master contractors)
- `legacy.external_id` (client-specific ID)

---

## 4. COMPLEXITY ASSESSMENT

### 4.1 Technical Complexity: **MEDIUM**

**Factors Contributing to Complexity**:

1. **Multiple Data Sources** (HIGH complexity)
   - Current: 5 distinct sources (Settlement DB, ICM DB, DynamoDB, Authorization, Enrollment)
   - Target: 3 sources (Party, Contract, PartyAddress/Contact)
   - **Challenge**: Need to migrate/synchronize data from legacy sources to new schema
   - **Mitigation**: Use `vw_Contract` view which bridges old and new systems

2. **Data Transformation** (MEDIUM complexity)
   - 35+ fields to map
   - Type conversions: Status codes (1→ACTIVE), Type computation (rollup logic)
   - Aggregations: Multiple OfIds, Locations array
   - Encrypted PII: SSN/TIN decryption
   - **Challenge**: Maintaining backward compatibility with existing DTO shape

3. **Pagination Differences** (LOW complexity)
   - Current: Offset-based (SQL SKIP/TAKE)
   - Target: Cursor-based (HotChocolate paging)
   - **Mitigation**: Transform cursor to offset in REST proxy layer

4. **Authorization Model** (MEDIUM complexity)
   - Current: Settlement Client ID (stmClientId) row-level security
   - Target: Policy-based (ReadContractors) + client scoping
   - **Challenge**: Mapping OAuth Client IDs to new authorization context
   - **Required**: Maintain ACL compatibility

5. **Performance** (MEDIUM complexity)
   - Current: N+1 queries mitigated by batching (GetContractorInfo, GetContractorGuidEntities)
   - Target: Similar pattern required (batch Party lookups)
   - **Challenge**: 2.8M requests/month means optimization is critical
   - **Risk**: GraphQL over-fetching if not careful

### 4.2 Data Migration Complexity: **HIGH**

**Pre-requisites**:
- ✅ Party table populated with contractor data (from tbl_ICS)
- ✅ PartyAddress populated with addresses
- ✅ PartyContact populated with emails/phones
- ✅ Contract table populated with contract records
- ✅ PartyRelationship populated with master/sub relationships
- ⚠️ Encrypted PII migrated to party_attributes
- ⚠️ ICM data (DOT, license, etc.) migrated to party_attributes

**Current State**: Based on TARGET_SCHEMA_REFERENCE.md, the new schema exists but migration status is **UNKNOWN**.

### 4.3 Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| **Data completeness** | HIGH | HIGH | Run data quality checks; fallback to legacy DB if missing |
| **Performance regression** | MEDIUM | HIGH | Load testing; implement caching; optimize GraphQL query |
| **Authorization bypass** | LOW | CRITICAL | Thorough testing of ACL logic; security audit |
| **PII exposure** | LOW | CRITICAL | Ensure encryption maintained; audit log access |
| **Pagination inconsistency** | LOW | MEDIUM | Document cursor vs. offset behavior; client education |
| **Breaking changes** | MEDIUM | HIGH | Maintain exact DTO shape; version API if needed |
| **Date filter accuracy** | MEDIUM | MEDIUM | Validate date filtering matches SQL Server semantics |

---

## 5. DEPENDENCIES

### 5.1 Schema Dependencies

✅ **Available**:
- Party entity exists
- PartyAddress entity exists
- PartyContact entity exists
- Contract entity exists
- PartyRelationship entity exists
- vw_Contract view exists
- GetContracts GraphQL query exists (partially suitable)

❌ **Missing/Unknown**:
- Date filtering on vw_Contract (createdBefore, createdAfter, updatedAfter)
- Full contractor details in ContractResponseModel
- Authorization mapping (OAuth Client ID → OMS client scoping)
- PII decryption service in GraphQL layer

### 5.2 Service Dependencies

**Required Services**:
1. **ContractsService**: Exists (query vw_Contract)
2. **PartyService**: Unknown - may need to create
3. **AuthorizationService**: Needs enhancement for client scoping
4. **EncryptionService**: Unknown - for SSN/TIN decryption
5. **FeatureFlagService**: Exists (Flagsmith integration)

**External Dependencies**:
- ❌ Settlement Database - **NOT QUERIED** (data must be pre-migrated to PARTY)
- ❌ ICM Database - **NOT QUERIED** (data must be pre-migrated to PARTY)
- ❌ DynamoDB (ContractorGuids) - **NOT QUERIED** (PII must be in party_attributes)
- ⚠️ OpenForce API Client - may still be needed for writes/updates (TBD)

### 5.3 Migration Roadmap Dependencies

**BLOCKING (Must Complete Before REST API Implementation)**:
1. ✅ **Data migration from tbl_ICS → party** (with party_attributes JSONB)
   - All contractor records migrated
   - All PII fields populated (SSN, DOB, etc.)
   - All work fields populated (DOT, MC number, license)
2. ✅ **Data migration from tbl_ICS → party_address**
   - All contractor addresses migrated
   - Primary address flagged correctly
3. ✅ **Data migration from tbl_ICS → party_contact**
   - All emails and phones migrated
   - Contact types mapped correctly
4. ✅ **Data migration from tbl_ICS → contract**
   - All contractor-client relationships migrated
   - Contract dates, status, type populated
5. ✅ **Data migration from tbl_ICS → party_relationship**
   - Master/sub relationships established
   - Client relationships established
6. ✅ **Data migration from tbl_ICS → xwalk_bridge**
   - IC_ID, CONTRACTOR_GUID mappings populated
7. ✅ **Data migration from ICM → party_attributes**
   - DOT, license, motor carrier numbers migrated
8. ✅ **Data migration from DynamoDB → party_attributes**
   - PII (SSN, TIN) migrated and encrypted
   - Profile photos migrated
9. ✅ Authorization context migration (OAuth → OMS policies)

**Non-Blocking**:
1. Feature flag setup (can gate behind flag)
2. Cursor-based pagination (can transform in proxy)
3. Performance optimization (can iterate post-launch)

**⚠️ CRITICAL**: The REST API **CANNOT** be implemented until ALL data migration is complete. There is no fallback to legacy databases.

---

## 6. MIGRATION STRATEGY

### 6.1 Recommended Approach: **Incremental Proxy Migration**

**Phase 1: REST Proxy with Legacy Fallback (Week 1-2)**
```
Client Request → API Factory REST Endpoint
                 ↓
                 Check Feature Flag
                 ↓
        ┌────────┴─────────┐
        ↓                  ↓
   GraphQL (New)      Legacy API (Fallback)
   OforceMacroServices   api.contractors
        ↓                  ↓
   Response Transformation
        ↓
   ContractorOutDto (Same Shape)
        ↓
   Client Response
```

**Phase 2: Gradual Rollout (Week 3-4)**
- 10% traffic → GraphQL (monitor performance, data accuracy)
- 50% traffic → GraphQL (validate at scale)
- 100% traffic → GraphQL (full migration)

**Phase 3: Legacy Deprecation (Week 5+)**
- Disable legacy endpoint
- Remove fallback logic
- Optimize GraphQL-native features

### 6.2 Implementation Steps

**Step 1: Extend GraphQL Schema**
1. Add date filters to GetContracts or create GetContractors query
2. Extend ContractResponseModel to include:
   - Address fields (from PartyAddress join)
   - Contact fields (from PartyContact join)
   - License/DOT fields (from party_attributes)
   - Profile photo (from party_attributes)
3. Add authorization context for client scoping

**Step 2: Implement REST Proxy Controller**
```csharp
[Route("api/contractors")]
[ApiController]
public class ContractorsProxyController : ControllerBase
{
    private readonly IGraphQLClient _graphqlClient;
    private readonly IAuthorizationService _authService;
    private readonly IFeatureFlagService _featureFlags;

    [HttpGet]
    public async Task<IActionResult> Get(
        [FromQuery] int count = 500,
        [FromQuery] int offset = 0,
        [FromQuery] int? icmClientId = null,
        [FromQuery] string external_id = null,
        [FromQuery] int? of_id = null,
        [FromQuery] DateTime? createdBefore = null,
        [FromQuery] DateTime? createdAfter = null,
        [FromQuery] DateTime? updatedAfter = null)
    {
        // 1. Resolve client authorization
        var clientId = await ResolveClientId(icmClientId);

        // 2. Check feature flag
        var useGraphQL = await _featureFlags.IsEnabled("oms_contractors_endpoint");

        if (!useGraphQL)
        {
            // Fallback to legacy API
            return await CallLegacyApi(...);
        }

        // 3. Build GraphQL query
        var query = @"
            query GetContractors($clientId: Guid!, $count: Int!, $offset: Int!, ...) {
                getContractors(clientId: $clientId, count: $count, offset: $offset, ...) {
                    nodes { ... }
                    totalCount
                }
            }";

        // 4. Execute GraphQL query
        var result = await _graphqlClient.SendQueryAsync(query, new {
            clientId,
            count,
            offset,
            externalId = external_id,
            ofId = of_id,
            createdBefore,
            createdAfter,
            updatedAfter
        });

        // 5. Transform to ContractorOutDto[]
        var contractors = result.Data.GetContractors.Nodes
            .Select(MapToContractorOutDto)
            .ToList();

        return Ok(contractors);
    }

    private ContractorOutDto MapToContractorOutDto(ContractorResponseModel gql)
    {
        return new ContractorOutDto
        {
            Id = gql.ContractorGuid,
            OfId = gql.Contractor?.OfId?.ToString(),
            FirstName = gql.Contractor?.FirstName,
            // ... map all 35+ fields
        };
    }
}
```

**Step 3: Data Validation**
1. Run parallel queries (GraphQL vs. Legacy) for 1000 sample contractors
2. Compare field-by-field (allow for expected differences like sorting)
3. Log discrepancies for investigation
4. Fix data migration issues before rollout

**Step 4: Load Testing**
1. Target: 2.8M requests/month ≈ 1.08 req/sec average, ~50 req/sec peak
2. Test pagination (offset 0, 500, 5000)
3. Test filters (ofId, externalId, date ranges)
4. Measure latency: Target < 500ms p95 (match current API)

**Step 5: Monitoring & Rollback**
1. Deploy feature flag (default: OFF)
2. Enable for internal clients (10%)
3. Monitor: Error rate, latency, data accuracy
4. Rollback plan: Flip feature flag to OFF
5. Gradual rollout: 25% → 50% → 100%

---

## 7. DEVELOPMENT EFFORT ESTIMATE

### 7.1 Breakdown by Component

| Task | Hours | Dependencies | Notes |
|------|-------|--------------|-------|
| **GraphQL Schema Extension** | 16 | Data migration | Extend GetContracts or create GetContractors |
| - Add date filters | 4 | | createdBefore, createdAfter, updatedAfter |
| - Extend ContractorInfo type | 8 | Party data migrated | Address, contact, license fields |
| - Add PartyAddress resolver | 2 | | Join to party_address table |
| - Add PartyContact resolver | 2 | | Join to party_contact table |
| **REST Proxy Controller** | 24 | GraphQL schema | New controller in API Factory |
| - Endpoint implementation | 8 | | Query parameters, routing |
| - Authorization mapping | 6 | | OAuth → clientId resolution |
| - GraphQL client integration | 4 | | Query builder, HTTP client |
| - Response transformation | 6 | | ContractorResponseModel → ContractorOutDto |
| **Data Validation** | 16 | | |
| - Parallel query tool | 8 | | Compare legacy vs. GraphQL |
| - Field-by-field comparison | 4 | | Automated test suite |
| - Discrepancy investigation | 4 | | Fix data migration gaps |
| **Testing** | 24 | | |
| - Unit tests (proxy controller) | 8 | | Mock GraphQL client |
| - Integration tests | 8 | | Real GraphQL endpoint |
| - Load testing | 8 | | 2.8M req/month simulation |
| **Feature Flag Setup** | 4 | | Flagsmith integration |
| **Documentation** | 8 | | Internal docs, runbook |
| **Rollout & Monitoring** | 16 | | Gradual rollout, observability |

**Subtotal**: 108 hours (≈ **13.5 developer days**)

### 7.2 Additional Considerations

**Not Included in Estimate**:
- ❌ Data migration (tbl_ICS → Party): Separate project
- ❌ Authorization redesign: Assume mapping logic exists
- ❌ PII encryption/decryption: Assume service exists

**Risks to Estimate**:
- 🔴 **High Risk**: Data migration gaps discovered during validation (+40 hours)
- 🟡 **Medium Risk**: Performance optimization needed (+16 hours)
- 🟡 **Medium Risk**: Authorization complexity higher than expected (+16 hours)
- 🟢 **Low Risk**: GraphQL schema already supports all fields (-24 hours)

**Realistic Range**: **13.5 to 23.5 days** (with risks)

---

## 8. RECOMMENDATIONS

### 8.1 GO/NO-GO: **CONDITIONAL GO**

**Proceed with migration IF**:
1. ✅ Data migration from tbl_ICS to Party is **complete and validated**
2. ✅ vw_Contract view includes all contractor fields (or joins are performant)
3. ✅ Authorization mapping (OAuth → clientId) is **well-defined**
4. ✅ PII decryption service is **available and audited**

**BLOCK migration IF**:
1. ❌ Data quality issues in Party/Contract tables
2. ❌ Authorization model not finalized
3. ❌ Performance testing shows regressions

### 8.2 Priority: **MEDIUM-HIGH**

**Justification**:
- ✅ High traffic endpoint (2.8M requests/month)
- ✅ Foundational for other contractor endpoints
- ⚠️ Medium complexity (not trivial, not insurmountable)
- ⚠️ Requires data migration to be complete

**Sequencing**: Migrate **AFTER**:
1. Low-complexity endpoints (e.g., `/contractors/{id}/ic_ids`)
2. Data migration validation
3. Authorization framework stabilization

### 8.3 Optimization Opportunities

**Quick Wins**:
1. **Caching**: Cache Party data (address, contacts) for 5 minutes
2. **Projection**: Only query fields needed (GraphQL field selection)
3. **Batching**: Use DataLoader pattern for Party lookups

**Future Enhancements**:
1. Cursor-based pagination (more efficient for large offsets)
2. GraphQL subscriptions (real-time updates)
3. Remove legacy DTO shape, use pure GraphQL schema

---

## 9. OPEN QUESTIONS

1. **Data Migration Status**: Are Party, PartyAddress, PartyContact tables fully populated from tbl_ICS?
   - **Action**: Run data quality query to verify completeness
   - **Owner**: Data Engineering team

2. **Authorization Mapping**: How do we map OAuth Client IDs to OMS client context?
   - **Current**: Hardcoded switch statement in ContractorsService
   - **Target**: Database table or policy provider?
   - **Owner**: Security/Platform team

3. **PII Handling**: Where is SSN/TIN encrypted in new schema?
   - **Current**: DynamoDB (ContractorGuids) with TripleDES2K
   - **Target**: party_attributes JSONB? Still encrypted?
   - **Owner**: Security team

4. **ICM Data Migration**: Have DOT, license, etc. been migrated to party_attributes?
   - **Tables**: ICM_IndependentContractors, ICM dynamic tables
   - **Target**: party_attributes.work, party_attributes.identity
   - **Owner**: Data Engineering team

5. **Performance SLA**: What is the target latency for this endpoint?
   - **Current**: Unknown (measure baseline)
   - **Target**: < 500ms p95?
   - **Owner**: Product team

6. **Date Filter Semantics**: Do createdBefore/createdAfter use contract_date or created_at?
   - **Current**: Uses tbl_ICS.CONTDATE (ContractedOn)
   - **Ambiguity**: "created" suggests created_at timestamp
   - **Owner**: API team (clarify with consumers)

---

## 10. APPENDIX

### 10.1 Current Endpoint Usage Statistics

| Metric | Value | Source |
|--------|-------|--------|
| Total Requests | 2.8M/month | Traffic analysis |
| Percentage of Traffic | 2.1% | API Gateway metrics |
| Avg Response Time | TBD | Need baseline measurement |
| P95 Response Time | TBD | Need baseline measurement |
| Error Rate | TBD | Need baseline measurement |
| Top Consumers | TBD | Need OAuth client analysis |

**Action Item**: Gather baseline metrics before migration.

### 10.2 Related Endpoints to Migrate Together

These endpoints share the same data model and should be migrated in the same phase:

1. `GET /contractors/{contractor_id}` - Single contractor detail
2. `GET /contractors/search` - Name-based search
3. `GET /contractors/{contractor_id}/clients` - Contractor's clients
4. `PUT /contractors/{contractor_id}` - Update contractor

**Reason**: Shared ContractorOutDto shape, same GraphQL schema.

### 10.3 SQL Query Performance Baseline

**Current Query** (simplified):
```sql
SELECT ic.*, c.Name, r.CompanyName, loc.Location
FROM tbl_ICS ic
LEFT JOIN tbl_CLIENTS c ON ic.CLIENTID = c.Id
LEFT JOIN tbl_ROLLUPS r ON ic.ROLLUPID = r.Id
LEFT JOIN tbl_LOCATION_IC lic ON ic.Id = lic.ICID
LEFT JOIN tbl_LOCATIONS loc ON lic.LOCID = loc.Id
WHERE ic.contractor_guid IS NOT NULL
  AND ic.CLIENTID = @stmClientId
  AND (@externalId IS NULL OR ic.ClientSpecificID = @externalId)
  AND (@ofId IS NULL OR ic.SID = @ofId)
  AND (@createdBefore IS NULL OR ic.CONTDATE <= @createdBefore)
  AND (@createdAfter IS NULL OR ic.CONTDATE >= @createdAfter)
  AND (@updatedAfter IS NULL OR ic.MODIFYDATE >= @updatedAfter)
ORDER BY ic.LNAME, ic.FNAME
OFFSET @offset ROWS
FETCH NEXT @count ROWS ONLY
```

**Indexes Required** (verify exist):
- `tbl_ICS.CLIENTID`
- `tbl_ICS.contractor_guid`
- `tbl_ICS.ClientSpecificID`
- `tbl_ICS.SID`
- `tbl_ICS.CONTDATE`
- `tbl_ICS.MODIFYDATE`

---

## SUMMARY

**Complexity**: MEDIUM
**Effort**: 13.5 to 23.5 developer days
**Risk**: MEDIUM (data migration dependency)
**Recommendation**: CONDITIONAL GO (verify data migration first)
**Priority**: MEDIUM-HIGH (foundational endpoint, high traffic)

**Key Success Factors**:
1. ✅ Complete data migration to Party/Contract tables
2. ✅ Performance testing shows no regression
3. ✅ Feature flag rollout with monitoring
4. ✅ Fallback to legacy API available
5. ✅ Authorization mapping well-defined

**Next Steps**:
1. Validate data migration completeness (Data Engineering)
2. Measure baseline performance (DevOps)
3. Clarify authorization mapping (Security team)
4. Begin GraphQL schema extension (Backend team)
5. Implement REST proxy with feature flag (Backend team)
