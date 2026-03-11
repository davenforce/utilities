---
doc_type: extraction_patterns
domain: icm_icp_to_party_model
version: "1.0"
date: 2026-03-03
audience: ai_agent
purpose: Enable an AI agent to understand join patterns, data transformations,
         and enrichment logic so it can construct its own queries against ICM
         and ICP sources to populate the target PostgreSQL data model.
---

# Extraction Patterns & Transformation Guide

This document describes how data from two source systems -- ICM (primary) and
ICP (enrichment) -- is transformed and loaded into a 17-table PostgreSQL
target model. No exact SQL is provided. The patterns, join paths, and
transformation rules are described so an AI agent can construct its own queries.

====================================================================
SECTION 1 -- SOURCE SYSTEMS
====================================================================

ICM (primary, non-prefixed tables):
    The system of record for enrollments, users, and workflow events.
    ICM defines WHAT gets migrated. All scoping filters start here.

ICP (enrichment, TBL_ prefixed tables):
    A contractor management platform. Provides supplemental contractor
    data (SSN, DOB, addresses, phones, business relationships).
    ICP is NEVER used for scoping -- only for enrichment.

CONTRACTS (external service):
    A separate contracts API. Contains contract lifecycle records.
    Accessed as: CONTRACTS (single table)

CRITICAL RULE:
    ICM determines migration scope.
    ICP enriches. ICP NEVER filters.
    Never use TBL_ICS.CLIENTID or TBL_ESIGNENROLLMENT.CLIENTID as a filter.

====================================================================
SECTION 2 -- SOURCE TABLE INVENTORY
====================================================================

ICM TABLES (non-prefixed):
    ESIGNINSTANCES        -- Enrollment records (central scoping table)
    USERS                 -- User identity; UNIQUEID is the universal party ID
    USERCONTACTS          -- Junction: USERS.ID(numeric) -> CONTACTS.ID
    CONTACTS              -- Names (FIRSTNAME, LASTNAME), XML email
    PHONES                -- Phone numbers (CONTACTID -> CONTACTS.ID)
    USERADDRESSES         -- Junction: USERS.ID(numeric) -> ADDRESSES.ID
    ADDRESSES             -- Physical addresses (ADDRESSTYPE: 1=home, 2=secondary)
    USERMEMBERSHIP        -- Login tracking (LASTLOGINDATE, EMAIL)
    CLIENTS               -- Client organizations (ID is a GUID)
    CLIENTLOCATIONS       -- Client branches/sites (ID is a GUID)
    ENROLLMENTPACKAGES    -- Enrollment package definitions
    ENROLLMENTPACKAGECONFIGURATIONS -- Versioned package configs
    ESIGNACTIVATIONCODES  -- Invitation/activation codes
    TRANSACTIONLOG        -- Audit/event log for all activities
    DOCUMENTAPPROVALS     -- Document review/approval records
    DOCUMENTS             -- Signable form definitions (ID is a UUID)
    ORIGINALCONTRACTDATES -- Authoritative contract signing dates

ICP TABLES (TBL_ prefixed, enrichment only):
    TBL_ESIGNENROLLMENT   -- Bridge table (the ONLY access path to ICP)
    TBL_ICS               -- Contractor records (SSN, DOB, addresses, phones, status)
    TBL_ROLLUPS           -- Business groupings for master/sub relationships
    TBL_CLIENTS           -- Client HQ addresses

ICP TABLES (non-TBL_ prefix, but ICP-owned):
    ICDOCUMENTS           -- Contractor uploaded documents
    REPOSITORYLISTS       -- Document type catalog for contractor uploads

EXTERNAL:
    CONTRACTS             -- Contract lifecycle records from contracts service

====================================================================
SECTION 3 -- THE BRIDGE PATTERN (ICM -> ICP)
====================================================================

ICP data is NEVER accessed directly. All ICP access goes through a bridge:

    ESIGNINSTANCES
        -> TBL_ESIGNENROLLMENT  (ON EXTERNALENROLLMENTID = ESIGNINSTANCES.ID)
            -> TBL_ICS          (ON ICID = TBL_ICS.ID)
                -> TBL_ROLLUPS  (ON ROLLUPID = TBL_ROLLUPS.ID)

Guards:
    - ICID IS NOT NULL AND ICID != 0
    - When multiple ICP records exist per user, take the latest:
      PARTITION BY user_guid ORDER BY TBL_ESIGNENROLLMENT.MODIFYDATE DESC
      Keep row number = 1

This bridge pattern is used in 8 of the 16 target tables.

====================================================================
SECTION 4 -- UNIVERSAL SCOPING FILTER
====================================================================

