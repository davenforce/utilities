# Data Model Explanation

**Version:** 4.9
**Last Updated:** March 2026

---

## Executive Summary

This document explains the reasoning behind the new contractor onboarding schema. The goal is simple: build a data model that matches how the business actually works, not how legacy systems evolved over time.

The result is **17 production tables** (plus 3 temporary migration tables) that answer clear business questions, with JSON handling variability and configuration living in data rather than code.

---

## 1. What We Fixed Compared to the Old World

The biggest pain in the previous system wasn't the amount of data—it was the shape of the data. We had:

- **Dual IDs everywhere** — NEW_ID and OLD_ID columns polluting every table
- **Inconsistent enums** — the same concept with different values across tables
- **Logic buried in code or XML** — workflows and rules scattered across application layers
- **Overloaded tables** — single tables serving unrelated purposes
- **No reliable history** — impossible to answer "what was true on date X?"
- **Document chaos** — documents behaving differently for each client with no clear ownership model

The new model eliminates all of this. Everything the UI exposes—contractors, enrollments, contracts, documents—now has a clean, predictable structure behind it. No unnecessary indirection, no mysterious fields.

---

## 2. How the System Really Works

Onboarding is simple when you describe it the way people think about it:

```
Party → Enrollment (journey) → Contract (ongoing) → Documents + Events
```

| Concept | Business Question |
|---------|-------------------|
| Party | Who is this entity? |
| Enrollment | What journey did they go through to onboard? |
| Contract | What agreement is currently active? |
| Document | What proof do we have on file? |
| Events | What happened and when? |
| Package/Config | What rules were applied? |

If a piece of data doesn't answer one of these questions, it doesn't belong in the model.

---

## 3. Unified Identity: The PARTY Model

We now have one identity table: **PARTY**.

| Entity Type | In the Old World | In the New World |
|-------------|------------------|------------------|
| Contractor | CONTRACTORS table | PARTY (type=PERSON) |
| Client | DIM_CLIENT table | PARTY (type=ORGANIZATION) |
| Location | TBL_ESIGNTERMINALLOCATIONS | PARTY (type=ORGANIZATION) |
| Business Contractor | Separate handling | PARTY (type=ORGANIZATION) |

### Why This Works

- Single source of truth for "who is this entity"
- Type-specific details live in `party_attributes` as structured JSON
- No separate PERSON or ORG tables — the extraction model proved these would be sparse and inflexible
- Relationships are explicit — PARTY_RELATIONSHIP handles client→location, master→subcontractor, etc.

### What About Different Attributes?

The `party_attributes` JSON is structured, not chaotic:

```json
// PERSON (Contractor)
{
  "party_subtype": "CONTRACTOR",
  "person": {
    "first_name": "John",
    "last_name": "Smith",
    "date_of_birth": "1985-06-15"
  },
  "identity": {
    "ssn_last4": "1234",
    "drivers_license": {...}
  },
  "work": {
    "based_state": "CA",
    "contract_type": "subcontractor"
  },
  "legacy_ids": {
    "user_id": "...",
    "user_numeric_id": 12345,
    "ic_id": 67890,
    "contractor_guid": "..."
  }
}

// ORGANIZATION (Client)
{
  "party_subtype": "CLIENT",
  "organization": {
    "dba_name": "Acme Logistics",
    "tax_id": "12-3456789"
  },
  "industry": {
    "name": "Courier",
    "naics_code": "492110"
  },
  "capabilities": {
    "allow_enrollment": true,
    "allow_esign": true
  }
}
```

Commonly-queried paths have functional indexes — performance is not sacrificed for flexibility.

---

## 4. Enrollment: A Journey That Becomes a Record

This is one of the most important conceptual clarifications in the new model.

### The Lifecycle Model

```
┌─────────────────────────────────────────────────────────────────────┐
│ ACTIVE PHASE (mutable)         | TERMINAL PHASE (frozen)            │
│ ────────────────────────────── | ──────────────────────────────     │
│ STARTED → IN_PROGRESS          | APPROVED / REJECTED /              │
│     ↓         ↓                | COMPLETED / CANCELLED              │
│ [steps progress, docs upload]  | [historical record, no changes]    │
│     ↓         ↓                |                                    │
│ SUBMITTED ──────────────────→  | (submission_snapshot captured)     │
│     ↓                          |                                    │
│ PENDING_REVIEW ─────────────→  |                                    │
└─────────────────────────────────────────────────────────────────────┘
```

