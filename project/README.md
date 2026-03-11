# API Factory Migration Project

**JIRA Epic:** [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)

## Quick Navigation

### 📋 Current Status & Tracking
- **[STATUS.md](./STATUS.md)** - Current migration status, migrated clients & data analysis
- **[EPIC_ENG-23834_SUBTASKS.md](./EPIC_ENG-23834_SUBTASKS.md)** - JIRA subtask tracking

### 🎯 Strategy Documents
See **[strategy/](./strategy/)** for high-level migration approach:
- Migration strategy (UAT fixture capture → TDD → Shadow testing → Cutover)
- Scope definition (what's in/out)
- Migration approach & architectural decisions
- Open decisions needing resolution

### 📅 Planning Documents
See **[planning/](./planning/)** for implementation plans:
- Overall migration plan with phases
- UAT fixture recording plan
- Timeline and resource estimates

### 🔍 Analysis Work
See **[analysis/](./analysis/)** for detailed technical analysis:
- **[analysis/endpoints/](./analysis/endpoints/)** - Endpoint analysis & feasibility studies
- **[analysis/schema/](./analysis/schema/)** - Schema mapping & field analysis

### 📊 Presentations
See **[presentations/](./presentations/)** for slide decks:
- Operations overview
- Technical architecture overview

### 📚 Reference Materials
- **[knowledge/](./knowledge/)** - Setup guides, API documentation, infrastructure status
- **[resources/](./resources/)** - CSV data, usage analytics, PowerBI reports
- **[specs/](./specs/)** - OpenAPI specifications
- **[meetings/](./meetings/)** - Meeting transcripts & notes

---

## Migration Overview

### Approach
**UAT Integration Testing → TDD Migration → Shadow Validation → Incremental Cutover**

REST API proxy that calls OforceMacroServices GraphQL to maintain backward compatibility while migrating to unified Party schema.

### Scope
- **In Scope:** Contractors API (13 endpoints, 3.6M req/month)
- **Out of Scope:** Settlements API (remains separate per requirements)

### Current Phase
**Phase 1:** Foundation & UAT fixture capture

### Critical Blockers
1. 🔴 **ICM data migration** - Professional credentials (DOT, FMCSA, licenses) not yet migrated
2. 🟡 **Authorization mapping** - OAuth client ID → OMS client scoping
3. 🟡 **Phone extension handling** - Architecture decision needed

---

## Quick Start for New Agents

1. **Understand the strategy:** Read [strategy/MIGRATION_STRATEGY.md](./strategy/MIGRATION_STRATEGY.md)
2. **Check current status:** Read [STATUS.md](./STATUS.md)
3. **Review data model:** Read [analysis/schema/PARTY_SCHEMA_FINDINGS.md](./analysis/schema/PARTY_SCHEMA_FINDINGS.md)
4. **See endpoint analysis:** Browse [analysis/endpoints/feasibility/](./analysis/endpoints/feasibility/)
5. **Check knowledge base:** Review [knowledge/README.md](./knowledge/README.md)

---

## Key Files

| File | Purpose |
|------|---------|
| `STATUS.md` | Current migration status with data analysis |
| `strategy/MIGRATION_STRATEGY.md` | **Primary strategy document** - start here |
| `analysis/endpoints/MIGRATION_ENDPOINTS.md` | Production traffic analysis |
| `analysis/schema/CONTRACTORS_API_FIELD_MAPPING.md` | Field mapping reference |
| `knowledge/api/contractors_api_endpoints.md` | API endpoint documentation |

---

## Document Organization Principles

- **Strategy** = High-level approach and decisions
- **Planning** = Implementation timelines and resource allocation
- **Analysis** = Technical research and feasibility studies
- **Knowledge** = Reference documentation and guides
- **Resources** = Raw data and analytics
- **Specs** = API specifications

---

Last Updated: 2026-03-11
