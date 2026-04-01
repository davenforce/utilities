# Research: GET /contractors/{contractor_id}

## Legacy Implementation

### Controller
**File**: `api.contractors/src/Api.Contractors/ContractorsController.cs:204-224`

```csharp
[AllowAnonymous]
[HttpGet("{contractor_id}")]
public Task<IActionResult> Get(
    AttributeResponse attributeResponse,
    Guid contractor_id,
    [FromQuery] int? icmClientId = null,
    [FromQuery] Guid? enrollment_id = null)
{
    if (Guid.Empty == contractor_id)
        return ((IActionResult)BadRequest("contractor_id is required")).AsTask();

    return RequireSettlementClientId(Optional(icmClientId), attributeResponse, async stmClientIds =>
    {
        var contractor = await _contractorsService.GetContractor(contractor_id, stmClientIds, enrollment_id);
        if (contractor == null) return NotFound();
        return Ok(contractor);
    });
}
```

**Key behaviors**:
- Route: `GET /contractors/{contractor_id}`
- Optional query params: `icmClientId`, `enrollment_id`
- Returns 404 if contractor not found
- Returns 400 if contractor_id is empty GUID
- Authorization wrapper: `RequireSettlementClientId`

### Service Layer
**File**: `api.contractors/src/Api.Contractors/ContractorsService.cs:250-279`

