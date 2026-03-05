# API Factory Migration Endpoint List

**Generated:** 2026-03-05
**Source:** Production API usage data

## Summary

- **Total Requests Analyzed:** 131,524,135
- **Unique Endpoints:** 48
- **Active Clients:** 15

### Top Clients by Request Volume

- **LiveOps**: 97,015,615 requests (73.8%)
- **RXO-XPO Last Mile**: 27,653,710 requests (21.0%)
- **Zayzoon**: 3,641,378 requests (2.8%)
- **Diakon Logistics**: 1,481,620 requests (1.1%)
- **LaserShip**: 1,057,166 requests (0.8%)
- **Delivery and Distribution Solutions, LLC**: 355,721 requests (0.3%)
- **Ryder Last Mile Inc**: 251,396 requests (0.2%)
- **AIT Home Delivery, LLC**: 29,980 requests (0.0%)
- **Survey.com**: 19,059 requests (0.0%)
- **OnWay Transport LLC**: 13,518 requests (0.0%)

## Priority Tiers

### Tier 1: Critical - Very High Volume (1M+ requests)
**MUST MIGRATE** - These endpoints handle the bulk of production traffic.

#### 1. `/contractors/{contractor_id}/disbursements`
- **Total Requests:** 96,198,770
- **% of Total Traffic:** 73.1%
- **Unique Clients:** 3
- **HTTP Methods:**
  - `GET`: 96,198,770 requests
- **Client Usage:**
  - LiveOps: 95,743,089 requests (99.5%)
  - Zayzoon: 455,679 requests (0.5%)
  - testing 123: 2 requests (0.0%)

#### 2. `/settlements/{settlementId}/commissions`
- **Total Requests:** 23,437,617
- **% of Total Traffic:** 17.8%
- **Unique Clients:** 4
- **HTTP Methods:**
  - `POST`: 18,091,770 requests
  - `GET`: 5,345,847 requests
- **Client Usage:**
  - RXO-XPO Last Mile: 23,072,672 requests (98.4%)
  - Delivery and Distribution Solutions, LLC: 341,072 requests (1.5%)
  - Ryder Last Mile Inc: 23,868 requests (0.1%)
  - testing 123: 5 requests (0.0%)

#### 3. `/settlements/{settlementId}`
- **Total Requests:** 4,225,352
- **% of Total Traffic:** 3.2%
- **Unique Clients:** 6
- **HTTP Methods:**
  - `GET`: 4,153,514 requests
  - `PUT`: 71,773 requests
  - `DELETE`: 65 requests
- **Client Usage:**
  - RXO-XPO Last Mile: 4,192,894 requests (99.2%)
  - Ryder Last Mile Inc: 17,281 requests (0.4%)
  - Survey.com: 11,042 requests (0.3%)
  - Delivery and Distribution Solutions, LLC: 4,122 requests (0.1%)
  - Zayzoon: 9 requests (0.0%)
  - testing 123: 4 requests (0.0%)

#### 4. `/contractors`
- **Total Requests:** 2,755,395
- **% of Total Traffic:** 2.1%
- **Unique Clients:** 12
- **HTTP Methods:**
  - `GET`: 2,755,395 requests
- **Client Usage:**
  - Zayzoon: 1,498,885 requests (54.4%)
  - LiveOps: 1,089,107 requests (39.5%)
  - RXO-XPO Last Mile: 122,146 requests (4.4%)
  - LaserShip: 29,427 requests (1.1%)
  - Diakon Logistics: 10,668 requests (0.4%)
  - Delivery and Distribution Solutions, LLC: 4,107 requests (0.1%)
  - OnWay Transport LLC: 309 requests (0.0%)
  - Survey.com: 260 requests (0.0%)
  - AIT Home Delivery, LLC: 182 requests (0.0%)
  - Go Configured: 182 requests (0.0%)
  - NFI Interactive Logistics LLC: 121 requests (0.0%)
  - testing 123: 1 requests (0.0%)

#### 5. `/contractors/{contractor_id}`
- **Total Requests:** 1,299,370
- **% of Total Traffic:** 1.0%
- **Unique Clients:** 6
- **HTTP Methods:**
  - `GET`: 1,299,370 requests
- **Client Usage:**
  - Zayzoon: 620,709 requests (47.8%)
  - LaserShip: 506,419 requests (39.0%)
  - LiveOps: 172,239 requests (13.3%)
  - OnWay Transport LLC: 1 requests (0.0%)
  - American Expediting: 1 requests (0.0%)
  - testing 123: 1 requests (0.0%)

### Tier 2: High Priority - High Volume (100K-999K requests)
**SHOULD MIGRATE** - Significant production usage.

#### 1. `/contractors/{contractor_id}/phones`
- **Total Requests:** 823,954
- **Unique Clients:** 5
- **Methods:** `GET`: 823,954
- **Primary Clients:** Diakon Logistics (732,803), LaserShip (78,506), OnWay Transport LLC (12,609)

#### 2. `/clients/{client_id}/contractors/{contractor_id}/documents`
- **Total Requests:** 767,399
- **Unique Clients:** 4
- **Methods:** `GET`: 767,399
- **Primary Clients:** Diakon Logistics (738,149), AIT Home Delivery, LLC (28,475), Go Configured (773)

#### 3. `/contractors/{contractor_id}/clients`
- **Total Requests:** 621,455
- **Unique Clients:** 1
- **Methods:** `GET`: 621,455
- **Primary Clients:** Zayzoon (621,455)

