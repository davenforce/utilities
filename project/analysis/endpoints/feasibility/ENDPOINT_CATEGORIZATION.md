# API Endpoint Categorization for Migration

**Generated:** 2026-03-05
**Purpose:** Categorize all endpoints from MIGRATION_ENDPOINTS.md by source API to determine migration scope

---

## Executive Summary

From the **131.5M total requests** analyzed across **48 unique endpoints** in production:

- **Settlements API endpoints (NOT MIGRATING):** 127.9M requests (97.2%)
- **Contractors API endpoints (MIGRATING):** 3.6M requests (2.7%)
- **Integrations/Webhooks API endpoints:** TBD
- **Unknown/Legacy endpoints:** < 1%

**Key Finding:** The vast majority of traffic (97%) goes to Settlements API endpoints which are **explicitly excluded** from this migration per requirements.

---

## Tier 1: Critical Endpoints (1M+ requests, 97.3% of traffic)

### 1. `/contractors/{contractor_id}/disbursements` - 96,198,770 requests (73.1%)
- **Source API:** api.settlements (DisbursementsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** LiveOps (95.7M), Zayzoon (456K)

### 2. `/settlements/{settlementId}/commissions` - 23,437,617 requests (17.8%)
- **Source API:** api.settlements (CommissionsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** RXO-XPO Last Mile (23M), Delivery and Distribution (341K)
- **Methods:** POST (18M), GET (5.3M)

### 3. `/settlements/{settlementId}` - 4,225,352 requests (3.2%)
- **Source API:** api.settlements (SettlementsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** RXO-XPO Last Mile (4.2M)
- **Methods:** GET, PUT, DELETE

### 4. `/contractors` - 2,755,395 requests (2.1%)
- **Source API:** api.contractors (ContractorsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** Zayzoon (1.5M), LiveOps (1.1M), RXO-XPO (122K)
- **Implementation:** GET with filters (icmClientId, external_id, of_id, date ranges, pagination)

### 5. `/contractors/{contractor_id}` - 1,299,370 requests (1.0%)
- **Source API:** api.contractors (ContractorsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** Zayzoon (621K), LaserShip (506K), LiveOps (172K)
- **Implementation:** GET with optional enrollment_id query param

---

## Tier 2: High Priority Endpoints (100K-999K requests, 2.6% of traffic)

### 1. `/contractors/{contractor_id}/phones` - 823,954 requests
- **Source API:** api.contractors (ContractorsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** Diakon Logistics (733K), LaserShip (79K)
- **Implementation:** GET phones for contractor by GUID

### 2. `/clients/{client_id}/contractors/{contractor_id}/documents` - 767,399 requests
- **Source API:** integrations API (DocumentsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** Diakon Logistics (738K), AIT Home Delivery (28K)
- **Implementation:** GET documents for specific client/contractor combination

### 3. `/contractors/{contractor_id}/clients` - 621,455 requests
- **Source API:** api.contractors (ContractorsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** Zayzoon (621K - requires OAuth whitelisting)
- **Implementation:** GET list of clients for a contractor

### 4. `/contractors/{contractor_id}/deductions` - 490,749 requests
- **Source API:** api.settlements (DeductionsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** Zayzoon (317K), RXO-XPO (174K)
- **Methods:** GET, POST

### 5. `/contractors/{contractor_id}/contracts` - 395,518 requests
- **Source API:** integrations API (ContractsController)
- **Decision:** ✅ **MIGRATING** - Proxy to GraphQL
- **Clients:** LaserShip (388K), Ryder Last Mile (5K), American Expediting (2.5K)
- **Implementation:** GET contracts for contractor

### 6. `/settlements/{settlementId}/commissions/batch` - 141,284 requests
- **Source API:** api.settlements (CommissionsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** Ryder Last Mile (138K), Survey.com (3.7K)

### 7. `/contractors/{contractor_id}/vendordeductions` - 115,711 requests
- **Source API:** api.settlements (VendorDeductionsController)
- **Decision:** ❌ **NOT MIGRATING** - Stays in Settlements API
- **Clients:** Zayzoon (116K)
- **Methods:** GET, POST, PUT

---

## Tier 3: Medium Priority Endpoints (10K-99K requests)

### Settlements API Endpoints (NOT MIGRATING):
- `/settlements` - 72,066 requests ❌
- `/settlements/{settlementId}/deductions/batch` - 26,049 requests ❌
- `/settlements/{settlementId}/deductions` - 23,926 requests ❌
- `/contractor-deduction-types` - 18,084 requests ❌
- `/reconciliations` - 13,219 requests ❌
- `/contractors/{contractor_id}/vendordeductions/{id}` - 12,096 requests ❌

### Integrations/Other API Endpoints (MIGRATING):
- `/enrollments/{enrollment_id}` - 48,763 requests ✅ (integrations)
- `/clients/{client_id}/invitations` - 11,986 requests ✅ (integrations)

---

## Tier 4: Low Priority Endpoints (<10K requests)

### Contractors API (MIGRATING):
- `/contractors/search` - 1,772 requests ✅
- `/mastersub` - 12 requests ✅
- `/mastersub/{contractor_id}` - 1 request ✅
- `/contractors/{contractor_id}/ic_ids` - 5 requests ✅
- `/contractors/{contractor_id}/rollup_ids` - 1 request ✅
- `/contractor-guids` - 2 requests ✅
- `/contractors/byclient` - 1 request ✅
- `/apicontractors/clients/{client_id}/contractors` - 162 requests ✅

### Settlements API (NOT MIGRATING):
- `/contractors/{contractor_id}/deductions/{contractor_deduction_id}` - 6,223 requests ❌
- `/settlements/{settlementId}/commissions/{commissionId}` - 5,260 requests ❌
- `/commission-types` - 3,298 requests ❌
- `/commission-types/{commissionTypeId}` - included above ❌
- `/deduction-types` - 2,157 requests ❌
- `/deduction-types/{deductionTypeId}` - included above ❌
- `/settlements/config/{name}` - 2 requests ❌
- `/contractors/{contractor_id}/deposit-options` - 2 requests (ACTUALLY IN CONTRACTORS API) ⚠️
- `/settlements/{settlementId}/batchcommissions` - 2 requests ❌
- `/settlements/{settlementId}/batchdeductions` - 2 requests ❌
- `/contractors/{contractor_id}/reserves` - 2 requests ❌
- `/contractors/{contractor_id}/legacysettlements/summary` - 2 requests ❌
- `/contractors/{contractor_id}/legacysettlements/{disbursementId}` - 2 requests ❌

### Integrations API (MIGRATING):
- `/clients/{client_id}/contracts` - 1,529 requests ✅
- `/clients/{client_id}/contractors` - 9 requests ✅
- `/contractors/{contractor_id}/subcontractors` - 4,915 requests ✅
- `/accounts/{account_id}/subcontractors` - 2 requests ✅
- `/contracts/{contract_id}/activations` - 48 requests ✅
- `/integrations/systems` - 35 requests ✅
- `/enrollments` - 34 requests ✅
- `/clients/{client_id}` - 1 request ✅

### Webhooks API (MIGRATING):
- `/clients/{client_id}/webhooks` - 1,130 requests ✅ (Tier 2, but small volume)

### Unknown/Legacy:
- `/clients/{client_id}/negotiable-enrollments` - 3,675 requests ⚠️
- `/clients/{client_id}/enrollments/videos` - 358 requests ⚠️
- `/enrollments/{enrollment_id}/videos` - 351 requests ⚠️
- `/accounts` - 3,280 requests ⚠️
- `/accounts/{account_id}/profile` - 159 requests ⚠️
- `/accounts/{account_id}/contracts` - 362 requests ⚠️
- `/clients/{client_id}/commission-line-items` - 2 requests ⚠️
- `/clients/{client_id}/expense-line-items` - 2 requests ⚠️
- `/verifications/vin/{vin}` - 69 requests ⚠️
- `/workflows/packages/{package_id}/contracts/count` - 280 requests ⚠️

---

## Migration Scope Summary

### ENDPOINTS TO MIGRATE (Total: ~15-20 endpoints, 3.6M requests, 2.7% of traffic)

#### **Contractors API Endpoints (13 endpoints)**
1. ✅ GET `/contractors` - 2.8M requests
2. ✅ GET `/contractors/{contractor_id}` - 1.3M requests
3. ✅ GET `/contractors/{contractor_id}/phones` - 824K requests
4. ✅ GET `/contractors/{contractor_id}/clients` - 621K requests
5. ✅ GET `/contractors/search` - 1,772 requests
6. ✅ GET `/contractors/{contractor_id}/ic_ids` - 5 requests
7. ✅ GET `/contractors/{contractor_id}/rollup_ids` - 1 request
8. ✅ GET `/contractors/{contractor_id}/deposit-options` - 2 requests
9. ✅ GET `/contractors/byclient` - 1 request
10. ✅ GET `/contractor-guids` - 2 requests
11. ✅ GET `/mastersub` - 12 requests
12. ✅ GET `/mastersub/{contractor_id}` - 1 request
13. ✅ GET `/apicontractors/clients/{client_id}/contractors` - 162 requests

#### **Integrations API Endpoints (7 endpoints)**
1. ✅ GET `/clients/{client_id}/contractors/{contractor_id}/documents` - 767K requests
2. ✅ GET `/contractors/{contractor_id}/contracts` - 396K requests
3. ✅ GET `/enrollments/{enrollment_id}` - 49K requests
4. ✅ POST `/clients/{client_id}/invitations` - 12K requests
5. ✅ GET `/contractors/{contractor_id}/subcontractors` - 4,915 requests
6. ✅ GET `/clients/{client_id}/contracts` - 1,529 requests
7. ✅ PUT `/contracts/{contract_id}/activations` - 48 requests

#### **Webhooks API Endpoints (1 endpoint)**
1. ✅ GET `/clients/{client_id}/webhooks` - 1,130 requests

### ENDPOINTS NOT MIGRATING (Total: ~26 endpoints, 127.9M requests, 97.2% of traffic)

All Settlements API endpoints remain in api.settlements:
- `/contractors/{contractor_id}/disbursements` - 96.2M requests
- `/settlements/{settlementId}/commissions` - 23.4M requests
- `/settlements/{settlementId}` - 4.2M requests
- All other settlement, commission, deduction, vendor deduction, and disbursement endpoints

---

## Implementation Priority for Migration

### Phase 1: High-Impact Contractors Endpoints (Week 1-2)
1. `/contractors` (2.8M requests)
2. `/contractors/{contractor_id}` (1.3M requests)
3. `/contractors/{contractor_id}/phones` (824K requests)

### Phase 2: Integrations Endpoints (Week 3-4)
1. `/clients/{client_id}/contractors/{contractor_id}/documents` (767K requests)
2. `/contractors/{contractor_id}/contracts` (396K requests)
3. `/contractors/{contractor_id}/clients` (621K requests)

### Phase 3: Webhooks & Low-Volume Contractors (Week 5-6)
1. `/clients/{client_id}/webhooks` (1,130 requests)
2. All remaining low-volume contractors endpoints (< 2K requests each)

### Phase 4: Enrollments & Misc (Week 7-8)
1. `/enrollments/{enrollment_id}` (49K requests)
2. `/clients/{client_id}/invitations` (12K requests)
3. Remaining integrations endpoints

---

## Next Steps

1. **Feasibility Analysis** - For each endpoint to migrate:
   - Map current implementation to new GraphQL schema
   - Identify data source (Party, Contract, Document, Enrollment tables)
   - Assess complexity and risks
   - Estimate development effort

2. **GraphQL Query/Mutation Design** - Design GraphQL operations needed

3. **REST Proxy Implementation** - Build REST controllers that proxy to GraphQL

4. **Testing Strategy** - Define fixture capture and validation approach

5. **Cutover Plan** - Incremental client-by-client migration
