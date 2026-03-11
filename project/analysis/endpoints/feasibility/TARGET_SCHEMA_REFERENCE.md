# OforceMacroServices Target Schema Reference

**Generated:** 2026-03-05
**Purpose:** Reference document for API endpoint migration feasibility analysis

Based on comprehensive exploration of the OforceMacroServices codebase, here is the complete mapping of the target schema structure:

---

## 1. DATABASE SCHEMA ARCHITECTURE

### Core Infrastructure
- **Database**: PostgreSQL (with JSONB columns for extensible attributes)
- **ORM**: Entity Framework Core with multiple DbContext pattern
- **Base Entity**: All tables inherit from `BaseDataEntity` with:
  - `id` (GUID, primary key)
  - `created_at` (DateTimeOffset)
  - `updated_at` (DateTimeOffset)

###DbContext Separation (Domain-Driven Design)
The system uses **5 Read/Write DbContexts + 1 Read-Only DbContext**:

1. **PartyContext** - Identity/Party Management
   - DbSets: Parties, PartyAddresses, PartyContacts, PartyRelationships
   - Read-only access: UserAccounts, Enrollments, ContractParties

2. **UserContext** - Authentication & User Accounts
   - DbSets: UserAccounts, Eulas, UserEulaAcceptances
   - Read-only access: Parties

3. **DocumentContext** - Document Management
   - DbSets: DocumentTypes, Documents, EnrollmentDocumentStatuses
   - Read-only access: Parties, Enrollments

4. **ContractContext** - Contract Lifecycle
   - DbSets: Contracts, ContractParties, ContractEvents
   - Read-only access: Parties, Enrollments

5. **EnrollmentContext** - Enrollment Workflow
   - DbSets: EnrollmentPackages, EnrollmentPackageConfigs, Invitations, Enrollments, EnrollmentEvents, BackgroundCheckInstances
   - Read-only access: Parties, DocumentTypes, Documents, EnrollmentDocumentStatuses, Contracts

6. **OMS_CoreReadOnlyContext** - Read-Only Facade for All Data
   - Provides IQueryable access to ALL entities without tracking
   - Used for complex multi-domain queries and reporting

---

## 2. CORE DOMAIN ENTITIES

### Party (Unified Identity)
**Table**: `party`
- **Purpose**: Single table for CONTRACTOR, CLIENT, LOCATION
- **Key Fields**:
  - `party_type`: PERSON or ORGANIZATION
  - `legal_name`: Full legal name
  - `status`: ACTIVE, INACTIVE, PENDING, UNKNOWN
  - `external_id`: Client-facing ID (ICM_CLIENT_ID, CONTRACTOR_ID)
  - `party_attributes`: JSONB with type-specific data (person, organization, identity, work, location, industry blocks)
- **Relations**: Addresses, Contacts, Relationships, UserAccounts, Enrollments (contractor & client), ContractParties

### PartyContact (Communication Methods)
**Table**: `party_contact`
- **Purpose**: Email, phone, and other contact methods
- **Key Fields**:
  - `party_id`: FK to Party
  - `contact_type`: EMAIL, PHONE_MOBILE, PHONE_HOME, PHONE_SUPPORT
  - `value`: Email or phone number
  - `status`: ACTIVE, INACTIVE, VERIFIED
  - `is_primary`: Boolean flag

### PartyAddress (Location History)
**Table**: `party_address`
- **Purpose**: Current and historical addresses with effective dating
- **Key Fields**:
  - `party_id`: FK to Party
  - `address_type`: HOME, HEADQUARTERS, MAILING, etc.
  - `line1`, `line2`, `city`, `state_province`, `postal_code`, `country`
  - `status`: ACTIVE, INACTIVE
  - `is_primary`: Boolean
  - `effective_date`, `end_date`: Effective dating for history

### PartyRelationship (Hierarchical Connections)
**Table**: `party_relationship`
- **Purpose**: Master/sub relationships, location assignments
- **Key Fields**:
  - `from_party_id`, `to_party_id`: Directional relationship
  - `relationship_type`: WORKS_AT_LOCATION, CONTRACTED_BY_CLIENT, LOCATION_OF_CLIENT, MASTER_SUB_CONTRACTOR
  - `status`: ACTIVE, INACTIVE
  - `effective_date`, `end_date`: Effective dating
  - `relationship_details`: JSONB for role info

---

## 3. GRAPHQL ENDPOINT PATTERNS

### Server Architecture
Each microservice follows this structure:
- **Query.cs** (root): Base class with Version, ServerTime
- **Mutation.cs** (root): Base class for mutations
- **Query extensions**: `@[ExtendObjectType(typeof(Query))]` attribute
- **Mutation extensions**: `@[ExtendObjectType(typeof(Mutation))]` attribute
- **Authorization**: `@[Authorize(Policy = "ReadXxx"/"WriteXxx")]`
- **Feature Flags**: All queries/mutations check `FlagsmithService`

### Contractor Server
**Queries**:
- `IsMasterContractor()`: Check if user is master contractor (feature-flagged)
- `GetContracts()`: Query contracts from `vw_Contract` view with extensive filtering
- Returns paginated `ContractResponseModel` (max 200/page)

**Mutations**:
- `UpdateContract()`: Update contract details
- `UpdateContractStatus()`: Change contract status
- `AssignMasterContract()`: Assign master contract to subcontractor

### Document Server
**Queries**:
- `IcDocuments()`: Query from `vw_IcDocumentsAll` view
- `GetUserDocuments()`: User-specific document query
- Returns paginated (max 100-200/page)

**Mutations**:
- `UpdateDocument()`: Update document with versioning

---

## 4. KEY DESIGN PATTERNS

### Polymorphic Ownership
- **Document**: Can be owned by Party (global) or Enrollment (local)
- **PartyRelationship**: Directional, supports multiple relationship types

### JSONB for Extensibility
- **party_attributes**: Type-specific blocks (person, organization, identity, work, location)
- **contract_details**: End dates, roles, compliance snapshots
- **enrollment_data**: Form submissions, config, source IDs
- **document_details**: Template refs, approval status

### Authorization Patterns
- Policy-based: "ReadContractors", "WriteContractors", "ReadDocuments", "WriteDocuments"
- User identity: From `IUserProfileService.GetCurrentUserAsync()`
- HTTP Context: Captured for IP, User-Agent in mutations

---

## 5. MIGRATION PROXY PATTERN

From the meeting transcript, the approach is:
1. **REST endpoints** in new API Factory
2. **Proxy calls** to GraphQL layer in OforceMacroServices
3. **Shape responses** to match old API contracts
4. **Incremental migration** without breaking existing clients

This means:
- REST controller receives request
- Transforms to GraphQL query/mutation
- Calls OforceMacroServices GraphQL endpoint
- Transforms GraphQL response back to REST shape
- Returns to client

---

## Summary Statistics
- **22 Entity Types** in BaseShared
- **5 Read/Write DbContexts + 1 Read-Only DbContext**
- **6 Active GraphQL Servers** (Contractor, User, Document, Integration, Insurance, Settlement)
- **Feature flag integration** for progressive rollout
- **Party-centric design** - contractors, clients, locations all unified
- **JSONB extensibility** - flexible attributes without schema changes