#### 4. `/contractors/{contractor_id}/deductions`
- **Total Requests:** 490,749
- **Unique Clients:** 3
- **Methods:** `GET`: 403,674, `POST`: 87,075
- **Primary Clients:** Zayzoon (316,838), RXO-XPO Last Mile (173,909), testing 123 (2)

#### 5. `/contractors/{contractor_id}/contracts`
- **Total Requests:** 395,518
- **Unique Clients:** 3
- **Methods:** `GET`: 395,518
- **Primary Clients:** LaserShip (388,040), Ryder Last Mile Inc (4,967), American Expediting (2,511)

#### 6. `/settlements/{settlementId}/commissions/batch`
- **Total Requests:** 141,284
- **Unique Clients:** 2
- **Methods:** `POST`: 141,284
- **Primary Clients:** Ryder Last Mile Inc (137,583), Survey.com (3,701)

#### 7. `/contractors/{contractor_id}/vendordeductions`
- **Total Requests:** 115,711
- **Unique Clients:** 2
- **Methods:** `GET`: 102,901, `POST`: 12,810
- **Primary Clients:** Zayzoon (115,709), testing 123 (2)

### Tier 3: Medium Priority - Moderate Volume (10K-99K requests)
Migrate based on client needs.

| Endpoint | Requests | Clients | Primary Client |
|----------|----------|---------|----------------|
| `/settlements` | 72,066 | 4 | RXO-XPO Last Mile |
| `/enrollments/{enrollment_id}` | 48,763 | 3 | LaserShip |
| `/settlements/{settlementId}/deductions/batch` | 26,049 | 1 | Ryder Last Mile Inc |
| `/settlements/{settlementId}/deductions` | 23,926 | 3 | Ryder Last Mile Inc |
| `/contractor-deduction-types` | 18,084 | 2 | RXO-XPO Last Mile |
| `/reconciliations` | 13,219 | 3 | RXO-XPO Last Mile |
| `/contractors/{contractor_id}/vendordeductions/{id}` | 12,096 | 2 | Zayzoon |
| `/clients/{client_id}/invitations` | 11,986 | 3 | LiveOps |

### Tier 4: Low Priority - Light Usage (<10K requests)
Consider deprecating or migrating on-demand only.

| Endpoint | Requests | Clients |
|----------|----------|---------|
| `/contractors/{contractor_id}/deductions/{contractor_deduction_id}` | 6,223 | 2 |
| `/settlements/{settlementId}/commissions/{commissionId}` | 5,260 | 2 |
| `/contractors/{contractor_id}/subcontractors` | 4,915 | 1 |
| `/commission-types` | 3,298 | 3 |
| `/deduction-types` | 2,157 | 2 |
| `/contractors/search` | 1,772 | 4 |
| `/clients/{client_id}/contracts` | 1,529 | 2 |
| `/apicontractors/clients/{client_id}/contractors` | 162 | 1 |
| `/mastersub` | 12 | 3 |
| `/clients/{client_id}/contractors` | 9 | 2 |
| `/contractors/{contractor_id}/ic_ids` | 5 | 2 |
| `/accounts/{account_id}/subcontractors` | 2 | 1 |
| `/settlements/{settlementId}/batchcommissions` | 2 | 1 |
| `/clients/{client_id}/commission-line-items` | 2 | 1 |
| `/deduction-types/{deductionTypeId}` | 2 | 1 |
| `/settlements/config/{name}` | 2 | 1 |
| `/contractor-guids` | 2 | 1 |
| `/contractors/{contractor_id}/deposit-options` | 2 | 1 |
| `/settlements/{settlementId}/batchdeductions` | 2 | 1 |
| `/commission-types/{commissionTypeId}` | 2 | 1 |
| `/contractors/{contractor_id}/reserves` | 2 | 1 |
| `/contractors/{contractor_id}/legacysettlements/summary` | 2 | 1 |
| `/clients/{client_id}/expense-line-items` | 2 | 1 |
| `/contractors/{contractor_id}/legacysettlements/{disbursementId}` | 2 | 1 |
| `/mastersub/{contractor_id}` | 1 | 1 |
| `/clients/{client_id}` | 1 | 1 |
| `/contractors/byclient` | 1 | 1 |
| `/contractors/{contractor_id}/rollup_ids` | 1 | 1 |

## Migration Checklist

### Phase 1: Critical (Tier 1)
- [ ] `/contractors/{contractor_id}/disbursements` - 96,198,770 requests
- [ ] `/settlements/{settlementId}/commissions` - 23,437,617 requests
- [ ] `/settlements/{settlementId}` - 4,225,352 requests
- [ ] `/contractors` - 2,755,395 requests
- [ ] `/contractors/{contractor_id}` - 1,299,370 requests

### Phase 2: High Priority (Tier 2)
- [ ] `/contractors/{contractor_id}/phones` - 823,954 requests
- [ ] `/clients/{client_id}/contractors/{contractor_id}/documents` - 767,399 requests
- [ ] `/contractors/{contractor_id}/clients` - 621,455 requests
- [ ] `/contractors/{contractor_id}/deductions` - 490,749 requests
- [ ] `/contractors/{contractor_id}/contracts` - 395,518 requests
- [ ] `/settlements/{settlementId}/commissions/batch` - 141,284 requests
- [ ] `/contractors/{contractor_id}/vendordeductions` - 115,711 requests

### Phase 3: Medium Priority (Tier 3)
- [ ] Review and prioritize 8 endpoints

### Phase 4: Low Priority (Tier 4)
- [ ] Evaluate for deprecation vs migration: 28 endpoints