---
doc_type: integration_guide
domain: party_model_to_legacy_systems
version: "1.0"
date: 2026-03-04
audience: ai_agent
purpose: Enable the Vendor Portal AI agent to understand how to join the new
         PostgreSQL PARTY-based schema with legacy systems (ICP Settlement,
         Insurance, Direct Deposit) that were NOT migrated.
---

# Portal Integration Guide: New Schema ↔ Legacy Systems

This document explains how the Vendor Portal can query data from BOTH the new
PostgreSQL schema (contractor/enrollment data) AND legacy systems (settlements,
insurance, direct deposit) that remain in their original locations.

====================================================================
SECTION 1 — ARCHITECTURE OVERVIEW
====================================================================

The migration moved ENROLLMENT data to a new 16-table PostgreSQL schema.
Settlement, Insurance, and Direct Deposit data were NOT migrated and remain
in their legacy systems.

DATA LOCATIONS:

    ┌─────────────────────────────────────────────────────────────────┐
    │                      NEW POSTGRESQL SCHEMA                      │
    │  (16 tables + party_external_id bridge)                         │
    ├─────────────────────────────────────────────────────────────────┤
    │  • Contractor profiles (PARTY)                                  │
    │  • Addresses, contacts (PARTY_ADDRESS, PARTY_CONTACT)           │
    │  • Enrollments + events (ENROLLMENT, ENROLLMENT_EVENT)          │
    │  • Documents + approvals (DOCUMENT, ENROLLMENT_DOCUMENT_STATUS) │
    │  • Contracts (CONTRACT, CONTRACT_PARTY, CONTRACT_EVENT)         │
    │  • User accounts (USER_ACCOUNT)                                 │
    │  • Package configs (ENROLLMENT_PACKAGE, ENROLLMENT_PACKAGE_CONFIG)│
    └─────────────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────────────┐
    │                      LEGACY ICP (Settlement)                    │
    │  Database: EDW_PROD.RAWDATA (Snowflake) / ICP SQL Server        │
    ├─────────────────────────────────────────────────────────────────┤
    │  • TBL_CHECKS — Payment/check records                           │
    │  • SETTLEMENTS — Settlement batches                             │
    │  • TBL_ICS — Contractor records (source of IC_ID)               │
    │  • TBL_ROLLUPS — Business groupings                             │
    │  • TBL_BANKS — Bank/routing info                                │
    │  Join key: IC_ID (integer)                                      │
    └─────────────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────────────┐
    │                      LEGACY INSURANCE                           │
    │  Database: PROD_API_INSURANCE_RAW.PUBLIC (Snowflake)            │
    ├─────────────────────────────────────────────────────────────────┤
    │  • CONTRACTS — Insurance contract records                       │
    │  • INSUREDS — Insured party profiles                            │
    │  • EXPOSURE_ELECTIONS — Coverage elections                      │
    │  • POLICIES, PRODUCTS, etc.                                     │
    │  Join key: CONTRACTOR_GUID (UUID)                               │
    └─────────────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────────────┐
    │                      LEGACY ICM (Direct Deposit)                │
    │  Database: EDW_PROD.RAWDATA (Snowflake) / ICM SQL Server        │
    ├─────────────────────────────────────────────────────────────────┤
    │  • USEREXTERNALSYSTEMIDS — External system linkages             │
    │  • Links to SettlementsProfile, Business entities               │
    │  Join key: USER_NUMERIC_ID (integer, USERS.ID)                  │
    └─────────────────────────────────────────────────────────────────┘

====================================================================
SECTION 2 — THE BRIDGE TABLE: party_external_id
====================================================================

PURPOSE:
    The party_external_id table provides indexed lookups between the new
    PostgreSQL PARTY.ID (a UUID) and legacy system identifiers.

