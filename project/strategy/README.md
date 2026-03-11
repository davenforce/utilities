# Migration Strategy Documents

High-level migration approach and architectural decisions.

## Documents

### 📘 [MIGRATION_STRATEGY.md](./MIGRATION_STRATEGY.md) ⭐ START HERE
**The canonical strategy document.** Comprehensive migration strategy with:
- UAT fixture capture approach
- TDD with fixture-driven tests
- Shadow testing methodology
- Phased rollout plan
- Critical blockers and risk mitigation

**Last Updated:** 2026-03-09

### 📄 [MIGRATION_SCOPE.md](./MIGRATION_SCOPE.md)
Defines what's in scope and out of scope:
- Contractors API: ✅ In scope (13 endpoints)
- Settlements API: ❌ Out of scope (per requirements)
- Success criteria for each phase
- Client impact assessment

### 📄 [MIGRATION_APPROACH.md](./MIGRATION_APPROACH.md)
Key architectural decisions and trade-offs:
- REST proxy → GraphQL architecture
- Feature flag strategy
- Fallback mechanisms
- Authorization approach

### 📄 [MIGRATION_DECISIONS_NEEDED.md](./MIGRATION_DECISIONS_NEEDED.md)
Open questions requiring stakeholder input:
- Phone extension storage strategy
- Authorization mapping approach
- ICM migration timeline dependencies

---

## Key Decisions

| Decision | Status | Details |
|----------|--------|---------|
| **Testing Approach** | ✅ Decided | UAT fixture capture (cannot proxy production) |
| **Architecture** | ✅ Decided | REST proxy → GraphQL → unified Party schema |
| **Pilot Endpoint** | ✅ Decided | `/contractors/{id}/phones` (no ICM blocker) |
| **Phone Extensions** | 🟡 Pending | Option 1 (concatenate) vs Option 3 (JSONB) |
| **Authorization** | 🟡 Pending | OAuth client → OMS client mapping |
| **ICM Migration** | 🔴 Blocker | Needs Data Engineering (2-4 weeks) |

---

## Navigation

- **Parent:** [project/README.md](../README.md)
- **Related Planning:** [../planning/](../planning/)
- **Related Analysis:** [../analysis/](../analysis/)
