# Migration Planning Documents

Implementation plans, timelines, and resource allocation.

## Documents

### 📅 [MIGRATION_PLAN.md](./MIGRATION_PLAN.md)
Overall migration plan with phases, timelines, and deliverables.

### 📅 [UAT_FIXTURE_RECORDING_PLAN.md](./UAT_FIXTURE_RECORDING_PLAN.md)
Detailed plan for capturing fixtures from UAT:
- UAT environment setup
- Fixture capture tooling
- Prioritization strategy
- Sample test scenarios

---

## Timeline Overview

| Phase | Duration | Description |
|-------|----------|-------------|
| **Phase 0** | 2-4 weeks | Resolve critical blockers (ICM migration) |
| **Phase 1** | 2 weeks | Foundation & UAT fixture capture |
| **Phase 2** | 2 weeks | Pilot: `/phones` endpoint |
| **Phase 3** | 6 weeks | Core contractor endpoints |
| **Phase 4** | 4 weeks | Remaining contractors endpoints |
| **Phase 5** | 4 weeks | Integrations & webhooks endpoints |
| **Phase 6** | 2 weeks | Final validation & deprecation |

**Total:** ~20 weeks (5 months) after blockers resolved

---

## Resource Requirements

- **Backend Developers:** 2 FTE
- **Data Engineers:** 1 FTE
- **QA Engineers:** 1 FTE
- **DevOps:** 0.5 FTE
- **Tech Lead:** 0.25 FTE

---

## Navigation

- **Parent:** [project/README.md](../README.md)
- **Related Strategy:** [../strategy/](../strategy/)
- **Related Analysis:** [../analysis/](../analysis/)