### Two Distinct Phases

**Active Phase (STARTED, IN_PROGRESS):**
- Contractor is working through steps
- Documents being uploaded
- Progress tracked via `current_step`
- `last_accessed_at` updating
- Events accumulating (STEP_COMPLETED, DOCUMENT_UPLOADED)

**Terminal Phase (APPROVED, REJECTED, COMPLETED, CANCELLED):**
- Record is frozen
- Becomes historical truth of "what they submitted"
- `submission_snapshot` contains immutable point-in-time capture
- No further modifications allowed

### The Snapshot Moment

When status transitions to SUBMITTED, the `submission_snapshot` captures:

```json
{
  "form_submission": {
    "personal_info": {"first_name": "John", "last_name": "Smith"},
    "tax_classification": "1099",
    "documents_provided": ["DL", "INSURANCE_CERT", "W9"]
  },
  "config_at_submission": {
    "package_id": "pkg-123",
    "config_version": 3,
    "required_documents": ["DL", "INSURANCE_CERT", "W9"]
  },
  "submitted_at": "2024-01-15T14:30:00Z"
}
```

This snapshot is immutable — it answers "what did they actually submit and under what rules?"

---

## 5. Enrollment vs. Contract: Different Questions, Different Tables

The old system conflated these concepts, causing endless confusion.

| Aspect | Enrollment | Contract |
|--------|-----------|----------|
| Nature | Journey → frozen record | Ongoing legal state |
| Mutability | Mutable during journey, frozen after | Always mutable until terminated |
| Question answered | "What did they go through?" | "What's active right now?" |
| Time relationship | Historical record | Current state |
| Can be reopened? | No — create new enrollment | Yes — renew, amend, update |
| Lifecycle | STARTED → ... → APPROVED | PENDING → ACTIVE → TERMINATED |

### Real-World Example

**January 15:** Contractor enrolls with Client A
- Enrollment created (STARTED)
- Progresses through steps (IN_PROGRESS)
- Submits (SUBMITTED) — snapshot captured
- Reviewed and approved (APPROVED) — enrollment frozen

**January 20:** Contract created from approved enrollment
- Contract status: ACTIVE
- Linked to enrollment via `enrollment_id`

**June 1:** Contract renewed with updated terms
- Contract updated — reflects new terms
- Enrollment unchanged — still shows January submission

**Support question:** "What did they submit originally?" → Answer comes from **enrollment** (frozen record)
**Compliance question:** "What are the current terms?" → Answer comes from **contract** (current state)

### The Simple Explanation

> "Enrollment tells us what happened during onboarding. Contract tells us what's legally active now."

---

## 6. Rules Live in Data, Not Code

Instead of burying client-specific logic in application code or XML configurations scattered across systems, everything lives in:

- **ENROLLMENT_PACKAGE** — the template definition
- **ENROLLMENT_PACKAGE_CONFIG** — versioned rules as JSON

### What's Configurable

| Configuration | JSON Column | Example |
|---------------|-------------|---------|
| Workflow steps | workflow_config | Step sequence, required modules |
| Document requirements | document_config | Which docs needed, alternatives allowed |
| Insurance rules | insurance_config | Coverage minimums, acceptable carriers |
| Background check settings | background_check_config | Check types, thresholds |
| Approval logic | approval_config | Auto-approve conditions, notification targets |
| Contract creation | contract_config | Tax type, invite settings |

### Why This Matters

- **Old way:** "California needs an extra form" = code change + deployment + testing
- **New way:** "California needs an extra form" = update `document_config` JSON

Configuration changes become data changes, not code changes.

### Versioning Protects In-Flight Enrollments

When config changes:

1. New ENROLLMENT_PACKAGE_CONFIG record created with incremented `config_version`
2. Existing enrollments keep their `package_config_id` reference
3. New enrollments get the new config

**No enrollment is ever affected by config changes made after it started.**

---

## 7. JSON: Pressure Valve, Not Junk Drawer

JSON handles what doesn't fit cleanly in columns:

| Use Case | Why JSON |
|----------|----------|
| Party attributes | Vary by party type and client |
| Workflow configuration | Complex, nested, client-specific |
| Form submissions | Unpredictable field sets |
| Document metadata | Variable by document type |
| Event payloads | Different data per event type |
| Custom settings | True one-offs |

### What Stays Relational

Important relationships remain as proper foreign keys:

