# API Factory - Migration Hub

**JIRA**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)

## Overview

This repository serves as the central migration hub for consolidating multiple OpenForce API services into a unified API gateway architecture. The project follows a phased Record → Build → Verify approach to ensure safe, test-driven migration without breaking production.

## Migration Strategy

### Phase 1: Proxy Recording
- Install transparent proxy in front of existing endpoints
- Capture HTTP layer (request/response pairs)
- Record outbound calls (downstream services, S3, DB queries)
- Build parameterized fixture library from real traffic

### Phase 2: TDD Test Suite
- Fixture-driven controller tests
- Dual-mode: run against old OR new implementation
- Fast unit-level tests (not integration tests)
- TDD loop: Fixture → Test (FAILS) → Fix → Test (PASSES) → Canary

### Phase 3: Canary Comparison
- Real requests served by old endpoint (production)
- New endpoint runs in parallel (shadow mode)
- Proxy diffs responses
- Mismatches generate new failing tests → back to Phase 2

### Phase 4: Promote
- Flip individual clients to new API
- Incremental cutover per endpoint/client
- Reversible (old path stays hot until clean)

## Source Repositories

- **api.contractors** (`../api.contractors/`) - C# .NET Contractors API
- **api.settlements** (`../api.settlements/`) - C# .NET Settlements API
- **webhooks** (`../webhooks/`) - Elixir webhooks service
- **integrations** (`../integrations/`) - Elixir integrations service
- **oforce** (`../oforce/`) - Main monorepo
- **OforceMacroServices** (`../OforceMacroServices/`) - Macro services

## Project Structure

```
api_factory/
├── project/
│   ├── init_ops_slides.md        # Migration strategy slides
│   ├── init_tech_slides.md       # Technical approach slides
│   └── resources/
│       ├── powerbi_reports.csv              # PowerBI report usage data
│       ├── cognitoclientref.csv             # Client API keys & contacts
│       ├── log-count-by-cognitoclientid-*.csv  # Usage analytics
│       └── x-api-key-by-url-path-*.csv      # Endpoint usage timeseries
├── fixtures/                     # [TBD] Recorded traffic fixtures
├── tests/                        # [TBD] Controller test suite
├── proxy/                        # [TBD] Recording/comparison proxy
└── docs/                         # [TBD] Migration documentation
```

## Client Analysis

Based on `cognitoclientref.csv`, we're migrating APIs for:
- Diakon Logistics
- NFI Interactive Logistics
- Mosaic
- Zayzoon
- Ryder Last Mile Inc
- Survey.com (Trax)
- Delivery and Distribution Solutions
- RXO-XPO Last Mile
- Courier Marketplace
- LaserShip
- Retail Direct - PDP

Plus internal clients: crowdstrike-pentest-user, ICM, Internal API Client

## Key Endpoints (from log analysis)

See `project/resources/log-count-by-cognitoclientid-http-url-details-path (1).csv` for full breakdown.

## PowerBI Reports

923 PowerBI reports are integrated with these APIs (see `powerbi_reports.csv`). Migration must maintain compatibility with all embedded reports.

## Development Setup

### Prerequisites
- .NET Core 3.1+ SDK
- Elixir 1.12+
- Docker & Docker Compose
- Access to UAT databases
- VPN access to `uat-e1-db-1.cmsprod.local`

### Quick Start

1. Clone this repository
2. Source repos are expected at `../api.contractors`, `../api.settlements`, etc.
3. Review migration slides in `project/init_tech_slides.md`
4. Check client/endpoint usage data in `project/resources/`

## JIRA Integration

- **Project**: ENG
- **Epic**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
- Sub-tickets will be created for each endpoint migration

## Next Steps

- [ ] Set up recording proxy infrastructure
- [ ] Identify highest-traffic endpoints for Phase 1
- [ ] Create fixture capture mechanism
- [ ] Build TDD test harness
- [ ] Design canary comparison framework
- [ ] Plan incremental client cutover strategy

## References

- [Contractors API Technical Documentation](../api.contractors/contractors-endpoint-technical-documentation.md)
- [Contractors API Search Documentation](../api.contractors/contractors-search-endpoint-documentation.md)
- [Settlements API Investigation](../api.settlements/SETTLEMENT_API_403_INVESTIGATION.md)