**Data flow**:
1. Query tbl_ICS for contractor records (may return multiple due to duplication)
2. Extract OfIds and take first contractor record
3. Fetch contract role from ICM (if enrollment_id provided)
4. Fetch ContractorGuidEntity from AWS service
5. Fetch ICM contractor info (DOT, FMCSA, driver's license)
6. Fetch master contractor GUID by rollup_id
7. Map all data sources to ContractorOutDto

**Method signature**:
```csharp
public virtual async Task<ContractorOutDto> GetContractor(
    Guid contractorId,
    IEnumerable<int> stmClientIds,
    Guid? enrollmentId = null)
```

### Repository/Data Access
**File**: `api.contractors/src/Api.Contractors/ContractorsRepository.cs:69-101`

**Database operations**:
- **Table**: `tbl_ICS` (IndependentContractors)
- **Query logic**:
  - Filter by `contractor_id` (GUID)
  - Filter by settlement client IDs (with special handling for `FullAccessToStmClientsId`)
  - Include: Client, Locations (with ICLocation), Rollup
  - Order by ModifiedOn descending
  - EF Core: AsNoTracking

**Rollup enrichment**:
- Queries `Rollups` table by SSN (`OwnerSsn`)
- Attempts to find rollup matching IC's current RollupId
- Falls back to first rollup if no exact match

**File**: `api.contractors/src/Api.Contractors/IcmRepository.cs:104-122`

**ICM Database operations**:
- **Tables**:
  - `UserExternalSystemIds` (maps IcId to ICM UserId)
  - `Users` (account info)
  - `Dynamic_3_Business` (FMCSA_Number, DOT_Number)
  - `Dynamic_6_User` (driver's license info)
- **Query**: LEFT JOINs to get business and user profile data

### Response DTO
**File**: `api.contractors/src/Api.Contractors/ContractorOutDto.cs`

**ContractorOutDto fields** (~40 fields):
- **Identity**: Id (GUID), ContractorNumericId (int), AccountId (GUID)
- **Personal**: FirstName, LastName, MiddleName, DateOfBirth, SocialSecurityNumber
- **Contact**: Email, Phone1, Phone2, PhoneNumbers (list)
- **Address**: Address1, Address2, City, State, PostalCode, Country
- **Business**: CompanyName, TaxId, ExternalId, OfId
- **Professional**: DepartmentOfTransportationNumber, MotorCarrierNumber, DriversLicenseNumber, DriversLicenseState, DriversLicenseExpirationDate
- **Status**: Status (int), ContractedOn, TerminationDate, ExpectedTerminationDate
- **Relationships**: MasterContractorId, ContractRole
- **Metadata**: ModifiedAt, Type, Locations (list)

## Authorization

**Auth pattern**: `RequireSettlementClientId`

**File**: `api.contractors/src/Api.Contractors/ContractorsController.cs:396-431`

**Logic**:
1. Extract OAuth `client_id` from JWT token
2. Extract `X-API-KEY` header (GUID)
3. Look up settlement client ID from OAuth client or icmClientId param
4. If settlement client ID is 0 or invalid: return 403 Forbidden
5. Special handling for `FullAccessToStmClientsId` constant (value: 0)

**Required headers**:
- `Authorization: Bearer <JWT>`
  - JWT must contain `client_id` claim
- `X-API-KEY: <guid>` (optional, used as fallback)

**Query params**:
- `icmClientId` (optional): Override settlement client lookup

## Business Rules

1. **Multi-record handling**: Query may return multiple IC records due to data duplication; service takes first record ordered by ModifiedOn descending
2. **Settlement client scoping**: Contractors are filtered by settlement client IDs for authorization
3. **Rollup association**: Attempts to find rollup by SSN, prefers rollup matching current RollupId
4. **Optional enrollment context**: If `enrollment_id` provided, fetches contract role from ICM
5. **Master contractor**: Fetches master contractor GUID via rollup_id
6. **404 behavior**: Returns 404 if contractor not found in tbl_ICS OR if ContractorGuidEntity not found in AWS

## Data Dependencies

**Tables needed**:
- `tbl_ICS` (IndependentContractors) - primary contractor data
- `Clients` - client info (name, country code, frequency)
- `Rollups` - business rollup associations
- `Locations`, `LocationICs` - location associations
- **ICM Database**:
  - `UserExternalSystemIds` - IC ID to User ID mapping
  - `Users` - account IDs
  - `Dynamic_3_Business` - DOT/FMCSA numbers
  - `Dynamic_6_User` - driver's license info

**External services**:
- **ContractorGuids AWS service**: Maps GUID to personal info (SSN, DOB, etc.)

**Data available in OMS?**: UNKNOWN - need to assess party schema mapping
**Migration needed?**: YES - tbl_ICS data needs to be in party schema

## Feasibility Analysis

### ✅ Feasibility Checklist
- [x] Data available or can be migrated to party schema
- [x] Can create test fixtures with PII masking (apply same masking as UAT)
- [x] Authorization pattern understood (settlement client scoping → FGA)
- [ ] Map ~40 response fields to party/party_attributes (TBD during implementation)

### Decision
**Status**: ✅ FEASIBLE

**Migration Requirements**:
1. **ICM data MUST be in party schema** - no ICM database dependency allowed
   - DOT numbers, FMCSA numbers → party_attributes
   - Driver's license info → party_attributes
   - This data must be migrated/populated before endpoint works

2. **ContractorGuids data MUST be in party schema** - no AWS service dependency
   - SSN, DOB, personal info → party_attributes (encrypted)
   - This is the identity mapping that links GUID to person

3. **PII handling**: Apply masking to responses (same as UAT)
   - Test fixtures: mask SSN, DOB, addresses
   - Live responses: mask based on client permissions

4. **Authorization**: Map settlement client scoping to OMS FGA model

**Data Model Questions** (answer during implementation):
- Which fields go in party_attributes vs dedicated columns?
- How to structure party_attributes JSONB for contractor-specific fields?
- Encryption strategy for SSN/DOB in party schema?
- Rollup relationships: use party_relationship table?

## Migration Strategy

**Approach**:
1. **Query party schema** for all contractor data (no external lookups)
2. Map legacy fields to party schema:
   - Personal info: party.legal_name, party_attributes (SSN, DOB, TaxId)
   - Contact: party_contact (email, phones)
   - Address: party_address
   - Professional: party_attributes (DOT, FMCSA, driver's license)
   - Business: party_attributes (company name, rollup info)
   - Relationships: party_relationship (master contractor, client)
3. Build ContractorOutDto from party data
4. Apply PII masking to response
5. Settlement client authorization via FGA

**Implementation phases**:
1. Record fixtures from UAT (masked PII)
2. Write integration tests expecting masked responses
3. Map party schema fields to ContractorOutDto
4. Implement data access (party queries)
5. Implement response masking
6. Verify against recorded fixtures

**Estimated complexity**: HIGH (40-field DTO, complex data model)

**Critical path**:
- Party schema must contain ICM data (DOT, FMCSA, driver's license)
- Party schema must contain ContractorGuids data (SSN, DOB mapping)
- Data model structure will emerge during implementation
