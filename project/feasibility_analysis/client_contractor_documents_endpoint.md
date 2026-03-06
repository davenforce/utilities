# Feasibility Analysis: GET /clients/{client_id}/contractors/{contractor_id}/documents

**Endpoint:** `GET /clients/{client_id}/contractors/{contractor_id}/documents`
**Traffic:** 767K requests (Diakon Logistics, AIT Home Delivery)
**Priority:** Tier 2 - Medium-High Value
**Analyzed:** 2026-03-05

---

## 1. CURRENT IMPLEMENTATION ANALYSIS

### 1.1 Endpoint Signature
```
GET /clients/:client_id/contractors/:contractor_id/documents
```

**Path Parameters:**
- `client_id` (string, required): The ICM client identifier (numeric or GUID)
- `contractor_id` (string, required): The contractor GUID

**Query Parameters:**
- None

**Response:** `DocumentList` (200), 404 (not found), 500 (internal error)

**Source Files:**
- Controller: `/Users/johndavenport/Documents/github/integrations/lib/api_integrations_web/controllers/documents_controller.ex` (Lines 49-70)
- Router: `/Users/johndavenport/Documents/github/integrations/lib/api_integrations_web/router.ex` (Line 90)
- Service: `/Users/johndavenport/Documents/github/integrations/lib/icdocuments.ex` (Lines 50-58)
- Data Layer: `/Users/johndavenport/Documents/github/integrations/lib/icm/icdocuments.ex` (Lines 44-59)

### 1.2 Current Flow

The endpoint follows this execution path:

1. **Controller receives request** with `client_id` and `contractor_id`
2. **Resolves ICM User IDs** via `Icm.Contractors.get_icm_user_ids_by_contractor_guid(contractor_id, client_id)`
   - Queries Settlement database to map contractor GUID → ICM user numeric IDs
   - Returns list of `{numeric_id, uuid}` tuples (handles multiple ICs per contractor)
   - Returns 404 if no matching contractor found for client
3. **Fetches documents** for each ICM user ID:
   - Calls `IcDocuments.get_icdocuments_by_contractor(numeric_id, client_id)` for each ID
   - Queries ICM database joining `IcDocument` and `IcDocumentClients` tables
4. **Flattens results** and returns combined document list

**Key Query (from Icm.IcDocuments):**
```elixir
def get_icdocuments_by_contractor_and_client(contractor_id, client_id) do
  query =
    from d in IcDocument,
      left_join: r in RepositoryList,
      on: d.document_type == r.id,
      join: c in IcDocumentClients,
      on: d.id == c.ic_document_id,
      where: d.user_id == ^contractor_id,
      where: c.client_id == ^client_id,
      select: {d, r}

  case Repo.all(query) do
    nil -> {:not_found, "icdocument not found for contractor: #{contractor_id}"}
    icdocuments -> icdocuments
  end
end
```

**Filtering Logic:**
- **Client-specific filtering:** Only returns documents associated with the specified client via `IcDocumentClients` join
- **User ownership:** Documents are owned by ICM numeric user ID (legacy contractor identifier)
- **Document type lookup:** Left joins with `RepositoryList` table for document type names

### 1.3 Response Shape

**DocumentList Response:**
```json
{
  "data": [
    {
      // Identity
      "id": "uuid",                                    // IcDocument.unique_id
      "unique_id": "uuid",                             // Same as id
      "user_id": 12345,                                // ICM numeric user ID
      "contractor_id": "guid",                         // Contractor GUID (added by service layer)

      // Document Metadata
      "name": "string",                                // Document name/title
      "description": "string",                         // Document description
      "document_type": 5,                              // Document type ID (numeric)
      "document_type_name": "Insurance Certificate",   // Human-readable type name
      "content_type": "application/pdf",               // MIME type
      "category": 1,                                   // Category ID (numeric)
      "category_name": "Insurance",                    // Human-readable category

      // Dates
      "create_date": "2023-01-15T10:30:00",           // Document creation timestamp
      "modify_date": "2023-02-20T14:45:00",           // Last modification timestamp
      "action_date": "2023-01-15T00:00:00",           // Effective/action date
      "effective_date": "2023-01-15T00:00:00",        // When document becomes effective
      "next_notification_date": "2023-12-31T00:00:00", // Next reminder date

      // User Tracking
      "create_by_user_id": 123,                        // User who created document
      "modify_by_user_id": 456,                        // User who last modified

      // Status & Flags
      "is_active": true,                               // Active status
      "is_missing": false,                             // Document missing flag
      "is_required": true,                             // Required document flag
      "is_admin_document": false,                      // Admin-only document flag
      "privacy": 0,                                    // Privacy level (0-3)

      // Approval Workflow
      "needs_approval_from_client": true,              // Requires client approval
      "needs_approval_from_cms": false,                // Requires CMS approval
      "approval_status_by_client": 1,                  // Client approval status
      "approval_status_by_cms": 0,                     // CMS approval status
      "approval_notes": "string",                      // Approval notes
      "approval_from_client_by_user_id": 789,          // Client approver user ID
      "approval_from_cms_by_user_id": null,            // CMS approver user ID

      // References
      "parent_document_id": "uuid",                    // Parent document reference
      "template_document_id": "uuid",                  // Template reference
      "transaction_id": "uuid",                        // Transaction tracking
      "esign_instance_id": "uuid",                     // E-signature instance
      "custom_reference": "string"                     // Custom reference field
    }
  ]
}
```