- Who owns a document → `owner_type`, `owner_id`
- Which package applies → `package_id`, `package_config_id`
- Which parties form a contract → CONTRACT_PARTY table
- How parties relate → PARTY_RELATIONSHIP table
- Legacy system lookups → PARTY_EXTERNAL_ID table

### Naming Convention

| Suffix | Purpose | Examples |
|--------|---------|----------|
| *_attributes | Business-domain attributes by type | party_attributes |
| *_config | Rules that drive behavior | workflow_config, document_config |
| *_details | Extended business data | document_details, contract_details |
| *_stats | Computed/derived statistics | source_stats, usage_stats |
| *_context | Snapshot of related data | config_context |
| *_snapshot | Immutable point-in-time capture | submission_snapshot |
| *_data | Event-specific payload | event_data, enrollment_data |
| custom_settings | Client overrides | One-off exceptions |

### Guarding Against Chaos

- Documented JSON schemas in DDL comments
- Functional indexes on commonly-queried paths
- Application-level validation against JSON Schema
- Naming conventions that signal intent

---

## 8. Document Ownership: Global vs. Local

Documents behave the way users expect:

### Global Documents (PARTY-owned)

```sql
owner_type = 'PARTY'
owner_id = contractor_party_id
```

- **Examples:** Driver's license, insurance certificate, background check results
- **Behavior:** Upload once → satisfies requirements across all clients/enrollments

### Local Documents (ENROLLMENT-owned)

```sql
owner_type = 'ENROLLMENT'
owner_id = enrollment_id
```

- **Examples:** Client-specific agreements, signed contracts, state-specific forms
- **Behavior:** Belongs to that specific enrollment only

### Why Polymorphic Ownership Works Here

- Document metadata is identical regardless of owner
- Storage layer doesn't care about ownership
- Single table = single API = simpler code
- Mirrors actual business behavior

### Tracking Requirement Satisfaction

ENROLLMENT_DOCUMENT_STATUS answers: "Has enrollment X satisfied requirement Y?"

```sql
SELECT * FROM enrollment_document_status
WHERE enrollment_id = 'xyz' AND status != 'APPROVED';
-- Returns outstanding requirements
```

---

## 9. Events: Operational History, Not Forensic Audit

Event tables capture business milestones for operational use:

### Enrollment Events

| Event Type | When Captured |
|-----------|---------------|
| STEP_COMPLETED | Contractor finishes a workflow step |
| DOCUMENT_UPLOADED | Document attached to enrollment |
| WORKFLOW_COMPLETED | All steps finished |
| ENROLLMENT_APPROVED | Admin approves submission |
| ENROLLMENT_REJECTED | Admin rejects submission |

### Contract Events

| Event Type | When Captured |
|-----------|---------------|
| CREATED | Contract record created |
| ACTIVATED | Contract becomes active |
| RENEWED | Contract extended |
| TERMINATED | Contract ended |
| SUSPENDED | Contract temporarily paused |

### What Events Are For ✅

- Support questions: "When did they complete step 3?"
- Timeline reconstruction: "Show me the enrollment journey"
- Operational dashboards: "How many approvals today?"

### What Events Are NOT For ❌

- Field-level audit: "What was the exact value before/after?"
- Forensic compliance: "Prove no tampering occurred"

For full audit requirements, use:
- PostgreSQL `pg_audit` extension
- Change Data Capture (CDC) tools
- Application-level audit logging

---

## 10. Legacy Integration: The party_external_id Bridge

The new schema uses UUIDs as the primary key for PARTY. But legacy systems that weren't migrated use different keys:

| Legacy System | Join Key | Data Type |
|---------------|----------|-----------|
| ICP Settlement | IC_ID | Integer |
| Insurance | CONTRACTOR_GUID | UUID |
| Direct Deposit (ICM) | USER_NUMERIC_ID | Integer |

The `party_external_id` table maps each PARTY to its legacy identifiers.

### One row per ID type per contractor:

| party_id | id_type | external_id |
|----------|---------|-------------|
| 2590EC19-EF64-44EF-B2ED-... | IC_ID | 254753 |
| 2590EC19-EF64-44EF-B2ED-... | CONTRACTOR_GUID | A47C55E2-EA1E-4233-... |
| 2590EC19-EF64-44EF-B2ED-... | USER_NUMERIC_ID | 293783 |

### Coverage by Contractor Type