SCHEMA:

    CREATE TABLE party_external_id (
        party_id      UUID         NOT NULL REFERENCES party(id),
        id_type       VARCHAR(50)  NOT NULL,
        external_id   VARCHAR(255) NOT NULL,
        PRIMARY KEY (party_id, id_type)
    );

    CREATE INDEX idx_party_ext_lookup ON party_external_id (id_type, external_id);

POPULATED ID TYPES:

    ┌───────────────────┬─────────────────────────────────────────────────┐
    │     id_type       │                  Description                    │
    ├───────────────────┼─────────────────────────────────────────────────┤
    │ IC_ID             │ TBL_ICS.ID — ICP contractor record ID (integer) │
    │                   │ Used for: Settlement joins (TBL_CHECKS.ICID)    │
    ├───────────────────┼─────────────────────────────────────────────────┤
    │ CONTRACTOR_GUID   │ TBL_ICS.CONTRACTOR_GUID — ICP contractor UUID   │
    │                   │ Used for: Insurance joins (CONTRACTS.CONTRACTORGUID)│
    ├───────────────────┼─────────────────────────────────────────────────┤
    │ USER_NUMERIC_ID   │ USERS.ID — ICM numeric user ID (integer)        │
    │                   │ Used for: Direct Deposit (USEREXTERNALSYSTEMIDS.USERID)│
    └───────────────────┴─────────────────────────────────────────────────┘

COVERAGE BY CONTRACTOR TYPE:

    ┌─────────────────┬───────────────────┬─────────────┬───────────────────┐
    │ Contractor Type │ USER_NUMERIC_ID   │ IC_ID       │ CONTRACTOR_GUID   │
    ├─────────────────┼───────────────────┼─────────────┼───────────────────┤
    │ ICM_ONLY        │ ✅ Always         │ ❌ NULL     │ ❌ NULL           │
    │ DIRECT          │ ✅ Always         │ ✅ Always   │ ✅ Always         │
    │ MASTER          │ ✅ Always         │ ✅ Always   │ ✅ Always         │
    │ SUB             │ ✅ Always         │ ✅ Always   │ ✅ Always         │
    └─────────────────┴───────────────────┴─────────────┴───────────────────┘

    NOTE: ICM_ONLY contractors have no ICP record, so they have no IC_ID or
    CONTRACTOR_GUID. This is expected — they also have no settlement data.

====================================================================
SECTION 3 — JOIN PATTERNS
====================================================================

3.1 FORWARD LOOKUP: party_id → legacy system
--------------------------------------------------------------------

Use case: Portal has a contractor's party_id, needs their settlement/insurance data.

PATTERN:

    SELECT legacy.*
    FROM party_external_id pei
    JOIN <legacy_table> legacy ON <join_condition>
    WHERE pei.party_id = :party_id
      AND pei.id_type = '<ID_TYPE>';

SETTLEMENT EXAMPLE:

    -- Get all checks/payments for a contractor
    SELECT 
        c.ID AS check_id,
        c.CHECK_DATE,
        c.AMT AS amount,
        c.VOID
    FROM party_external_id pei
    JOIN icp.TBL_CHECKS c ON c.ICID = CAST(pei.external_id AS INTEGER)
    WHERE pei.party_id = :party_id
      AND pei.id_type = 'IC_ID';

INSURANCE EXAMPLE:

    -- Get insurance contracts for a contractor
    SELECT 
        c.ID AS contract_id,
        c.TYPE AS contract_type,
        c.STATUS,
        c.ENROLLMENTID
    FROM party_external_id pei
    JOIN insurance.CONTRACTS c ON c.CONTRACTORGUID = pei.external_id
    WHERE pei.party_id = :party_id
      AND pei.id_type = 'CONTRACTOR_GUID';

DIRECT DEPOSIT EXAMPLE:

    -- Get external system IDs for a contractor
    SELECT 
        ues.EXTERNALID,
        ues.TYPE,
        ues.TAG
    FROM party_external_id pei
    JOIN icm.USEREXTERNALSYSTEMIDS ues ON ues.USERID = CAST(pei.external_id AS INTEGER)
    WHERE pei.party_id = :party_id
      AND pei.id_type = 'USER_NUMERIC_ID';

