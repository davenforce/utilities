# API Factory - Migration Hub

**JIRA**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)

## Overview

This repository serves as the central migration hub for consolidating multiple OpenForce API services into a unified API gateway architecture. The project follows a phased Record → Build → Verify approach to ensure safe, test-driven migration without breaking production.

## Migration Strategy

**Updated:** 2026-03-09 - UAT Integration Testing Approach

### Phase 1: UAT Fixture Capture
- Record HTTP request/response pairs from UAT Contractors API
- Use C# console tool (FixtureRecorder) to call UAT and save JSON fixtures
- Target client: **Yzer 3PL LLC** (2,381 contractors, 74% of migrated data)
- Start with `/contractors/{id}/phones` endpoint (no ICM blocker)

### Phase 2: TDD with xUnit [Theory] + [MemberData]
- Fixture-driven integration tests using recorded JSON
- xUnit parameterized tests load fixtures dynamically
- Test loop: Fixture → Test (FAILS) → Implement → Test (PASSES)
- Pattern matches OforceMacroServices test conventions

### Phase 3: Shadow Testing in UAT
- Run tests against both old UAT API and new API Factory
- Compare responses for parity
- Mismatches generate new failing tests → back to Phase 2

### Phase 4: Production Cutover
- Deploy API Factory with feature flags
- Gradual rollout: 10% → 50% → 100%
- Keep old APIs running 30-60 days as safety net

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
├── README.md                     # This file
├── ApiFactory.sln                # .NET solution file
│
├── project/                      # 📋 Migration planning & analysis
│   ├── strategy/                 # High-level migration approach
│   ├── planning/                 # Implementation plans & timelines
│   ├── analysis/                 # Endpoint & schema analysis
│   ├── knowledge/                # Reference docs & setup guides
│   ├── presentations/            # Stakeholder slide decks
│   ├── resources/                # Raw data & analytics
│   └── specs/                    # OpenAPI specifications
│
├── docs/                         # 📚 Development documentation
│   ├── LOCAL_DEVELOPMENT.md      # Local dev setup
│   └── SETUP_STATUS.md           # Current setup status
│
├── src/                          # 💻 Source code
│   └── ApiFactory.Tests.Shared/  # Shared test utilities
│
├── tests/                        # 🧪 Test suites
│   └── ApiFactory.Integration.Tests/
│
├── tools/                        # 🔧 Development tools
│   └── FixtureRecorder/          # UAT fixture recording tool
│
├── fixtures/                     # 📸 Recorded test fixtures
│   └── recorded/                 # Organized by client/endpoint
│
├── scripts/                      # 🤖 Automation scripts
│   ├── record-from-local-uat.sh
│   ├── extract-swagger-specs.sh
│   └── setup-databases.sh
│
└── archive/                      # 🗄️ Session artifacts & old docs
```

**Quick Navigation:**
- 📋 **Project Planning:** [project/README.md](./project/README.md)
- 📚 **Dev Setup:** [docs/README.md](./docs/README.md)
- 🧪 **Testing:** [tests/](./tests/)
- 🔧 **Tools:** [tools/](./tools/)
- 🤖 **Scripts:** [scripts/README.md](./scripts/README.md)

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
3. **Review migration strategy:** [project/strategy/MIGRATION_STRATEGY.md](./project/strategy/MIGRATION_STRATEGY.md)
4. **Check current status:** [project/STATUS.md](./project/STATUS.md)
5. **Setup development environment:** [docs/LOCAL_DEVELOPMENT.md](./docs/LOCAL_DEVELOPMENT.md)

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