| Contractor Type | USER_NUMERIC_ID | IC_ID | CONTRACTOR_GUID |
|----------------|-----------------|-------|-----------------|
| ICM_ONLY | ✅ Always | ❌ NULL | ❌ NULL |
| DIRECT | ✅ Always | ✅ Always | ✅ Always |
| MASTER | ✅ Always | ✅ Always | ✅ Always |
| SUB | ✅ Always | ✅ Always | ✅ Always |

### Usage Examples

**Forward lookup** (party_id → legacy system):

```sql
-- Get settlements for a contractor
SELECT c.*
FROM party_external_id pei
JOIN icp.TBL_CHECKS c ON c.ICID = CAST(pei.external_id AS INTEGER)
WHERE pei.party_id = :party_id AND pei.id_type = 'IC_ID';
```

**Reverse lookup** (legacy ID → party_id):

```sql
-- Webhook received ic_id, find the contractor
SELECT p.*
FROM party p
JOIN party_external_id pei ON p.id = pei.party_id
WHERE pei.id_type = 'IC_ID' AND pei.external_id = '254753';
```

### Why Not Just Use party_attributes.legacy_ids?

The `legacy_ids` JSON already exists in `party_attributes`. Why a separate table?

- **JSON indexes are fragile** — query planners miss them with slight expression differences
- **Reverse lookups are slow** — finding a party by ic_id requires scanning all JSON
- **Every service needs to know JSON paths** — scatters logic across codebase
- **No FK constraints** — can't enforce referential integrity

---

## 11. Classification (W-2/1099) Simplified

Tax classification is handled at the package level, not scattered across tables:

```sql
ENROLLMENT_PACKAGE
  └── tax_type: "1099" or "W2"
  └── contract_type: "subcontractor" or "employee"
```

### How It Works

1. Package defines allowed classification
2. Contractor enrolls using appropriate package
3. Enrollment inherits classification
4. Contract created with correct tax treatment

### Multiple Classifications

A contractor can work for:
- Client A as 1099 (subcontractor)
- Client B as W-2 (employee)

This creates two enrollments, two contracts, one PARTY record. Clean and traceable.

---

## 12. What Developers Actually Touch

Despite the complete model, most development work involves a small subset:

### Common Operations

| Task | Tables Involved |
|------|----------------|
| Get contractor profile | PARTY, PARTY_ADDRESS, PARTY_CONTACT |
| Start enrollment | ENROLLMENT, ENROLLMENT_PACKAGE |
| Track progress | ENROLLMENT, ENROLLMENT_EVENT |
| Check documents | ENROLLMENT_DOCUMENT_STATUS, DOCUMENT |
| Create contract | CONTRACT, CONTRACT_PARTY |
| View history | ENROLLMENT_EVENT, CONTRACT_EVENT |
| Get legacy IDs for external queries | PARTY_EXTERNAL_ID |

### Join Depth

Most queries require 3-4 tables maximum. If you need more, something's wrong.

---

## 13. Guiding Principles Summary

| Principle | Application |
|-----------|-------------|
| Keep schema lean | 17 focused tables, not dozens of scattered ones |
| Unified identity | One PARTY table with JSON for type-specific attributes |
| Journey → Record | Enrollment is mutable during onboarding, frozen after |
| Ongoing state | Contract reflects current legal relationship |
| Rules as data | Package config stored in JSON, not code |
| Relational where it matters | FKs for ownership, relationships, key references |
| JSON where it varies | Attributes, config, submissions, event payloads |
| Bridge, don't contaminate | Legacy IDs in dedicated lookup table, not baked into core |
| Shallow join depth | Common operations touch few tables |

---

## 14. Model Explanation

Use these when someone asks "why did you do it this way?"

> "We only made true business concepts first-class tables."

> "Everything messy or fast-changing lives in JSON. Everything we join on stays relational."

> "Enrollment is a journey that becomes a frozen record. Contract is an ongoing relationship."

> "A contractor uploads a license once and it works everywhere."

> "If a concept can be explained in one sentence, it gets a table. If it can't, it gets JSON."

> "The whole model fits on one whiteboard. If it doesn't, we over-engineered it."

> "Rules live in data. Changing client requirements is a config update, not a code deployment."

> "Legacy systems connect through the bridge table, not by polluting the core model."

---

## 15. Table Inventory

### Core Identity (5 tables)

| Table | Purpose |
|-------|---------|
| party | Unified who-is-this |
| party_address | Where are they |
| party_contact | How to reach them |
| party_relationship | How parties connect |
| party_external_id | Bridge to legacy system IDs |

### User Management (1 table)