**Category Name Mapping (from service layer):**
```elixir
0  -> "General"
1  -> "Insurance"
6  -> "Negotiated"
7  -> "Check Template"
8  -> "Enrollment"
9  -> "Esigned"
10 -> "Signed"
11 -> "Invoice"
12 -> "Original Word Document"
13 -> "Reviewed Document"
14 -> "Manual Signature Accepted"
15 -> "Document Tracking Assignation"
16 -> "Supplemental"
17 -> "BackgroundCheck"
_  -> "Unknown"
```

### 1.4 Key Business Logic

**Multi-IC Handling:**
- A single contractor GUID can map to multiple ICM numeric user IDs
- Each IC may be associated with different clients
- Endpoint aggregates documents from all ICs matching the contractor GUID + client ID combination

**Client-Document Association:**
- Uses `IcDocumentClients` join table for many-to-many relationship
- Documents can be associated with multiple clients
- Filtering ensures only documents visible to the requesting client are returned

**Document Type Resolution:**
- Left joins with `RepositoryList` table to get human-readable type names
- Falls back to "General" if no document type specified

**Authorization:**
- No explicit authorization checks in controller (relies on network-level security)
- Client ID filtering provides tenant isolation

---

## 2. TARGET SCHEMA MAPPING

### 2.1 Entity Mapping to Document/Party Model

| Current Source | Current Field | Target Entity | Target Field/Pattern |
|---------------|---------------|---------------|---------------------|
| **Document Identity** |
| IcDocument | unique_id | Document | id (primary key) |
| IcDocument | user_id (numeric) | Document | owner_id (via Party mapping) |
| IcDocument | document_type | Document | document_type_id |
| **Document Metadata** |
| IcDocument | Name | Document | name |
| IcDocument | description | (not in target) | Store in document_details JSONB |
| IcDocument | contenttype | Document | mime_type |
| IcDocument | category | (not in target) | Store in document_details.category |
| **Dates** |
| IcDocument | createdate | Document | created_at |
| IcDocument | modifydate | Document | updated_at |
| IcDocument | actiondate | Document | effective_date (DateOnly) |
| IcDocument | effectivedate | Document | effective_date |
| IcDocument | nextnotificationdate | (not in target) | Store in document_details.next_notification_date |
| **Status & Flags** |
| IcDocument | isactive | Document | status ("ACTIVE"/"INACTIVE") |
| IcDocument | ismissing | (not in target) | Store in document_details.is_missing |
| IcDocument | isrequired | (not in target) | Store in document_details.is_required |
| IcDocument | isadmindocument | (not in target) | Store in document_details.is_admin |
| IcDocument | privacy | (not in target) | Store in document_details.privacy |
| **Approval Workflow** |
| IcDocument | needsapprovalfromclient | (not in target) | Store in document_details.approval_workflow |
| IcDocument | needsapprovalfromcms | (not in target) | Store in document_details.approval_workflow |
| IcDocument | approvalstatusbyclient | (not in target) | Store in document_details.approval_workflow |
| IcDocument | approvalstatusbycms | (not in target) | Store in document_details.approval_workflow |
| IcDocument | approvalnotes | (not in target) | Store in document_details.approval_workflow |
| **User Tracking** |
| IcDocument | createby_userid | (not in target) | Store in document_details.created_by_user_id |
| IcDocument | modifyby_userid | (not in target) | Store in document_details.modified_by_user_id |
| IcDocument | approvalfromclientby_userid | (not in target) | Store in document_details.approval_workflow |
| IcDocument | approvalfromcmsby_userid | (not in target) | Store in document_details.approval_workflow |
| **References** |
| IcDocument | parentdocumentid | (not in target) | Store in document_details.parent_document_id |
| IcDocument | templatedocumentid | (not in target) | Store in document_details.template_reference_id |
| IcDocument | transactionid | (not in target) | Store in document_details.transaction_id |
| IcDocument | esigninstanceid | (not in target) | Store in document_details.esign_instance_id |
| IcDocument | customreference | (not in target) | Store in document_details.custom_reference |
| **Client Association** |
| IcDocumentClients | client_id | (not in target) | Store in document_details.client_ids array |
| **Document Type** |
| RepositoryList | id | DocumentType | id |
| RepositoryList | name | DocumentType | name |

### 2.2 Polymorphic Ownership Mapping

**Challenge:** The new Document entity supports polymorphic ownership (Party OR Enrollment), while legacy IcDocument only supports user_id ownership.

**Mapping Strategy:**

1. **Determine Owner Type:**
   - If document is enrollment-specific (category = 8 "Enrollment") → `owner_type = "ENROLLMENT"`
   - Otherwise → `owner_type = "PARTY"`

2. **Map Owner ID:**
   ```sql
   -- For Party-owned documents
   owner_type = 'PARTY'
   owner_id = (SELECT party.id FROM party WHERE party_attributes->'source'->>'icm_user_id' = IcDocument.user_id::text)

   -- For Enrollment-owned documents
   owner_type = 'ENROLLMENT'
   owner_id = (SELECT enrollment_id FROM appropriate_enrollment_mapping)
   ```