Every extraction starts with terminal enrollments:

    FROM ESIGNINSTANCES esi
    WHERE UPPER(esi.CLIENTID) = UPPER(:icm_client_guid)
      AND esi.STATUS IN (5, 6)               -- 5=DECLINED, 6=COMPLETED
      AND COALESCE(esi.ISTEST, FALSE) = FALSE -- exclude test enrollments

This produces the set of enrollment_ids that drive ALL downstream queries.

Terminal date derivation:
    STATUS 6 (COMPLETED) -> ESIGNINSTANCES.FINISHED
    STATUS 5 (DECLINED)  -> MAX(TRANSACTIONLOG.EVENTDATE) WHERE CHANGETYPE = 50

====================================================================
SECTION 5 -- IDENTITY MODEL
====================================================================

PARTY.ID = USERS.UNIQUEID (user_guid) for ALL contractors.
    NEVER use TBL_ICS.CONTRACTOR_GUID as PARTY.ID.
    CONTRACTOR_GUID is stored in attributes for reference only.

This means:
    - ENROLLMENT.CONTRACTOR_PARTY_ID = user_guid
    - CONTRACT_PARTY.PARTY_ID = user_guid
    - PARTY_RELATIONSHIP.FROM_PARTY_ID / TO_PARTY_ID = user_guid
    - All FK references to PARTY use user_guid

When resolving a CONTRACTOR_GUID back to a PARTY.ID (e.g. for master
contractor references in contracts), use the contractor_user_map pattern:
    TBL_ESIGNENROLLMENT -> ESIGNINSTANCES -> TBL_ICS
    to map CONTRACTOR_GUID -> ESIGNINSTANCES.USERID (user_guid)

====================================================================
SECTION 6 -- CONTRACTOR CLASSIFICATION
====================================================================

Contractors are classified into 4 types based on ICP enrichment:

    ICM_ONLY  -- No ICP bridge match. Pure ICM data only.
    DIRECT    -- ICP matched, but ROLLUPID is NULL/0 or single-member rollup.
    MASTER    -- ICP matched, multi-member rollup, SSN matches OWNER_SSN.
    SUB       -- ICP matched, multi-member rollup, SSN does NOT match OWNER_SSN.

Decision logic:
    1. No ICP match (bridge returns NULL)      -> ICM_ONLY
    2. ROLLUPID is NULL or 0                   -> DIRECT
    3. Rollup not found in TBL_ROLLUPS         -> DIRECT
    4. Only 1 member in the rollup             -> DIRECT
    5. LOWER(TBL_ICS.SSN) = LOWER(OWNER_SSN)  -> MASTER
    6. Otherwise                               -> SUB

This classification affects PARTY, PARTY_RELATIONSHIP, and several
enrichment fields across the model.

====================================================================
SECTION 7 -- COALESCE PRIORITY PATTERN
====================================================================

When the same field exists in both ICM and ICP, ICM wins:

    Names:  COALESCE(icm_first_name, icp_first_name)
    Email:  COALESCE(icm_email, icp_email, enrollment_email)
    Phone:  COALESCE(icm_phone, icp_mobile, enrollment_cellphone)

ICM sources:
    Names  -> CONTACTS.FIRSTNAME / LASTNAME (via USERS -> USERCONTACTS -> CONTACTS)
    Email  -> XML parse of CONTACTS.EMAILADDRESSES
    Phone  -> PHONES table (via CONTACTS.ID), TYPE=1 is mobile

ICP sources:
    Names  -> TBL_ICS.FNAME / LNAME
    Email  -> TBL_ICS.EMAIL
    Phone  -> TBL_ICS.PHMOBILE, PHHOME, PHWORK
    Also   -> TBL_ESIGNENROLLMENT.EMAIL, CELLPHONE, HOMEPHONE

====================================================================
SECTION 8 -- ID GENERATION PATTERNS
====================================================================

Three patterns are used for target table primary keys:

1. PRESERVED IDs (source ID used directly):
    PARTY.ID            = USERS.UNIQUEID (user_guid)
    ENROLLMENT.ID       = ESIGNINSTANCES.ID
    ENROLLMENT_PACKAGE.ID = ENROLLMENTPACKAGES.ID
    CONTRACT.ID         = CONTRACTS.ID

2. DETERMINISTIC MD5 (reproducible from source fields):
    MD5(CONCAT(field1, '-', field2, ...))
    Used for: PARTY_ADDRESS, PARTY_CONTACT, PARTY_RELATIONSHIP,
              DOCUMENT, ENROLLMENT_DOCUMENT_STATUS, ENROLLMENT_EVENT

3. UUID-FORMATTED MD5 (MD5 with hyphen insertion at 8-4-4-4-12):
    Used for: INVITATION, CONTRACT_PARTY, CONTRACT_EVENT