| Table | Purpose |
|-------|---------|
| user_account | Login credentials + role |

### Enrollment Flow (5 tables)

| Table | Purpose |
|-------|---------|
| enrollment_package | Workflow templates |
| enrollment_package_config | Versioned rules |
| invitation | Access codes |
| enrollment | Onboarding journey |
| enrollment_event | Journey milestones |

### Document Management (3 tables)

| Table | Purpose |
|-------|---------|
| document_type | Document definitions |
| document | Actual documents |
| enrollment_document_status | Requirement satisfaction |

### Contract Management (3 tables)

| Table | Purpose |
|-------|---------|
| contract | Legal agreements |
| contract_party | Who's involved |
| contract_event | Lifecycle changes |

### Migration Tracking (3 temporary tables)

| Table | Purpose |
|-------|---------|
| migration_xwalk_direct | 1:1 source-to-target ID mapping |
| migration_xwalk_composite | Composite key mapping for MD5-generated IDs |
| migration_stats | Pre/post counts, variance analysis, validation |

---

## 16. Migration Tracking Tables

These three tables exist only during migration to provide bidirectional traceability between the new PostgreSQL schema and legacy source systems. After validation, they are archived to Parquet and dropped from production.

### Why We Need Migration Tracking

During and after migration, we need to answer:
- "Where did this PostgreSQL record come from?"
- "What happened to legacy record X?"
- "Did we migrate everything? What's missing?"
- "Why do counts differ between source and target?"

### migration_xwalk_direct

**Purpose:** Maps records where the source system has a usable primary key.

| Column | Description |
|--------|-------------|
| target_table | PostgreSQL table name (e.g., 'party', 'enrollment') |
| target_id | New UUID in PostgreSQL |
| source_table | Legacy table name (e.g., 'TBL_ICS', 'ESIGNINSTANCES') |
| source_id | Legacy primary key (as string) |
| migration_batch | Client identifier for the migration run |

**Used for:** party, enrollment, contract, document, user_account, enrollment_package, etc.

### migration_xwalk_composite

**Purpose:** Maps records where the target ID is generated via MD5 hash from multiple source columns (no single source PK).

| Column | Description |
|--------|-------------|
| target_table | PostgreSQL table name |
| target_id | MD5-generated UUID |
| source_table | Legacy table name |
| source_key_values | JSON object with all columns used in the MD5 |
| migration_batch | Client identifier |

**Used for:** party_address, party_contact, party_relationship, enrollment_event, contract_event, contract_party, enrollment_document_status

### migration_stats

**Purpose:** Captures pre/post migration counts, variance analysis, and data quality metrics for each client migration.

| Column | Description |
|--------|-------------|
| migration_batch | Client identifier (e.g., 't_and_t_logistics') |
| client_name | Human-readable name |
| pre_counts | Expected counts from source queries (JSON) |
| post_counts | Actual counts in PostgreSQL (JSON) |
| variance | Differences with explanations (JSON) |
| linkage_stats | FK resolution rates, orphaned records (JSON) |
| review_items | Issues flagged for manual review (JSON) |

### Migration Table Lifecycle

```
┌─────────────────────────────────────────────────────────────────┐
│ PHASE 1: During Migration                                      │
│ - xwalk tables populated as each record is inserted            │
│ - stats table updated with counts after each table load        │
│                                                                 │
│ PHASE 2: Validation                                            │
│ - Run reconciliation queries using xwalk tables                │
│ - Investigate variances in migration_stats                     │
│ - Resolve review_items flagged for attention                   │
│                                                                 │
│ PHASE 3: Archive & Cleanup                                     │
│ - Export all 3 tables to Parquet (permanent archive)           │
│ - DROP migration_xwalk_direct                                  │
│ - DROP migration_xwalk_composite                               │
│ - DROP migration_stats                                         │
│ - Production schema now contains only 17 core tables           │
└─────────────────────────────────────────────────────────────────┘
```

---

## Conclusion

This schema is designed to:

- **Match business reality** — concepts map to how people actually think
- **Enable flexibility** — client-specific needs handled without schema changes
- **Preserve history** — enrollment journeys become frozen records
- **Support evolution** — JSON pressure valves prevent schema churn
- **Simplify development** — shallow joins, clear ownership, predictable structure
- **Ensure traceability** — migration tables provide full lineage during transition
- **Bridge to legacy** — party_external_id connects new model to unmigrated systems

---

## Appendix

Relevant Model Diagrams - [Lucidchart link referenced in original PDF]
