# Endpoint Analysis

Detailed analysis of endpoints to be migrated.

## Documents

### 📊 [MIGRATION_ENDPOINTS.md](./MIGRATION_ENDPOINTS.md)
Comprehensive production traffic analysis:
- Request volume by endpoint and client
- Prioritization based on usage
- Client distribution
- Endpoint categorization by source API

### 📊 [ENDPOINT_ANALYSIS.md](./ENDPOINT_ANALYSIS.md)
Technical analysis of endpoint implementations:
- Implementation patterns
- Database access patterns
- External service dependencies

---

## Feasibility Studies

The **[feasibility/](./feasibility/)** directory contains detailed migration feasibility studies for high-traffic endpoints:

### Summary Documents
- **[FEASIBILITY_SUMMARY.md](./feasibility/FEASIBILITY_SUMMARY.md)** - Executive summary
- **[TIER2_SUMMARY.md](./feasibility/TIER2_SUMMARY.md)** - Medium-complexity endpoints
- **[ENDPOINT_CATEGORIZATION.md](./feasibility/ENDPOINT_CATEGORIZATION.md)** - Categorization framework
- **[TARGET_SCHEMA_REFERENCE.md](./feasibility/TARGET_SCHEMA_REFERENCE.md)** - OMS schema reference

### Endpoint-Specific Studies
- **[contractors_endpoint.md](./feasibility/contractors_endpoint.md)** - GET `/contractors`
- **[contractors_by_id_endpoint.md](./feasibility/contractors_by_id_endpoint.md)** - GET `/contractors/{id}`
- **[contractor_phones_endpoint.md](./feasibility/contractor_phones_endpoint.md)** - GET `/contractors/{id}/phones` ⭐ PILOT
- **[contractor_clients_endpoint.md](./feasibility/contractor_clients_endpoint.md)** - GET `/contractors/{id}/clients`
- **[contractor_contracts_endpoint.md](./feasibility/contractor_contracts_endpoint.md)** - GET `/contractors/{id}/contracts`
- **[client_contractor_documents_endpoint.md](./feasibility/client_contractor_documents_endpoint.md)** - GET `/clients/{id}/contractors/{id}/documents`

---

## Priority Ranking

| Endpoint | Traffic | Complexity | Priority | Blockers |
|----------|---------|------------|----------|----------|
| `/contractors/{id}/phones` | 824K | LOW | **P0** | None - PILOT CANDIDATE |
| `/contractors` | 1.15M | MEDIUM | P1 | ICM data migration |
| `/contractors/{id}` | 904K | HIGH | P1 | ICM data migration |
| `/contractors/{id}/clients` | 621K | LOW | P2 | None |
| `/clients/{id}/contractors/{id}/documents` | 767K | MEDIUM | P2 | None |

---

## Navigation

- **Parent:** [project/analysis/README.md](../README.md)
- **Schema Analysis:** [../schema/](../schema/)