The deterministic approach ensures the same source data always produces
the same target ID, enabling idempotent re-runs.

====================================================================
SECTION 9 -- TARGET TABLE PATTERNS (16 tables)
====================================================================

--------------------------------------------------------------------
9.1  DOCUMENT_TYPE
--------------------------------------------------------------------
Purpose: Catalog of document types from two sources.

Source 1 (ICP): REPOSITORYLISTS -- contractor upload document types
    - ID and CODE = REPOSITORYLISTS.UNIQUEID (a UUID)
    - These are numeric-ID originating types

Source 2 (ICM): DOCUMENTS -- signable forms/policy documents
    - ID and CODE = DOCUMENTS.ID (a UUID)
    - Distinguished from Source 1 by UUID format (contains hyphens)

Discovery: Which types to include is determined by scanning ICDOCUMENTS
and DOCUMENTAPPROVALS for types actually used by the client's enrollments.

Key transformations:
    - CATEGORY: keyword matching on document name
      LICENSE -> IDENTITY, INSURANCE -> INSURANCE, VEHICLE -> VEHICLE,
      TAX -> TAX, BACKGROUND -> SCREENING, AGREEMENT -> CONTRACT,
      PHOTO -> PHOTO. Default: GENERAL (ICP) or FORM (ICM).
    - IS_SIGNABLE: pattern match (AGREEMENT, AUTHORIZATION, CONSENT, FORM)
    - Statistical inference for REQUIRE_EFFECTIVE_DATE, REQUIRE_EXPIRATION_DATE
      based on actual usage percentages from ICDOCUMENTS

ICP enrichment: REPOSITORYLISTS itself is ICP. Usage stats from ICDOCUMENTS.

--------------------------------------------------------------------
9.2  PARTY
--------------------------------------------------------------------
Purpose: All parties -- client org, locations, and contractors.

Output is a UNION of party subtypes:
    a. Client org       -- FROM CLIENTS WHERE ID = :icm_client_guid
    b. Locations         -- FROM CLIENTLOCATIONS WHERE CLIENTID = :icm_client_guid
    c. ICM_ONLY contractors -- No ICP data. Names from CONTACTS only.
    d. DIRECT contractors   -- ICP-enriched, single/no-rollup
    e. MASTER contractors   -- ICP-enriched, owns the rollup
    f. SUB contractors      -- ICP-enriched, member of rollup, not owner

Join path (contractors):
    ESIGNINSTANCES -> USERS (ON USERID = UNIQUEID)
        -> USERCONTACTS -> CONTACTS (names)
        -> PHONES (phone numbers, ranked by TYPE)
        -> [bridge] -> TBL_ICS (SSN, DOB, license, status, phones)
        -> [bridge] -> TBL_ROLLUPS (business grouping)

Key transformations:
    - PARTY_TYPE: PERSON (contractors) or ORGANIZATION (client/locations)
    - party_subtype: CLIENT, LOCATION, or contractor classification
    - Status mapping (ICM): 0->PENDING, 1->ACTIVE, 2->LOCKED, 3->INACTIVE
    - Status mapping (ICP): 1->ACTIVE, 2->INACTIVE, 4->DEACTIVATED, 5/6->IN_PROCESS
    - Name priority: COALESCE(icm_name, icp_name)
    - Email: XML parse from CONTACTS.EMAILADDRESSES
    - PII: SSN/EIN stored as last-4 only (RIGHT(SSN, 4))
    - PARTY_ATTRIBUTES: JSON blob with person, identity, business,
      work, rollup/master/sub info, legacy_ids (contractor_guid)

ICP enrichment: SSN, DOB, CONTRACTOR_GUID, license, BASEDSTATE,
    ICTYPEID, CONTDATE, TERMDATE, business info, EIN, phones

--------------------------------------------------------------------
9.3  PARTY_ADDRESS
--------------------------------------------------------------------
Purpose: Physical addresses for contractors and client HQ.

Output is a UNION of address types:
    a. ICM_ONLY home       -- ADDRESSES via USERADDRESSES (ADDRESSTYPE=1)
    b. ICM_ONLY secondary  -- ADDRESSES via USERADDRESSES (ADDRESSTYPE=2)
    c. ICP-enriched home   -- COALESCE(TBL_ICS address, TBL_ESIGNENROLLMENT address)
    d. ICP-enriched business -- TBL_ESIGNENROLLMENT.BUSINESSADDRESS* fields
    e. Client HQ           -- TBL_CLIENTS address (joined via CLIENTS.EXTERNALID)

Join path (ICM): USERS -> USERADDRESSES -> ADDRESSES
    Deduplicated: PARTITION BY (user_guid, ADDRESSTYPE) ORDER BY ADDRESSES.ID DESC