3.2 REVERSE LOOKUP: legacy ID → party_id
--------------------------------------------------------------------

Use case: Legacy system callback has an ic_id, need to find the PARTY record.

PATTERN:

    SELECT p.*
    FROM party p
    JOIN party_external_id pei ON p.id = pei.party_id
    WHERE pei.id_type = '<ID_TYPE>'
      AND pei.external_id = :legacy_id;

EXAMPLE:

    -- Settlement webhook received ic_id, find the contractor
    SELECT 
        p.id AS party_id,
        p.legal_name,
        p.party_attributes
    FROM party p
    JOIN party_external_id pei ON p.id = pei.party_id
    WHERE pei.id_type = 'IC_ID'
      AND pei.external_id = '254753';

3.3 COMBINED QUERIES: New schema + legacy in one result
--------------------------------------------------------------------

Use case: Dashboard showing contractor profile with recent settlements.

PATTERN (two queries, application joins):

    -- Query 1: Get contractor from PostgreSQL
    SELECT p.*, pa.*, pc.*
    FROM party p
    LEFT JOIN party_address pa ON pa.party_id = p.id
    LEFT JOIN party_contact pc ON pc.party_id = p.id
    WHERE p.id = :party_id;

    -- Query 2: Get settlements from legacy (using ic_id from party_external_id)
    SELECT c.*
    FROM party_external_id pei
    JOIN icp.TBL_CHECKS c ON c.ICID = CAST(pei.external_id AS INTEGER)
    WHERE pei.party_id = :party_id
      AND pei.id_type = 'IC_ID'
    ORDER BY c.CHECK_DATE DESC
    LIMIT 10;

IMPORTANT: Do NOT attempt cross-database joins. The portal should execute
separate queries and combine results in application code.

====================================================================
SECTION 4 — LEGACY TABLE REFERENCE
====================================================================

4.1 ICP SETTLEMENT TABLES
--------------------------------------------------------------------

TBL_CHECKS (payment records):
    ID              NUMBER      -- Check record ID
    ICID            NUMBER      -- FK to TBL_ICS.ID ← JOIN KEY
    CHECK_DATE      TIMESTAMP   -- Payment date
    AMT             NUMBER      -- Payment amount
    ROLLUPID        NUMBER      -- Business grouping
    CLIENTID        NUMBER      -- ICP client ID (NOT icm_client_guid)
    VOID            NUMBER      -- Void flag
    INVOICEID       NUMBER      -- Invoice reference
    BANKID          NUMBER      -- FK to TBL_BANKS

TBL_ICS (contractor records — source of IC_ID):
    ID              NUMBER      -- The IC_ID ← JOIN KEY
    CONTRACTOR_GUID TEXT        -- UUID, also stored in party_external_id
    SSN             TEXT        -- Full SSN (sensitive)
    FNAME, LNAME    TEXT        -- Names
    ROLLUPID        NUMBER      -- FK to TBL_ROLLUPS
    ICSTATUS        NUMBER      -- 1=Active, 2=Inactive, etc.
    CONTDATE        TIMESTAMP   -- Contract date
    TERMDATE        TIMESTAMP   -- Termination date

4.2 INSURANCE TABLES
--------------------------------------------------------------------

CONTRACTS (insurance contracts):
    ID                  TEXT    -- Contract UUID
    CONTRACTORGUID      TEXT    -- FK to contractor ← JOIN KEY
    ENROLLMENTID        TEXT    -- Links to ICM enrollment
    MASTERCONTRACTORID  TEXT    -- Master's CONTRACTOR_GUID (for subs)
    TYPE                TEXT    -- 'direct', 'subcontractor'
    STATUS              TEXT    -- 'active', 'pending', 'inactive'
    CLIENTID            TEXT    -- Insurance client ID
    INSERTEDAT          TIMESTAMP
    UPDATEDAT           TIMESTAMP