3. **Client Association:**
   - Legacy: `IcDocumentClients` join table
   - Target: Store client IDs in `document_details.client_ids` JSONB array
   - Alternative: Create separate `document_client` join table (not in current schema)

### 2.3 IcDocuments() GraphQL Query Coverage

**Existing Query Signature (from OforceMacroServices):**
```csharp
Task<IQueryable<IcDocumentsAllView>> IcDocuments(
    Guid clientId,                                      // ✅ MATCHES client_id parameter
    IReadOnlyList<ContractorStatus>? contractorStatus,
    IReadOnlyList<FilterModerationStatus>? enrollmentModerationStatus,
    IReadOnlyList<IcDocumentStatus>? documentStatus,
    FilterBy<Guid>? locationId,
    FilterBy<Guid>? documentTypeId,
    DocumentDateStatus? approvalStatus,
    IReadOnlyList<string>? businessName,
    IReadOnlyList<string>? contractorName,            // ❌ MISSING contractor_id filter
    IReadOnlyList<string>? ofId,
    IReadOnlyList<string>? externalId
)
```

**Coverage Analysis:**

| Endpoint Need | IcDocuments() Query | Gap Analysis |
|--------------|---------------------|--------------|
| Filter by client_id | ✅ `clientId` parameter | **Covered** |
| Filter by contractor_id | ❌ No contractor GUID filter | **NOT COVERED** - Query filters by name/OFID, not contractor GUID |
| Return all documents | ✅ Returns IcDocumentsAllView | **Covered** |
| Document metadata | ✅ Full document details | **Covered** |
| Client association | ✅ Via vw_IcDocumentsAll | **Covered** |

**CRITICAL GAP:** The existing `IcDocuments()` query does **NOT** support filtering by contractor GUID. It only supports:
- Filtering by contractor name (partial match)
- Filtering by OFID (numeric ID)
- Filtering by external IC ID

**Workaround Options:**

1. **Option A:** Add `contractorId` parameter to existing `IcDocuments()` query
   ```csharp
   Guid? contractorId  // Add this parameter
   ```
   - Requires modifying existing query
   - Breaking change to GraphQL schema
   - Clean solution

2. **Option B:** Use `GetUserDocuments()` query instead
   ```csharp
   Task<IQueryable<UserDocumentResponse>> GetUserDocuments(
       Guid userId,  // Map contractor_id to Party.id
       DocumentStatus? status,
       IEnumerable<DocumentCategory>? categories,
       DocumentFileType? fileType
   )
   ```
   - Requires contractor GUID → Party GUID mapping first
   - Different response shape (needs transformation)
   - Client filtering must be done post-query

3. **Option C:** Create new specialized query
   ```csharp
   Task<IQueryable<IcDocumentsAllView>> GetContractorDocuments(
       Guid contractorId,
       Guid clientId
   )
   ```
   - Purpose-built for this endpoint
   - Cleanest implementation
   - Requires new GraphQL query addition

### 2.4 Data Availability Assessment

| Data Element | Current Source | Target Availability | Migration Status | Notes |
|-------------|----------------|---------------------|------------------|-------|
| Document metadata | IcDocument | **Available** | Document table exists | Direct mapping |
| Document type | RepositoryList | **Available** | DocumentType table exists | Direct mapping |
| User ownership | IcDocument.user_id | **Needs Mapping** | Party table exists | Must map ICM user_id → Party.id |
| Client association | IcDocumentClients | **Gap** | No document_client table | Must store in document_details JSONB |
| Category | IcDocument.category | **Gap** | No category field | Must store in document_details |
| Privacy level | IcDocument.privacy | **Gap** | No privacy field | Must store in document_details |
| Approval workflow | Multiple IcDocument fields | **Gap** | No approval fields | Must store in document_details.approval_workflow |
| Tracking fields | IcDocument timestamps | **Partial** | created_at/updated_at exist | Other fields in document_details |

**Critical Data Gaps:**
1. **Client association** - No `document_client` join table in target schema
2. **Category mapping** - Category field not in Document entity
3. **Approval workflow** - Extensive approval fields not in target schema
4. **Privacy levels** - Privacy field not in Document entity
5. **ICM user_id mapping** - Need contractor GUID → ICM numeric ID → Party GUID mapping

---

## 3. GRAPHQL QUERY DESIGN

### 3.1 Proposed New GraphQL Query

Since existing `IcDocuments()` query doesn't support contractor filtering, we need a new query:

```graphql
"""
Query documents for a specific contractor and client combination.
Maps to legacy /clients/:client_id/contractors/:contractor_id/documents endpoint.
"""
query GetContractorDocuments($contractorId: UUID!, $clientId: UUID!) {
  contractorDocuments(contractorId: $contractorId, clientId: $clientId) {
    # Document Identity
    id
    documentTypeId
    name

    # Polymorphic Ownership
    ownerType  # "PARTY" or "ENROLLMENT"
    ownerId    # Party.id or Enrollment.id

    # Status & Metadata
    status
    mimeType
    effectiveDate
    expiresAt

    # Timestamps
    createdAt
    updatedAt

    # Document Type (navigation property)
    documentType {
      id
      name
      category
      description
    }

    # Extended fields from document_details JSONB
    documentDetails {
      # Legacy ICM fields
      description
      category
      categoryName
      privacy
      isActive
      isMissing
      isRequired
      isAdmin

      # User tracking
      createdByUserId
      modifiedByUserId

      # References
      parentDocumentId
      templateDocumentId
      transactionId
      esignInstanceId
      customReference

      # Dates
      actionDate
      nextNotificationDate

      # Approval workflow
      approvalWorkflow {
        needsApprovalFromClient
        needsApprovalFromCms
        approvalStatusByClient
        approvalStatusByCms
        approvalNotes
        approvalFromClientByUserId
        approvalFromCmsByUserId
      }

      # Client associations
      clientIds
    }
  }
}
```