Key transformations:
    - ID: MD5(CONCAT(party_id, '-', address_type_suffix))
    - ADDRESS_TYPE enum: HOME, SECONDARY, BUSINESS, HEADQUARTERS
    - Zip normalization: strip non-numeric, take first 5 digits
    - Country normalization: 'United States' -> 'USA', NULL -> 'USA'

ICP enrichment: TBL_ICS.ADDR1/ADDR2/CITY/STATE/ZIP,
    TBL_ESIGNENROLLMENT address fields + BUSINESSADDRESS* fields,
    TBL_CLIENTS address for headquarters

--------------------------------------------------------------------
9.4  PARTY_CONTACT
--------------------------------------------------------------------
Purpose: Contact methods (email, phone) for contractors.

Output is a UNION of contact types:
    a. ICM_ONLY email         -- XML-parsed from CONTACTS.EMAILADDRESSES
    b. ICM_ONLY primary phone -- PHONES table, type-ranked
    c. ICM_ONLY secondary phone
    d. ICP-enriched email     -- COALESCE(icm, icp, enrollment)
    e. ICP-enriched mobile    -- COALESCE(icm_mobile, PHMOBILE, CELLPHONE)
    f. ICP-enriched home phone -- COALESCE(icm_home, PHHOME, HOMEPHONE)
    g. ICP-enriched work phone -- TBL_ICS.PHWORK only

Key transformations:
    - ID: MD5(CONCAT(party_id, '-', contact_type_suffix))
    - CONTACT_TYPE enum: EMAIL, PHONE_MOBILE, PHONE_HOME, PHONE_WORK, PHONE_OTHER
    - ICM phone TYPE mapping: 1->PHONE_MOBILE, 0->PHONE_HOME, else PHONE_OTHER
    - Email: always LOWER(TRIM(...))

ICP enrichment: TBL_ICS.EMAIL/PHMOBILE/PHHOME/PHWORK,
    TBL_ESIGNENROLLMENT.EMAIL/CELLPHONE/HOMEPHONE

--------------------------------------------------------------------
9.5  PARTY_RELATIONSHIP
--------------------------------------------------------------------
Purpose: Contractor-to-client, master-to-sub, and location-to-client links.

Output is a UNION of relationship types:
    a-c. Contractor -> Client (WORKS_FOR_CLIENT) -- one per contractor type
    d.   Master -> Sub (MASTER_SUB_CONTRACTOR) -- only for multi-member rollups
    e.   Sub -> Client (WORKS_FOR_CLIENT)
    f.   Location -> Client (LOCATION_OF_CLIENT)

Key transformations:
    - ID: MD5(CONCAT(from_party, '-', relationship_type_suffix, '-', to_party))
    - RELATIONSHIP_TYPE enum: WORKS_FOR_CLIENT, MASTER_SUB_CONTRACTOR, LOCATION_OF_CLIENT
    - EFFECTIVE_DATE: USERS.CREATEDATE (ICM_ONLY) or TBL_ICS.CONTDATE (ICP)
    - END_DATE: TBL_ICS.TERMDATE (ICP only)
    - Master identification: LOWER(TBL_ICS.SSN) = LOWER(TBL_ROLLUPS.OWNER_SSN)
    - Master's FROM_PARTY_ID uses user_guid (NOT contractor_guid)

ICP enrichment: ICSTATUS, CONTDATE, TERMDATE, ROLLUPID,
    SSN for owner matching, TBL_ROLLUPS.NAME/TGUID/OWNER_SSN

--------------------------------------------------------------------
9.6  USER_ACCOUNT
--------------------------------------------------------------------
Purpose: Login/account records for contractors.

Source tables:
    USERS (USERNAME, STATUS, CREATEDATE, LASTACTIVITYDATE)
    CONTACTS (email via XML parse)
    USERMEMBERSHIP (LASTLOGINDATE, EMAIL)
    TBL_ICS (ICP email, ICSTATUS)

Key transformations:
    - ID: user_guid (USERS.UNIQUEID)
    - Email priority: COALESCE(icm_email, membership_email, icp_email, USERNAME)
    - Status mapping: 0->PENDING, 1->ACTIVE, 2->LOCKED, 3->INACTIVE
    - ROLE: always 'CONTRACTOR'
    - USER_PROFILE: JSON with contractor_type, legacy IDs, mobile_alias

ICP enrichment: TBL_ICS.EMAIL, ICSTATUS, IC_ID

--------------------------------------------------------------------
9.7  ENROLLMENT_PACKAGE
--------------------------------------------------------------------
Purpose: Enrollment package definitions.