INSUREDS (insured profiles):
    ID                  TEXT    -- Insured UUID
    FIRST_NAME          TEXT
    LAST_NAME           TEXT
    SSN                 TEXT    -- Full SSN (sensitive)
    DATE_OF_BIRTH       DATE
    EMAIL               TEXT
    ADDRESS, CITY, STATE, ZIP

EXPOSURE_ELECTIONS (coverage elections):
    ID                      TEXT    -- Election UUID
    INSURED_ID              TEXT    -- FK to INSUREDS
    POLICY_ID               TEXT    -- FK to policy
    CONTRACT_TYPE           TEXT
    START_DATE              DATE
    TERMINATION_DATE        DATE
    POLICY_PRICING_OPTION_ID TEXT

4.3 DIRECT DEPOSIT TABLES
--------------------------------------------------------------------

USEREXTERNALSYSTEMIDS:
    ID              NUMBER      -- Record ID
    USERID          NUMBER      -- FK to USERS.ID ← JOIN KEY (USER_NUMERIC_ID)
    EXTERNALID      TEXT        -- External system's ID for this user
    TYPE            NUMBER      -- External system type
    TAG             TEXT        -- Client GUID tag

====================================================================
SECTION 5 — HANDLING NULL LEGACY IDs
====================================================================

ICM_ONLY contractors have no ICP record. When querying:

CHECK FOR NULL:

    -- Safe pattern: LEFT JOIN + NULL check
    SELECT 
        p.id,
        p.legal_name,
        pei.external_id AS ic_id
    FROM party p
    LEFT JOIN party_external_id pei 
        ON p.id = pei.party_id AND pei.id_type = 'IC_ID'
    WHERE p.id = :party_id;

    -- If ic_id IS NULL, contractor has no settlement data

UI HANDLING:

    If IC_ID is NULL:
        - Hide settlement tab/section
        - Show message: "No settlement data available for this contractor"
    
    If CONTRACTOR_GUID is NULL:
        - Hide insurance tab/section
        - Show message: "No insurance data available for this contractor"

====================================================================
SECTION 6 — ADDRESSING PORTAL GAPS
====================================================================

This section directly addresses the gaps identified by the portal agent.

6.1 SETTLEMENT DATA
--------------------------------------------------------------------

Gap: "Settlement data is NOT in the 16-table model."

Resolution:
    - Settlement data remains in legacy ICP (TBL_CHECKS, SETTLEMENTS, etc.)
    - Portal queries PostgreSQL for contractor profile (PARTY)
    - Portal queries ICP for settlement using IC_ID from party_external_id
    - Join happens in application code, not database

Join pattern:
    party_external_id.external_id (where id_type='IC_ID') → TBL_CHECKS.ICID

Fields available from legacy:
    - CheckDate (TBL_CHECKS.CHECK_DATE)
    - NetAmount (TBL_CHECKS.AMT)
    - Void status (TBL_CHECKS.VOID)
    - Invoice reference (TBL_CHECKS.INVOICEID)

6.2 INSURANCE DATA
--------------------------------------------------------------------

Gap: "Insurance is a separate domain, not covered."

Resolution:
    - Insurance data remains in PROD_API_INSURANCE_RAW
    - Portal queries PostgreSQL for contractor profile
    - Portal queries Insurance API using CONTRACTOR_GUID from party_external_id
    - Join happens in application code

Join pattern:
    party_external_id.external_id (where id_type='CONTRACTOR_GUID') 
        → CONTRACTS.CONTRACTORGUID
        → INSUREDS (via contract relationships)
        → EXPOSURE_ELECTIONS (via INSURED_ID)

6.3 DIRECT DEPOSIT / PAYMENT DATA
--------------------------------------------------------------------

Gap: "ExternalSystemIds → SettlementsProfile → Business is a separate path."

