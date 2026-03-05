# API Factory Migration Endpoint List

**Generated:** 2026-03-05
**Analysis Period:** Feb 4 - Mar 4, 2026 (30 days)

## Summary

- **Total Unique Endpoints:** 37
- **Active Client IDs:** 10
- **Total API Calls (30 days):** 478,474

## Priority Tiers

### Tier 1: Critical - High Volume (10,000+ calls/month)
These endpoints are heavily used and must be migrated.

#### 1. `/contractor-guids`
- **Total Calls:** 138,008
- **Unique Clients:** 1
- **Client Breakdown:**
  - Unknown (`76eoun5sgc9oja997hiag15fu4`): 138,008 calls

#### 2. `/settlements/{settlementId}`
- **Total Calls:** 102,599
- **Unique Clients:** 3
- **Client Breakdown:**
  - Unknown (`67ubptks9h1nk03i29pv5tit4s`): 102,224 calls
  - Unknown (`-`): 371 calls
  - Unknown (`31qucp2udviesdvq48j0sq52vp`): 4 calls

#### 3. `/contractors/{contractor_id}`
- **Total Calls:** 57,428
- **Unique Clients:** 1
- **Client Breakdown:**
  - Unknown (`76eoun5sgc9oja997hiag15fu4`): 57,428 calls

#### 4. `/contractors/{contractor_id}/phones`
- **Total Calls:** 41,017
- **Unique Clients:** 2
- **Client Breakdown:**
  - Unknown (`76eoun5sgc9oja997hiag15fu4`): 41,011 calls
  - Unknown (`6qtdubegto18n2ai6qrusg7pe4`): 6 calls

#### 5. `/contractors/{contractor_id}/deposit-options`
- **Total Calls:** 39,113
- **Unique Clients:** 1
- **Client Breakdown:**
  - Unknown (`76eoun5sgc9oja997hiag15fu4`): 39,113 calls

#### 6. `/clients/{client_id}/contractors/{contractor_id}/documents`
- **Total Calls:** 31,478
- **Unique Clients:** 3
- **Client Breakdown:**
  - Unknown (`6lau8sial1sfp82u372shotnee`): 19,206 calls
  - Unknown (`8k3sgmhjvf98bekhun81po6o7`): 6,269 calls
  - Unknown (`7ugqcatcee8r0333lh46icbfgv`): 6,003 calls

#### 7. `/contractors/{contractor_id}/deductions`
- **Total Calls:** 26,540
- **Unique Clients:** 1
- **Client Breakdown:**
  - Unknown (`67ubptks9h1nk03i29pv5tit4s`): 26,540 calls

#### 8. `/contractors`
- **Total Calls:** 16,206
- **Unique Clients:** 6
- **Client Breakdown:**
  - Unknown (`67ubptks9h1nk03i29pv5tit4s`): 15,793 calls
  - Unknown (`6qtdubegto18n2ai6qrusg7pe4`): 225 calls
  - Unknown (`-`): 127 calls
  - Unknown (`3g2auoq5th3l0rhvibglt8ao6n`): 29 calls
  - Unknown (`7ugqcatcee8r0333lh46icbfgv`): 23 calls
  - Unknown (`31qucp2udviesdvq48j0sq52vp`): 9 calls

### Tier 2: Important - Medium Volume (1,000-9,999 calls/month)
These endpoints have significant usage and should be migrated.

#### 1. `/reconciliations`
- **Total Calls:** 7,021
- **Unique Clients:** 2
- **Primary Clients:** Unknown, Unknown

#### 2. `/enrollments/master_contracts`
- **Total Calls:** 5,559
- **Unique Clients:** 1
- **Primary Clients:** Unknown

#### 3. `/clients/{client_id}/negotiable-enrollments`
- **Total Calls:** 3,675
- **Unique Clients:** 2
- **Primary Clients:** Unknown, Unknown

#### 4. `/accounts`
- **Total Calls:** 3,280
- **Unique Clients:** 1
- **Primary Clients:** Unknown

#### 5. `/clients/{client_id}/webhooks`
- **Total Calls:** 1,130
- **Unique Clients:** 2
- **Primary Clients:** Unknown, Unknown

#### 6. `/settlements/{settlementId}/commissions`
- **Total Calls:** 1,051
- **Unique Clients:** 1
- **Primary Clients:** Unknown

### Tier 3: Low Priority - Light Usage (<1,000 calls/month)
Consider deprecating or migrating on-demand.

| Endpoint | Total Calls | Clients |
|----------|-------------|---------|
| `/contractor-deduction-types` | 738 | 1 |
| `/deduction-types` | 441 | 1 |
| `/commission-types` | 388 | 2 |
| `/accounts/{account_id}/contracts` | 362 | 1 |
| `/clients/{client_id}/enrollments/videos` | 358 | 1 |
| `/enrollments/{enrollment_id}/videos` | 351 | 2 |
| `/settlements` | 308 | 2 |
| `/workflows/packages/{package_id}/contracts/count` | 280 | 2 |
| `/contractors/00000000-0000-0000-0000-000000000000/optimus_token` | 180 | 1 |
| `/accounts/{account_id}/profile` | 159 | 1 |
| `/settlements/` | 148 | 1 |
| `/contractor-guids/b0c16daa-a6e5-42b0-5ecf-08d5c279b387` | 137 | 1 |
| `/contractors/{contractor_id}/legacysettlements/summary` | 126 | 1 |
| `/enrollments/get_master_enrollment_packages` | 118 | 1 |
| `/verifications/vin/{vin}` | 69 | 1 |
| `/clients/{client_id}/contractors` | 50 | 2 |
| `/contracts/{contract_id}/activations` | 48 | 1 |
| `/integrations/systems` | 35 | 1 |
| `/enrollments` | 34 | 1 |
| `/accounts/{account_id}/subcontractors` | 19 | 1 |
| `/contractors/{contractor_id}/deductions/{contractor_deduction_id}` | 15 | 1 |
| `/clients/{client_id}/invitations` | 3 | 1 |
| `/mastersub` | 2 | 1 |

## Migration Checklist

### Phase 1: Critical Endpoints (Tier 1)
- [ ] /contractor-guids (138,008 calls)
- [ ] /settlements/{settlementId} (102,599 calls)
- [ ] /contractors/{contractor_id} (57,428 calls)
- [ ] /contractors/{contractor_id}/phones (41,017 calls)
- [ ] /contractors/{contractor_id}/deposit-options (39,113 calls)
- [ ] /clients/{client_id}/contractors/{contractor_id}/documents (31,478 calls)
- [ ] /contractors/{contractor_id}/deductions (26,540 calls)
- [ ] /contractors (16,206 calls)

### Phase 2: Important Endpoints (Tier 2)
- [ ] /reconciliations (7,021 calls)
- [ ] /enrollments/master_contracts (5,559 calls)
- [ ] /clients/{client_id}/negotiable-enrollments (3,675 calls)
- [ ] /accounts (3,280 calls)
- [ ] /clients/{client_id}/webhooks (1,130 calls)
- [ ] /settlements/{settlementId}/commissions (1,051 calls)

### Phase 3: Low Priority (Tier 3)
- [ ] Review and decide: migrate vs deprecate (23 endpoints)