Source: ENROLLMENTPACKAGES -- discovered via ESIGNINSTANCES.PACKAGEID

Key transformations:
    - OWNER_PARTY_ID: ASSIGNEDTOID when ASSIGNEDTOTYPE IN (1=CLIENT, 2=LOCATION)
    - PACKAGE_TYPE: always 'ENROLLMENT'
    - TAG: COALESCE(TAGS, XML parse of CATEGORIES)
    - PACKAGE_SETTINGS: JSON with assigned_to_type mapping

ICP enrichment: None -- pure ICM.

--------------------------------------------------------------------
9.8  ENROLLMENT_PACKAGE_CONFIG
--------------------------------------------------------------------
Purpose: Package configuration versions.

Source: ENROLLMENTPACKAGECONFIGURATIONS joined to ENROLLMENTPACKAGES
    Deduplicated: PARTITION BY config ID ORDER BY VERSION DESC (latest version)
    Filter: active configs OR configs referenced by an enrollment

Key transformations:
    - WORKFLOW_CONFIG: JSON with step count parsed from XML (SERIALSTEPS)
    - DOCUMENT_CONFIG: JSON with doc count parsed from XML (SERIALDOCUMENTS)
    - CUSTOM_SETTINGS: JSON wrapping raw CUSTOMSETTINGS XML

ICP enrichment: None -- pure ICM.

--------------------------------------------------------------------
9.9  INVITATION
--------------------------------------------------------------------
Purpose: Activation codes used for enrollment invitations.

Source: ESIGNACTIVATIONCODES joined to ENROLLMENTPACKAGES for labels.
    Usage stats aggregated from ESIGNINSTANCES referencing the code.

Key transformations:
    - ID: UUID-formatted MD5 of the activation CODE string
    - LABEL: CONCAT('Activation: ', package_name)
    - USAGE_STATS: JSON with count, first_used, last_used

ICP enrichment: None -- pure ICM.

--------------------------------------------------------------------
9.10 ENROLLMENT
--------------------------------------------------------------------
Purpose: Individual enrollment instances.

Source tables:
    ESIGNINSTANCES (primary enrollment record)
    ENROLLMENTPACKAGES (for CONTRACTTYPE -> ROLE_TYPE)
    TBL_ESIGNENROLLMENT (ICP enrollment status)
    TBL_ICS (contractor_guid enrichment)
    TRANSACTIONLOG (milestone dates via CHANGETYPE pivot)

Key transformations:
    - ID: ESIGNINSTANCES.ID (preserved)
    - CONTRACTOR_PARTY_ID: ESIGNINSTANCES.USERID (user_guid)
    - CLIENT_PARTY_ID: the client's GUID
    - Status mapping: 0->STARTED, 1->IN_PROGRESS, 2->SUBMITTED,
      3->PENDING_REVIEW, 4->APPROVED, 5->DECLINED, 6->COMPLETED, 7->CANCELLED
    - ROLE_TYPE: UPPER(ENROLLMENTPACKAGES.CONTRACTTYPE)
    - Milestone dates: TRANSACTIONLOG pivoted on CHANGETYPE
      50=declined_at, 51=approved_at, 52=contracted_at
    - ENROLLMENT_DATA: JSON with enrichment status, milestones, ICP fields

ICP enrichment: TBL_ESIGNENROLLMENT.STATUS, ESIGNCOMPLETE;
    TBL_ICS.CONTRACTOR_GUID

--------------------------------------------------------------------
9.11 ENROLLMENT_EVENT
--------------------------------------------------------------------
Purpose: Timeline events for each enrollment from the audit log.

Source: TRANSACTIONLOG joined to ESIGNINSTANCES for contractor user ID.
    A CHANGETYPE_REFERENCE lookup provides event type names/categories.

Key transformations:
    - ID: MD5 of TRANSACTIONLOG.ID
    - Semantic filtering removes noise: e-sign telemetry (CHANGETYPE 21
      except key milestones), e-sign page display (22), insurance
      polling (500), background check intermediate steps, system messages
    - Actor classification:
      USERUNIQUEID = contractor's user_guid -> 'CONTRACTOR'
      username matches admin domain pattern -> 'ADMIN'
      else -> 'SYSTEM'
    - Workflow parsing from NOTE field using regex:
      step number, workflow action (SAVED, GO_BACK, ENTERED, etc.), step title
    - EVENT_DATA: JSON with full provenance

ICP enrichment: None -- pure ICM (TRANSACTIONLOG).

--------------------------------------------------------------------
9.12 DOCUMENT
--------------------------------------------------------------------
Purpose: Uploaded/managed documents linked to enrollments or parties.