**Query Implementation (C#):**

```csharp
[ExtendObjectType(typeof(Query))]
public class ContractorDocumentQueries
{
    [Authorize(Policy = "ReadDocuments")]
    [UseFiltering]
    [UseSorting]
    public async Task<IQueryable<Document>> ContractorDocuments(
        Guid contractorId,
        Guid clientId,
        [Service] ICMContext icmContext,
        [Service] OMS_CoreReadOnlyContext coreContext,
        CancellationToken ct = default)
    {
        // Step 1: Get ICM numeric user IDs for contractor + client
        var icmUserIds = await icmContext.Users
            .Join(icmContext.UserExternalSystemIds,
                u => u.Id,
                ue => ue.UserId,
                (u, ue) => new { u.Id, u.UniqueId, ue.ExternalId, ue.Type })
            .Join(icmContext.SettlementContractors,
                ue => ue.ExternalId,
                ic => ic.Id,
                (ue, ic) => new { ue.Id, ue.UniqueId, ic.ContractorGuid, ic.ClientId })
            .Where(x => x.ContractorGuid == contractorId && x.ClientId == clientId)
            .Select(x => x.Id)
            .ToListAsync(ct);

        if (!icmUserIds.Any())
        {
            return Enumerable.Empty<Document>().AsQueryable();
        }

        // Step 2: Map ICM user IDs to Party IDs
        var partyIds = await coreContext.Parties
            .Where(p => icmUserIds.Contains(
                int.Parse(p.PartyAttributes.RootElement
                    .GetProperty("source")
                    .GetProperty("icm_user_id")
                    .GetString())))
            .Select(p => p.Id)
            .ToListAsync(ct);

        // Step 3: Query documents owned by these parties
        var query = coreContext.Documents
            .Include(d => d.DocumentType)
            .Where(d => d.OwnerType == "PARTY" && partyIds.Contains(d.OwnerId.Value))
            .Where(d => d.DocumentDetails.RootElement
                .GetProperty("client_ids")
                .EnumerateArray()
                .Any(c => c.GetGuid() == clientId));

        return query;
    }
}
```

### 3.2 Alternative: REST Proxy with View Query

**Option B: Query Legacy View Directly**

Instead of querying the new Document table, query the existing `vw_IcDocumentsAll` view:

```csharp
[HttpGet("clients/{client_id}/contractors/{contractor_id}/documents")]
public async Task<IActionResult> GetContractorDocuments(
    Guid client_id,
    Guid contractor_id)
{
    // Query vw_IcDocumentsAll view
    var documents = await _icmContext.IcDocumentsAllViews
        .Where(d => d.ClientId == client_id && d.ContractorId == contractor_id)
        .ToListAsync();

    // Transform to legacy response shape
    var response = documents.Select(d => new DocumentResponse
    {
        Id = d.Id,
        UniqueId = d.Id,
        UserId = d.NumericId,
        ContractorId = d.ContractorId,
        Name = d.Name,
        DocumentType = d.DocumentTypeId,
        DocumentTypeName = d.DocumentType,
        Category = d.Category,
        CategoryName = GetCategoryName(d.Category),
        ContentType = d.Status?.ToString(),
        // ... map remaining fields
    });

    return Ok(new { data = response });
}
```

**Advantages:**
- ✅ No new GraphQL query needed
- ✅ Direct access to existing view
- ✅ Faster implementation
- ✅ Matches current data shape exactly

**Disadvantages:**
- ❌ Continues reliance on legacy ICM schema
- ❌ Doesn't use new Document/Party entities
- ❌ Delays true migration to target schema
- ❌ View may not have all required fields

### 3.3 Query Optimization Considerations

**Performance Concerns:**

1. **Multi-step lookup chain:**
   - Contractor GUID → ICM user IDs (Settlement DB)
   - ICM user IDs → Party IDs (Party table JSONB query)
   - Party IDs → Documents (Document table JSONB filter)
   - 3 database queries per request

2. **JSONB querying:**
   - Filtering `party_attributes->'source'->>'icm_user_id'` requires GIN index
   - Filtering `document_details->'client_ids'` array requires GIN index

3. **Client ID array filtering:**
   - Must check if clientId exists in JSONB array
   - Not as efficient as join table lookup

**Optimization Strategies:**

1. **Materialized View:**
   ```sql
   CREATE MATERIALIZED VIEW mv_contractor_documents AS
   SELECT
       d.id as document_id,
       p.id as party_id,
       (p.party_attributes->'source'->>'contractor_guid')::uuid as contractor_guid,
       jsonb_array_elements(d.document_details->'client_ids')::uuid as client_id,
       d.*
   FROM document d
   JOIN party p ON p.id = d.owner_id AND d.owner_type = 'PARTY'
   WHERE p.party_attributes->'source'->>'icm_user_id' IS NOT NULL;

   CREATE INDEX idx_mv_contractor_docs_lookup
   ON mv_contractor_documents(contractor_guid, client_id);
   ```

2. **Denormalization:**
   - Store contractor_guid directly in Document table
   - Store client_ids as separate rows in document_client join table

3. **Caching:**
   - Cache contractor GUID → Party ID mappings (rarely changes)
   - Cache document lists per contractor+client (short TTL)

**Required Indexes:**
```sql
-- Party source JSONB
CREATE INDEX idx_party_source_icm_user_id
ON party USING gin((party_attributes->'source'));

-- Document client IDs JSONB
CREATE INDEX idx_document_client_ids
ON document USING gin((document_details->'client_ids'));

-- Document owner lookup
CREATE INDEX idx_document_owner
ON document(owner_type, owner_id);
```

---

## 4. DATA MIGRATION REQUIREMENTS

### 4.1 Pre-Migration Data Preparation

**Phase 1: Migrate Document Records**

```sql
-- Insert documents from IcDocument to document table
INSERT INTO document (
    id,
    document_type_id,
    name,
    owner_type,
    owner_id,
    status,
    mime_type,
    effective_date,
    expires_at,
    document_details,
    created_at,
    updated_at
)
SELECT
    d.UniqueId,
    dt.id,  -- Map to new DocumentType.id
    d.Name,
    CASE
        WHEN d.category = 8 THEN 'ENROLLMENT'  -- Enrollment documents
        ELSE 'PARTY'
    END as owner_type,
    CASE
        WHEN d.category = 8 THEN NULL  -- TODO: Map to enrollment_id
        ELSE p.id  -- Map to Party.id via ICM user_id
    END as owner_id,
    CASE
        WHEN d.isactive = true THEN 'ACTIVE'
        ELSE 'INACTIVE'
    END as status,
    d.contenttype as mime_type,
    d.actiondate::date as effective_date,
    NULL as expires_at,  -- Not in source data
    jsonb_build_object(
        'description', d.description,
        'category', d.category,
        'category_name', CASE d.category
            WHEN 0 THEN 'General'
            WHEN 1 THEN 'Insurance'
            WHEN 6 THEN 'Negotiated'
            WHEN 7 THEN 'Check Template'
            WHEN 8 THEN 'Enrollment'
            WHEN 9 THEN 'Esigned'
            WHEN 10 THEN 'Signed'
            WHEN 11 THEN 'Invoice'
            WHEN 12 THEN 'Original Word Document'
            WHEN 13 THEN 'Reviewed Document'
            WHEN 14 THEN 'Manual Signature Accepted'
            WHEN 15 THEN 'Document Tracking Assignation'
            WHEN 16 THEN 'Supplemental'
            WHEN 17 THEN 'BackgroundCheck'
            ELSE 'Unknown'
        END,
        'privacy', d.privacy,
        'is_missing', d.ismissing,
        'is_required', d.isrequired,
        'is_admin', d.isadmindocument,
        'created_by_user_id', d.createby_userid,
        'modified_by_user_id', d.modifyby_userid,
        'parent_document_id', d.parentdocumentid,
        'template_document_id', d.templatedocumentid,
        'transaction_id', d.transactionid,
        'esign_instance_id', d.esigninstanceid,
        'custom_reference', d.customreference,
        'next_notification_date', d.nextnotificationdate,
        'approval_workflow', jsonb_build_object(
            'needs_approval_from_client', d.needsapprovalfromclient,
            'needs_approval_from_cms', d.needsapprovalfromcms,
            'approval_status_by_client', d.approvalstatusbyclient,
            'approval_status_by_cms', d.approvalstatusbycms,
            'approval_notes', d.approvalnotes,
            'approval_from_client_by_user_id', d.approvalfromclientby_userid,
            'approval_from_cms_by_user_id', d.approvalfromcmsby_userid
        ),
        'client_ids', (
            SELECT jsonb_agg(DISTINCT dc.client_id)
            FROM IcDocumentClients dc
            WHERE dc.ic_document_id = d.id
        )
    ) as document_details,
    d.createdate as created_at,
    d.modifydate as updated_at
FROM IcDocuments d
LEFT JOIN DocumentType dt ON dt.legacy_id = d.documenttype
LEFT JOIN party p ON (p.party_attributes->'source'->>'icm_user_id')::int = d.userid
WHERE d.UniqueId IS NOT NULL
ON CONFLICT (id) DO UPDATE SET
    document_details = EXCLUDED.document_details,
    updated_at = EXCLUDED.updated_at;
```

**Phase 2: Map ICM User IDs to Party IDs**

```sql
-- Update party_attributes with ICM user ID for mapping
UPDATE party p
SET party_attributes = jsonb_set(
    party_attributes,
    '{source,icm_user_id}',
    to_jsonb(u.Id::text)
)
FROM ICM_Users u
JOIN UserExternalSystemIds ue ON ue.UserId = u.Id AND ue.Type = 0
JOIN Settlement_tbl_ICS ic ON ic.ID = ue.ExternalId
WHERE p.id = ic.contractor_guid;
```

**Phase 3: Store Contractor GUID in Party Attributes**

```sql
-- Add contractor_guid to party_attributes for reverse lookup
UPDATE party p
SET party_attributes = jsonb_set(
    party_attributes,
    '{source,contractor_guid}',
    to_jsonb(ic.contractor_guid::text)
)
FROM Settlement_tbl_ICS ic
JOIN UserExternalSystemIds ue ON ue.ExternalId = ic.ID AND ue.Type = 0
JOIN ICM_Users u ON u.Id = ue.UserId
WHERE (p.party_attributes->'source'->>'icm_user_id')::int = u.Id;
```

### 4.2 Data Migration Challenges

**Challenge 1: Multi-IC to Party Mapping**
- **Problem:** One contractor GUID can map to multiple ICM user IDs (multiple ICs)
- **Current:** Each IC has its own documents
- **Target:** Single Party ID should aggregate all documents across ICs
- **Solution:** Query all Party IDs associated with contractor GUID, then aggregate documents

**Challenge 2: Client Association Storage**
- **Problem:** No document_client join table in target schema
- **Current:** IcDocumentClients table with many-to-many relationship
- **Target:** Store client IDs in document_details JSONB array
- **Limitation:** JSONB array filtering less efficient than join table

**Challenge 3: Enrollment-Owned Documents**
- **Problem:** Some documents owned by enrollments, not contractors
- **Current:** All documents owned by ICM user_id
- **Target:** Polymorphic ownership (PARTY or ENROLLMENT)
- **Solution:** Determine ownership based on category field, map enrollment documents separately

**Challenge 4: Document Type Migration**
- **Problem:** Legacy RepositoryList IDs may not match new DocumentType IDs
- **Current:** `d.document_type` references `RepositoryList.id`
- **Target:** `d.document_type_id` references `DocumentType.id`
- **Solution:** Create mapping table or add `legacy_id` field to DocumentType

### 4.3 Data Validation

**Post-migration validation queries:**

```sql
-- Verify all IcDocuments migrated
SELECT COUNT(*) FROM IcDocuments WHERE UniqueId NOT IN (SELECT id FROM document);

-- Verify client associations preserved
SELECT
    d.id,
    array_length(ARRAY(SELECT jsonb_array_elements(d.document_details->'client_ids')), 1) as new_count,
    (SELECT COUNT(*) FROM IcDocumentClients dc WHERE dc.ic_document_id = icm.Id) as old_count
FROM document d
JOIN IcDocuments icm ON icm.UniqueId = d.id
WHERE array_length(ARRAY(SELECT jsonb_array_elements(d.document_details->'client_ids')), 1) !=
      (SELECT COUNT(*) FROM IcDocumentClients dc WHERE dc.ic_document_id = icm.Id);

-- Verify Party ownership mappings
SELECT COUNT(*)
FROM document d
WHERE d.owner_type = 'PARTY'
  AND d.owner_id IS NULL;

-- Verify document counts per contractor match
WITH legacy AS (
    SELECT
        ic.contractor_guid,
        c.client_id,
        COUNT(*) as doc_count
    FROM IcDocuments d
    JOIN ICM_Users u ON u.Id = d.userid
    JOIN UserExternalSystemIds ue ON ue.UserId = u.Id
    JOIN Settlement_tbl_ICS ic ON ic.ID = ue.ExternalId
    JOIN IcDocumentClients dc ON dc.ic_document_id = d.id
    JOIN Clients c ON c.external_id = dc.client_id
    GROUP BY ic.contractor_guid, c.client_id
),
new_schema AS (
    SELECT
        (p.party_attributes->'source'->>'contractor_guid')::uuid as contractor_guid,
        (jsonb_array_elements(d.document_details->'client_ids'))::uuid as client_id,
        COUNT(*) as doc_count
    FROM document d
    JOIN party p ON p.id = d.owner_id AND d.owner_type = 'PARTY'
    GROUP BY contractor_guid, client_id
)
SELECT
    l.contractor_guid,
    l.client_id,
    l.doc_count as legacy_count,
    n.doc_count as new_count,
    l.doc_count - n.doc_count as difference
FROM legacy l
LEFT JOIN new_schema n ON n.contractor_guid = l.contractor_guid AND n.client_id = l.client_id
WHERE l.doc_count != COALESCE(n.doc_count, 0);
```

---

## 5. RISKS & MITIGATION

### 5.1 High-Risk Areas

| Risk | Impact | Likelihood | Mitigation |
|------|--------|-----------|------------|
| **JSONB performance degradation** | HIGH | HIGH | Add GIN indexes; consider materialized view; load test extensively |
| **Multi-step lookup latency** | HIGH | MEDIUM | Implement caching layer; optimize with single query via view |
| **Client association filtering incorrect** | HIGH | MEDIUM | Extensive data validation; parallel run with old endpoint |
| **Document count mismatch** | HIGH | MEDIUM | Automated validation queries; rollback plan |
| **Owner ID mapping failures** | HIGH | MEDIUM | Pre-migration validation; handle nulls gracefully |
| **No contractor GUID filter in IcDocuments()** | HIGH | HIGH | **BLOCKER** - Must add new query or use alternative approach |
| **Category/privacy data loss** | MEDIUM | LOW | Store all legacy fields in document_details JSONB |
| **Approval workflow complexity** | MEDIUM | MEDIUM | Map entire approval structure to JSONB; validate all fields |
| **GraphQL N+1 queries** | MEDIUM | HIGH | Implement DataLoaders; optimize includes |

### 5.2 Mitigation Strategies

**Strategy 1: Use Legacy View During Transition**
- Query `vw_IcDocumentsAll` view directly in REST proxy
- Avoid new Document table until fully migrated
- Gradually switch to new schema with feature flag

**Strategy 2: Create Document-Client Join Table**
- Modify target schema to add `document_client` table
- More efficient than JSONB array filtering
- Cleaner data model

**Strategy 3: Materialized View for Performance**
- Pre-compute contractor → document mappings
- Refresh on document creation/update
- Fast lookups without complex JSONB queries

**Strategy 4: Parallel Validation**
- Run both old and new endpoints in parallel
- Compare results for data parity
- Flag discrepancies for investigation

---

## 6. COMPLEXITY ASSESSMENT

### 6.1 Technical Complexity: **MEDIUM-HIGH**

**Factors:**
- **Multi-database lookup chain:** 3-step query process (contractor → user IDs → party IDs → documents)
- **JSONB complexity:** Heavy reliance on JSONB for client filtering and legacy field storage
- **Polymorphic ownership:** Party vs Enrollment ownership determination
- **Legacy field mapping:** 30+ fields must be mapped to document_details JSONB
- **Performance optimization:** JSONB indexes, materialized views, caching required

**Complexity Breakdown:**
- Data mapping: **6/10** (many fields, but mostly straightforward JSONB mapping)
- Query design: **7/10** (multi-step lookup, JSONB filtering, GraphQL query needed)
- Performance optimization: **8/10** (JSONB performance critical, caching needed)
- Migration: **6/10** (document migration + client association migration)
- Testing: **6/10** (data validation, performance testing, parity checks)

### 6.2 Business Logic Complexity: **LOW**

**Factors:**
- Simple filtering by contractor + client
- No complex authorization logic
- No aggregations or calculations
- Straightforward data retrieval

### 6.3 Dependencies

**Blockers:**
1. **Party migration complete** - Must have Party records with ICM user ID mappings
2. **DocumentType migration** - Must migrate RepositoryList to DocumentType table
3. **GraphQL query decision** - Must decide between new query, view query, or modifying IcDocuments()

**Prerequisites:**
1. Document table populated with IcDocument data
2. document_details JSONB contains client_ids array
3. party_attributes contains icm_user_id and contractor_guid
4. GIN indexes on JSONB fields created
5. Decision on document-client association pattern

**Downstream Impact:**
- Other document endpoints will follow similar pattern
- Client applications expect exact response shape
- 767K requests - significant traffic impact if performance degrades

---

## 7. EFFORT ESTIMATE

### 7.1 Development Tasks

| Task | Effort | Dependencies |
|------|--------|--------------|
| **Data Migration** | | |
| Migrate IcDocument to document table | 1 day | DocumentType migrated |
| Migrate IcDocumentClients to document_details | 0.5 days | Document migration complete |
| Add ICM user_id to party_attributes | 0.5 days | Party migration complete |
| Add contractor_guid to party_attributes | 0.5 days | Party migration complete |
| Data validation & reconciliation | 1 day | All migrations complete |
| **Backend Development** | | |
| Design GraphQL query (new or modify existing) | 0.5 days | Data migration complete |
| Implement ContractorDocuments query/resolver | 1 day | Query design approved |
| Build REST proxy controller | 1 day | GraphQL query working |
| Implement response transformation | 1 day | Controller complete |
| Add JSONB indexes | 0.5 days | Migration complete |
| Implement caching layer (if needed) | 1 day | Performance testing complete |
| **Alternative: View-Based Approach** | | |
| Query vw_IcDocumentsAll directly | 0.5 days | View verified |
| Transform view results to response | 1 day | Query working |
| **Testing** | | |
| Unit tests (transformation logic) | 1 day | Code complete |
| Integration tests (GraphQL query) | 1 day | Code complete |
| Data parity validation (old vs new) | 1 day | Deployed to staging |
| Load testing (JSONB performance) | 1 day | Integration tests pass |
| **Deployment** | | |
| Feature flag setup | 0.5 days | Code deployed |
| Gradual rollout (1% → 100%) | 1 week | Testing complete |
| Monitoring & adjustments | Ongoing | Rollout started |

**Total Development Effort:**
- **New GraphQL Query Approach:** 9-11 days (2 sprints)
- **Legacy View Approach:** 6-8 days (1.5 sprints)

### 7.2 Resource Requirements

- **Backend Engineer:** 1 FTE for 1.5-2 weeks
- **Database Engineer:** 0.3 FTE for migration scripts & validation
- **QA Engineer:** 0.5 FTE for testing
- **DevOps:** 0.2 FTE for deployment & monitoring

---

## 8. RECOMMENDATION

### 8.1 Migration Approach: **PRAGMATIC HYBRID (Recommended)**

**Recommended: Phased Approach with View Query**

**Phase 1: Quick Win with View Query (Week 1)**
- Query `vw_IcDocumentsAll` view directly from REST proxy
- Filter by contractor_id and client_id
- Transform to legacy response shape
- Deploy with feature flag for validation

**Phase 2: Optimize with Materialized View (Week 2-3)**
- Create materialized view for contractor-document mappings
- Add GIN indexes on JSONB fields
- Switch to materialized view query
- Monitor performance improvements

**Phase 3: Full Migration (Future)**
- Complete Document table migration with all fields
- Implement proper document-client join table (schema modification)
- Create dedicated ContractorDocuments GraphQL query
- Deprecate view-based approach

**Rationale:**
- ✅ Fastest time to value (1 week vs 2+ weeks)
- ✅ Lowest risk (uses proven view infrastructure)
- ✅ Allows parallel work on schema improvements
- ✅ Easy rollback (feature flag)
- ✅ Avoids JSONB performance concerns initially

### 8.2 Go/No-Go Decision: **GO (with view-based approach)**

**Recommend proceeding IF:**
1. ✅ vw_IcDocumentsAll view contains all required fields
2. ✅ Acceptable to defer full Document table migration
3. ✅ Can implement in 1-2 sprint cycles
4. ✅ Monitoring & rollback plan in place

**Conditions for success:**
1. ✅ View has contractor_id filter capability
2. ✅ View performance acceptable for 767K requests
3. ✅ Team comfortable with temporary view dependency

**DO NOT proceed IF:**
1. ❌ Must have immediate full schema migration (wait for Phase 3)
2. ❌ View performance unacceptable (requires optimization first)
3. ❌ No bandwidth for 1-2 week effort

### 8.3 Alternative: Wait for Document-Client Join Table

**If view approach not acceptable:**
- Propose schema modification: Add `document_client` join table
- More performant than JSONB array filtering
- Cleaner data model for multi-client documents
- Requires schema change approval and migration
- Delays migration by 2-4 weeks

---

## 9. SUCCESS METRICS

**Migration Success:**
- ✅ 100% response parity (old vs new endpoint)
- ✅ Zero data loss or missing documents
- ✅ P95 latency ≤ current performance (likely 50-150ms)
- ✅ Feature flag rollout completes without rollback
- ✅ 767K requests/month successfully migrated

**Data Quality:**
- ✅ All client-document associations preserved
- ✅ Document counts match per contractor+client pair
- ✅ All legacy fields present in response
- ✅ Document metadata accurate

**Performance:**
- ✅ View query performance <100ms
- ✅ No N+1 query issues
- ✅ Acceptable database load (monitor CPU/memory)

---

## 10. APPENDIX

### 10.1 Current Data Sources

**ICM Database (SQL Server):**
- `IcDocuments` - Main document records
- `IcDocumentClients` - Document-client associations (join table)
- `RepositoryList` - Document type definitions
- `Users` - ICM user records
- `UserExternalSystemIds` - User-to-IC mappings

**Settlement Database (SQL Server):**
- `Settlement_tbl_ICS` - Contractor records with user mappings
- `tbl_Clients` - Client information

**Target Database (PostgreSQL):**
- `document` - New document storage
- `document_type` - Document type definitions
- `party` - Unified contractor/client/location entities
- `vw_IcDocumentsAll` - Materialized view (existing)

### 10.2 Key Files

- Controller: `/Users/johndavenport/Documents/github/integrations/lib/api_integrations_web/controllers/documents_controller.ex` (Lines 49-70)
- Router: `/Users/johndavenport/Documents/github/integrations/lib/api_integrations_web/router.ex` (Line 90)
- Service: `/Users/johndavenport/Documents/github/integrations/lib/icdocuments.ex` (Lines 50-58)
- Data Layer: `/Users/johndavenport/Documents/github/integrations/lib/icm/icdocuments.ex` (Lines 44-59)
- Schema: `/Users/johndavenport/Documents/github/integrations/lib/icm/data/icdocument.ex`
- Target GraphQL: `/Users/johndavenport/Documents/github/OforceMacroServices/Servers/Document/GraphQL/Queries/IcDocumentQueries.cs`
- Target Entity: `/Users/johndavenport/Documents/github/OforceMacroServices/Shared/BaseShared/Data/Entities/Document.cs`
- Target View: `/Users/johndavenport/Documents/github/OforceMacroServices/Shared/BaseShared/LegacyData/Views/IcDocumentsAllView.cs`
- Target Schema Reference: `/Users/johndavenport/Documents/github/api_factory/project/feasibility_analysis/TARGET_SCHEMA_REFERENCE.md`

### 10.3 Related Endpoints

Similar document endpoints that may follow this pattern:
- `GET /documents/:id` - Single document retrieval
- `GET /accounts/:account_id/documents` - Documents by account
- `GET /enrollments/:enrollment_id/documents` - Documents by enrollment
- `GET /clients/:client_id/documents` - All documents for client

All share similar legacy IcDocument → Document entity migration challenges.

### 10.4 GraphQL Query Comparison

**Existing IcDocuments() Query:**
- ✅ Supports client filtering
- ❌ Does NOT support contractor GUID filtering
- ✅ Returns full document details
- ✅ Uses vw_IcDocumentsAll view
- ✅ Proven performance

**Proposed ContractorDocuments() Query:**
- ✅ Supports both contractor + client filtering
- ✅ Direct mapping to endpoint needs
- ❌ Requires new implementation
- ❌ Performance unknown (JSONB queries)

**Recommended: Query vw_IcDocumentsAll directly:**
- ✅ No new GraphQL query needed
- ✅ Fast implementation
- ✅ Proven performance
- ✅ Easy rollback

---

**Document Version:** 1.0
**Last Updated:** 2026-03-05
**Author:** API Factory Migration Team
**Status:** Ready for Review