Resolution:
    - USEREXTERNALSYSTEMIDS is keyed on USERS.ID (numeric)
    - party_external_id stores USER_NUMERIC_ID
    - Portal can resolve the path:
        party_id → party_external_id (USER_NUMERIC_ID) → USEREXTERNALSYSTEMIDS

Join pattern:
    party_external_id.external_id (where id_type='USER_NUMERIC_ID')
        → USEREXTERNALSYSTEMIDS.USERID
        → EXTERNALID links to SettlementsProfile

6.4 GRAPHQL SCHEMAS
--------------------------------------------------------------------

Gap: "Most OMS servers have empty GraphQL schemas."

Resolution:
    This is NOT a data model issue — it's implementation work.
    The data connections are now defined:
    
    Contractor server should expose:
        - GetContractor(partyId) → queries PARTY
        - GetContractorSettlements(partyId) → uses IC_ID to query legacy
        - GetContractorInsurance(partyId) → uses CONTRACTOR_GUID to query legacy

    Settlement server should expose:
        - GetSettlements(partyId) → resolves IC_ID, queries TBL_CHECKS
        - GetSettlementSummary(partyId, dateRange) → aggregates from TBL_CHECKS

    Insurance server should expose:
        - GetInsuranceContracts(partyId) → resolves CONTRACTOR_GUID, queries CONTRACTS
        - GetCoverageElections(partyId) → queries EXPOSURE_ELECTIONS via INSURED_ID

6.5 MUTATIONS
--------------------------------------------------------------------

Gap: "No write operations designed."

Resolution:
    Mutations target different systems based on data ownership:

    NEW POSTGRESQL (enrollment/contractor data):
        - UpdateContractorProfile → UPDATE party
        - CreateEnrollment → INSERT enrollment
        - UpdateDocument → UPDATE document

    LEGACY ICP (settlement data):
        - UpdateDirectDeposit → writes to ICP via existing APIs
        - No direct PostgreSQL writes for settlement

    LEGACY INSURANCE:
        - UpdateCoverage → writes to Insurance API
        - No direct PostgreSQL writes for insurance

    CRITICAL: Writes do NOT go through party_external_id.
    party_external_id is READ-ONLY for lookups.
    Writes go to the system that owns the data.

====================================================================
SECTION 7 — QUERY EXAMPLES FOR COMMON PORTAL PAGES
====================================================================

7.1 CONTRACTOR PROFILE PAGE
--------------------------------------------------------------------

    -- Step 1: Get contractor profile from PostgreSQL
    SELECT 
        p.id AS party_id,
        p.legal_name,
        p.party_type,
        p.status,
        p.party_attributes,
        pa.street_line_1, pa.city, pa.state, pa.postal_code,
        pc.contact_value AS email
    FROM party p
    LEFT JOIN party_address pa ON pa.party_id = p.id AND pa.address_type = 'HOME'
    LEFT JOIN party_contact pc ON pc.party_id = p.id AND pc.contact_type = 'EMAIL'
    WHERE p.id = :party_id;

    -- Step 2: Get legacy IDs for subsequent queries
    SELECT id_type, external_id
    FROM party_external_id
    WHERE party_id = :party_id;

    -- Returns: IC_ID, CONTRACTOR_GUID, USER_NUMERIC_ID (as available)

7.2 SETTLEMENTS PAGE
--------------------------------------------------------------------

    -- Requires IC_ID from party_external_id
    SELECT 
        c.CHECK_DATE,
        c.AMT AS net_amount,
        c.VOID,
        i.ID AS invoice_id
    FROM icp.TBL_CHECKS c
    LEFT JOIN icp.TBL_INVOICES i ON c.INVOICEID = i.ID
    WHERE c.ICID = :ic_id
    ORDER BY c.CHECK_DATE DESC;