Source tables:
    ICDOCUMENTS (primary document records, ICP-owned)
    REPOSITORYLISTS (document type UUID lookup)
    USERS (for party-level document ownership)
    ESIGNINSTANCES (enrollment scoping)
    [bridge] -> TBL_ICS (contractor_guid for party-level ownership)

Key transformations:
    - ID: MD5(CONCAT(ICDOCUMENTS.ID, '-', owner_context))
    - OWNER_TYPE / OWNER_ID resolution chain:
      1. ESIGNINSTANCEID present -> ENROLLMENT / enrollment_id
      2. contractor_guid found   -> PARTY / contractor_guid
      3. Inferred enrollment     -> ENROLLMENT / inferred_id
      4. None                    -> ORPHAN / NULL
    - Enrollment inference: rank enrollments by status priority
      (COMPLETED/APPROVED first), then by STARTED DESC
    - DOCUMENT_TYPE_ID: REPOSITORYLISTS.UNIQUEID (UUID, not numeric ID)
    - MIME_TYPE: inferred from document name patterns

ICP enrichment: ICDOCUMENTS and REPOSITORYLISTS are ICP tables.
    Contractor GUID used for party-level ownership resolution.

--------------------------------------------------------------------
9.13 ENROLLMENT_DOCUMENT_STATUS
--------------------------------------------------------------------
Purpose: Approval/review status per document per enrollment.

Source tables:
    DOCUMENTAPPROVALS (primary approval records)
    REPOSITORYLISTS / DOCUMENTS (document type resolution)
    USERS (reviewer identity via APPROVEDBY_USERID)
    ICDOCUMENTS (approval notes fallback)

Key transformations:
    - ID: MD5(CONCAT(enrollment_id, '-', document_id, '-', approval_type))
    - Approval status: 1->PENDING, 2->APPROVED, 3->REJECTED, 4->SKIPPED
    - Approver type: 1->CMS, 2->CLIENT
    - REVIEWED_BY: reviewer's user_guid (USERS.UNIQUEID)
    - REVIEW_NOTES: COALESCE(DOCUMENTAPPROVALS.NOTE, ICDOCUMENTS.APPROVALNOTES)
    - Document type resolution: COALESCE(REPOSITORYLISTS.UNIQUEID, DOCUMENTS.ID)

ICP enrichment: REPOSITORYLISTS for type resolution,
    ICDOCUMENTS.APPROVALNOTES as notes fallback.

--------------------------------------------------------------------
9.14 CONTRACT
--------------------------------------------------------------------
Purpose: Contract records from the contracts service.

Source tables:
    CONTRACTS (primary, from external contracts service)
    ORIGINALCONTRACTDATES (authoritative contract dates, ICM)
    ESIGNINSTANCES (fallback date + enrollment scoping)

Key transformations:
    - ID: CONTRACTS.ID (preserved)
    - CONTRACT_TYPE: LOWER(CONTRACTS.TYPE), e.g. 'direct', 'subcontractor'
    - STATUS: UPPER(CONTRACTS.STATUS)
    - EFFECTIVE_DATE: COALESCE(ORIGINALCONTRACTDATES.CONTRACTDATE, ESIGNINSTANCES.FINISHED)
    - TERMINATION_DATE: CONTRACTS.UPDATEDAT only when STATUS is terminal
    - CONTRACT_DETAILS: JSON with master_contract_id, roles, contractor_guid

ICP enrichment: None directly. MASTERCONTRACTORID in details is a
    CONTRACTOR_GUID from ICP.

--------------------------------------------------------------------
9.15 CONTRACT_PARTY
--------------------------------------------------------------------
Purpose: Junction linking contracts to parties with roles.

Source tables:
    CONTRACTS, ORIGINALCONTRACTDATES, ESIGNINSTANCES
    [bridge] -> TBL_ICS (for CONTRACTOR_GUID -> user_guid resolution)

Output is a UNION of role types:
    a. Contractor party   -- PARTY_ID = ESIGNINSTANCES.USERID, ROLE = 'CONTRACTOR'
    b. Client party       -- PARTY_ID = client_guid, ROLE = 'CLIENT'
    c. Master contractor  -- Only for TYPE='subcontractor'; PARTY_ID resolved
       from CONTRACTS.MASTERCONTRACTORID via contractor_user_map

Key transformations:
    - ID: UUID-formatted MD5(CONCAT(contract_id, '-', role_suffix))
    - IS_SIGNATORY: TRUE for contractor + client, FALSE for master
    - SIGNED_AT: COALESCE(ORIGINALCONTRACTDATES.CONTRACTDATE, ESIGNINSTANCES.FINISHED)
    - Master contractor PARTY_ID: resolve CONTRACTOR_GUID -> user_guid
      via the bridge to maintain FK consistency with PARTY.ID

