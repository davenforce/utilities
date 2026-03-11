# Migration Analysis

Technical analysis, feasibility studies, and schema mapping.

## Structure

### 📂 [endpoints/](./endpoints/)
Endpoint analysis and feasibility studies:
- Production traffic analysis
- Endpoint categorization
- Detailed feasibility studies for high-traffic endpoints
- Implementation complexity estimates

### 📂 [schema/](./schema/)
Schema mapping and data model analysis:
- Field mappings between legacy APIs and Party schema
- JSONB attribute structure
- Data migration requirements
- Schema findings and recommendations

---

## Key Insights

### Traffic Analysis
- **Total production traffic:** 131.5M requests/month
- **Migration scope:** 3.6M requests/month (2.7% of traffic)
- **Top 5 endpoints:** 79% of migration traffic
  1. `/contractors` - 1.15M req/month
  2. `/contractors/{id}` - 904K req/month
  3. `/contractors/{id}/phones` - 824K req/month
  4. `/clients/{id}/contractors/{id}/documents` - 767K req/month
  5. `/contractors/{id}/clients` - 621K req/month

### Schema Migration Status
- ✅ **Migrated:** Core party data, contacts, addresses, contracts
- ❌ **Blocked:** Professional credentials (DOT, FMCSA, full license numbers)
- 🎯 **Target client:** Yzer 3PL LLC (2,381 contractors, 74% of migrated data)

---

## Navigation

- **Parent:** [project/README.md](../README.md)
- **Related Strategy:** [../strategy/](../strategy/)
- **Related Planning:** [../planning/](../planning/)