7.3 INSURANCE PAGE
--------------------------------------------------------------------

    -- Requires CONTRACTOR_GUID from party_external_id
    SELECT 
        c.ID AS contract_id,
        c.TYPE AS contract_type,
        c.STATUS,
        ee.START_DATE AS coverage_start,
        ee.TERMINATION_DATE AS coverage_end
    FROM insurance.CONTRACTS c
    LEFT JOIN insurance.EXPOSURE_ELECTIONS ee 
        ON ee.INSURED_ID = (
            SELECT ID FROM insurance.INSUREDS 
            WHERE -- match by SSN or other identifier
        )
    WHERE c.CONTRACTORGUID = :contractor_guid;

7.4 ENROLLMENT HISTORY
--------------------------------------------------------------------

    -- Pure PostgreSQL query (no legacy join needed)
    SELECT 
        e.id AS enrollment_id,
        e.status,
        e.started_at,
        e.completed_at,
        ep.name AS package_name,
        e.role_type
    FROM enrollment e
    JOIN enrollment_package ep ON e.package_id = ep.id
    WHERE e.contractor_party_id = :party_id
    ORDER BY e.started_at DESC;

====================================================================
SECTION 8 — ERROR HANDLING
====================================================================

MISSING LEGACY ID:

    -- Check if contractor has settlement access
    SELECT COUNT(*) 
    FROM party_external_id 
    WHERE party_id = :party_id AND id_type = 'IC_ID';
    
    -- If 0: Contractor is ICM_ONLY, no settlement data exists

LEGACY SYSTEM UNAVAILABLE:

    -- If ICP query fails, show cached data or graceful error
    -- Do NOT fail the entire page — show PostgreSQL data with
    -- "Settlement data temporarily unavailable" message

ID TYPE MISMATCH:

    -- Always cast external_id appropriately
    IC_ID:           CAST(external_id AS INTEGER)
    CONTRACTOR_GUID: external_id (already TEXT/UUID)
    USER_NUMERIC_ID: CAST(external_id AS INTEGER)

====================================================================
SECTION 9 — SUMMARY: WHAT LIVES WHERE
====================================================================

    ┌─────────────────────────────┬──────────────────┬─────────────────────┐
    │         Data Type           │     Location     │     Join Key        │
    ├─────────────────────────────┼──────────────────┼─────────────────────┤
    │ Contractor profile          │ PostgreSQL       │ party.id            │
    │ Contractor addresses        │ PostgreSQL       │ party_address.party_id│
    │ Contractor contacts         │ PostgreSQL       │ party_contact.party_id│
    │ Enrollments + events        │ PostgreSQL       │ enrollment.id       │
    │ Documents + approvals       │ PostgreSQL       │ document.id         │
    │ Contracts (onboarding)      │ PostgreSQL       │ contract.id         │
    │ User accounts               │ PostgreSQL       │ user_account.id     │
    ├─────────────────────────────┼──────────────────┼─────────────────────┤
    │ Settlement/checks           │ Legacy ICP       │ IC_ID               │
    │ Banking info                │ Legacy ICP       │ IC_ID               │
    │ Rollup/business grouping    │ Legacy ICP       │ ROLLUP_ID           │
    ├─────────────────────────────┼──────────────────┼─────────────────────┤
    │ Insurance contracts         │ Legacy Insurance │ CONTRACTOR_GUID     │
    │ Coverage elections          │ Legacy Insurance │ CONTRACTOR_GUID     │
    │ Insured profiles            │ Legacy Insurance │ CONTRACTOR_GUID     │
    ├─────────────────────────────┼──────────────────┼─────────────────────┤
    │ External system IDs         │ Legacy ICM       │ USER_NUMERIC_ID     │
    │ SettlementsProfile link     │ Legacy ICM       │ USER_NUMERIC_ID     │
    └─────────────────────────────┴──────────────────┴─────────────────────┘

    BRIDGE TABLE: party_external_id connects PostgreSQL party.id to all legacy keys.

====================================================================
END OF GUIDE
====================================================================