ICP enrichment: contractor_user_map uses TBL_ESIGNENROLLMENT + TBL_ICS
    to resolve CONTRACTOR_GUID -> user_guid for master contractor FKs.

--------------------------------------------------------------------
9.16 CONTRACT_EVENT
--------------------------------------------------------------------
Purpose: Lifecycle events for contracts.

Source tables:
    CONTRACTS, ORIGINALCONTRACTDATES, ESIGNINSTANCES
    TRANSACTIONLOG (performer attribution, CHANGETYPE 52=contracted, 53=created)

Output is a UNION of event types:
    a. CREATED    -- EVENT_AT = CONTRACTS.INSERTEDAT
    b. ACTIVATED  -- EVENT_AT = COALESCE(contract_date, FINISHED); only active contracts
    c. TERMINATED -- EVENT_AT = CONTRACTS.UPDATEDAT; only inactive/terminated contracts

Key transformations:
    - ID: UUID-formatted MD5(CONCAT(contract_id, '-', event_type_suffix))
    - Actor classification: same as ENROLLMENT_EVENT
      (USERUNIQUEID null -> SYSTEM, admin domain -> ADMIN, else CONTRACTOR)
    - PERFORMED_BY: TRANSACTIONLOG.USERUNIQUEID (user_guid)

ICP enrichment: None -- uses ICM TRANSACTIONLOG.

--------------------------------------------------------------------
9.17 XWALK_BRIDGE
--------------------------------------------------------------------
Purpose: Slim bridge table for portal integration with legacy systems.

Source: The already-built PARTY staging table (reads legacy_ids from
    PARTY_ATTRIBUTES JSON). No additional source tables needed.

Output is a UNION of 3 id types (one row per contractor per type):
    - USER_NUMERIC_ID -- USERS.ID (integer), for ICM legacy joins
    - IC_ID           -- TBL_ICS.ID (integer), for ICP Settlement joins
    - CONTRACTOR_GUID -- TBL_ICS.CONTRACTOR_GUID (UUID), for Insurance joins

Only PARTY_TYPE = 'PERSON' (contractors) are included.
Client and Location parties are excluded.

Coverage:
    ICM_ONLY contractors:  USER_NUMERIC_ID only (no ICP record)
    DIRECT/MASTER/SUB:     All 3 id types

Key transformations:
    - ID: UUID_STRING() -- generated UUID per row (PK), with UNIQUE(party_id, id_type)
    - Values extracted from PARTY_ATTRIBUTES:legacy_ids JSON
    - NULL values filtered out (no row created for missing IDs)

ICP enrichment: Indirect -- the ICP-sourced IDs (ic_id, contractor_guid)
    were already captured in PARTY_ATTRIBUTES during PARTY extraction.

====================================================================
SECTION 10 -- JOIN PATH REFERENCE
====================================================================

USER NAMES:
    USERS.ID(numeric) -> USERCONTACTS.USERID -> CONTACTS.ID
    Dedup: ROW_NUMBER() OVER (PARTITION BY user_guid ORDER BY CONTACTS.ID)

USER PHONES:
    CONTACTS.ID -> PHONES.CONTACTID
    Priority: TYPE=1 (mobile) first

USER ADDRESSES:
    USERS.ID(numeric) -> USERADDRESSES.USERID -> ADDRESSES.ID
    Dedup: ROW_NUMBER() OVER (PARTITION BY (user_guid, ADDRESSTYPE) ORDER BY ADDRESSES.ID DESC)

USER EMAIL (ICM):
    Parse XML: REGEXP_SUBSTR(CONTACTS.EMAILADDRESSES,
        '<EmailAddress>([^<]+)</EmailAddress>', 1, 1, 'e', 1)

ICP BRIDGE (used ~8 tables):
    ESIGNINSTANCES.ID = TBL_ESIGNENROLLMENT.EXTERNALENROLLMENTID
    TBL_ESIGNENROLLMENT.ICID = TBL_ICS.ID
    Guards: ICID IS NOT NULL AND ICID != 0
    Dedup: PARTITION BY user_guid ORDER BY MODIFYDATE DESC, rn = 1

ROLLUP OWNERSHIP:
    TBL_ICS.ROLLUPID = TBL_ROLLUPS.ID
    Owner match: LOWER(TBL_ICS.SSN) = LOWER(TBL_ROLLUPS.OWNER_SSN)

CONTRACTOR_GUID -> user_guid:
    TBL_ESIGNENROLLMENT -> ESIGNINSTANCES.USERID -> TBL_ICS.CONTRACTOR_GUID
    (reverse lookup for master contractor FK resolution)

