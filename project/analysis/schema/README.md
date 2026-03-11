# Schema Analysis & Field Mapping

Data model analysis and field mappings between legacy APIs and unified Party schema.

## Documents

### 🗺️ [CONTRACTORS_API_FIELD_MAPPING.md](./CONTRACTORS_API_FIELD_MAPPING.md)
Comprehensive field mapping for Contractors API:
- Source fields → Target Party schema
- JSONB attribute paths
- Data transformation logic
- Field-by-field mapping for all endpoints

### 🗺️ [CONTRACTORS_API_PARTY_FIELD_MAP.md](./CONTRACTORS_API_PARTY_FIELD_MAP.md)
Party-centric field mapping:
- Party table structure
- PartyContact mappings
- PartyAddress mappings
- party_attributes JSONB structure

### 📋 [PARTY_SCHEMA_FINDINGS.md](./PARTY_SCHEMA_FINDINGS.md)
Detailed analysis of Party schema implementation:
- Schema overview
- Migration status (what's migrated vs. what's blocked)
- Sample data analysis
- Recommendations

### 📖 [TARGET_SCHEMA_REFERENCE.md](../endpoints/feasibility/TARGET_SCHEMA_REFERENCE.md)
OMS schema reference documentation (in feasibility directory for endpoint planning).

---

## Key Schema Concepts

### Party Table
Unified model for both contractors (PERSON) and clients (ORGANIZATION):
```sql
party (
  id UUID PRIMARY KEY,
  party_type VARCHAR(20),      -- 'PERSON' or 'ORGANIZATION'
  legal_name VARCHAR(500),
  status VARCHAR(20),           -- 'ACTIVE' or 'INACTIVE'
  external_id VARCHAR(255),     -- Legacy ID crosswalk
  party_attributes JSONB,       -- Flexible attributes
  created_at TIMESTAMP,
  updated_at TIMESTAMP
)
```

### Related Tables
- **party_contact** - Emails, phones (normalized)
- **party_address** - Physical addresses (normalized)
- **contract** - Client-contractor relationships
- **contract_party** - Many-to-many join (CLIENT, CONTRACTOR roles)
- **xwalk_bridge** - Legacy ID mappings (contractor_guid, ic_id, etc.)

### JSONB Attributes Structure
```json
{
  "person": { "first_name", "last_name", "dob", "ssn_last4" },
  "work": { "dot_number", "fmcsa_number", "contracted_date" },
  "identity": { "license_state", "license_number_last4" },
  "legacy_ids": { "contractor_guid", "ic_id", "user_id" },
  "sub_info": { "master_contractor_guid", "rollup_id" }
}
```

---

## Migration Status

### ✅ Migrated
- Core party data (names, types, status)
- Contact information (emails, phones)
- Addresses
- Legacy ID mappings
- Basic work attributes
- Contract relationships

### ❌ Not Yet Migrated (BLOCKER)
- DOT numbers
- FMCSA numbers
- Full driver's license numbers
- License expiration dates

**Impact:** Blocks 4.1M req/month (90% of migration traffic)

---

## Navigation

- **Parent:** [project/analysis/README.md](../README.md)
- **Endpoint Analysis:** [../endpoints/](../endpoints/)