CLIENT HQ ADDRESS:
    CLIENTS.EXTERNALID (cast to int) = TBL_CLIENTS.ID

====================================================================
SECTION 11 -- PYTHON LOADING PIPELINE
====================================================================

The extraction results are loaded into PostgreSQL via a Python pipeline.

COMPONENTS:

    settings.py
        Loads env vars from .env files.
        get_postgres_config() -> connection dict (host, port, database, user, password, schema)

    src/config_parser.py
        Parses @MIGRATION_CONFIG YAML embedded in SQL files.
        Extracts table list (name, order, phase) and postscript queries.

    src/snowflake_client.py
        Executes extraction queries, exports results to Parquet files.

    src/postgres_client.py (PostgresClient class)
        connect()           -- psycopg2 connection, autocommit=False
        load_parquet()      -- Read Parquet -> INSERT with ON CONFLICT (id) DO UPDATE
        delete_client_data() -- FK-chain deletion (reverse FK order, Python sets for ID collection)
        verify_row_count()  -- SELECT COUNT(*) for validation
        Key behavior:
            - Column names lowercased to match PG convention
            - Primary key columns renamed to 'id' per table-specific mapping
            - NaN/NaT replaced with None for proper NULL handling
            - Dict columns auto-converted to JSONB via psycopg2 adapter
            - Batch inserts via execute_batch (page_size=1000)

    src/pipeline.py (MigrationPipeline class)
        Orchestrates in phases:
            Phase 0: Preamble (TERMINAL_ENROLLMENT_IDS) -- fatal on failure
            Phase 1: Data staging tables in source system
            Phase 2: Crosswalk persistent upsert (accumulate in source)
            Phase 3: Parquet extraction (data-phase tables only)
            Phase 5: Postscript (checkpoint update) -- warning on failure
            Phase 4: PostgreSQL load (data-phase tables only)

    run.py -- CLI entry point
        python run.py <extraction_file> [--fresh] [--skip-extraction] [--skip-load]
        --fresh: Wipe existing PG data for client before loading

    promote.py -- DEV -> QA promotion
        python promote.py --source .env.dev --target .env.qa
        Copies all 16 tables between PG instances via COPY protocol.

FK ORDERING (used for delete and load):
    Forward (parents first):
        document_type -> party -> party_address -> party_contact ->
        party_relationship -> user_account -> enrollment_package ->
        enrollment_package_config -> invitation -> enrollment ->
        enrollment_event -> document -> enrollment_document_status ->
        contract -> contract_party -> contract_event ->
        xwalk_bridge

    Reverse (leaves first, used for deletion):
        xwalk_bridge -> contract_event -> contract_party -> contract ->
        enrollment_document_status -> document -> enrollment_event ->
        enrollment -> invitation -> enrollment_package_config ->
        enrollment_package -> user_account -> party_relationship ->
        party_contact -> party_address -> party -> document_type

PG PRIMARY KEY COLUMN MAPPING:
    document_type           -> type_id -> id
    party                   -> party_id -> id
    party_address           -> address_id -> id
    party_contact           -> contact_id -> id
    party_relationship      -> relationship_id -> id
    user_account            -> user_id -> id
    enrollment_package      -> package_id -> id
    enrollment_package_config -> config_id -> id
    invitation              -> code_id -> id
    enrollment              -> enrollment_id -> id
    enrollment_event        -> event_id -> id
    document                -> document_id -> id
    enrollment_document_status -> status_id -> id
    contract                -> contract_id -> id
    contract_party          -> contract_party_id -> id
    contract_event          -> event_id -> id

====================================================================
SECTION 12 -- TARGET SCHEMA FK MAP
====================================================================

    contract_event.contract_id        -> contract.id
    contract_party.contract_id        -> contract.id
    contract_party.party_id           -> party.id
    contract.enrollment_id            -> enrollment.id
    enrollment_document_status.enrollment_id -> enrollment.id
    enrollment_document_status.document_type_id -> document_type.id
    enrollment_event.enrollment_id    -> enrollment.id
    enrollment.package_id             -> enrollment_package.id
    enrollment.package_config_id      -> enrollment_package_config.id
    enrollment.contractor_party_id    -> party.id
    enrollment.client_party_id        -> party.id
    enrollment_package.owner_party_id -> party.id
    enrollment_package_config.package_id -> enrollment_package.id
    invitation.package_id             -> enrollment_package.id
    document.document_type_id         -> document_type.id
    party_address.party_id            -> party.id
    party_contact.party_id            -> party.id
    party_relationship.from_party_id  -> party.id
    party_relationship.to_party_id    -> party.id
    user_account.party_id             -> party.id
    xwalk_bridge.party_id        -> party.id

====================================================================
END OF GUIDE
====================================================================
