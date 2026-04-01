# Architecture Decision Records (ADRs)

This directory contains Architecture Decision Records for Project Overdrive (ENG-23834).

## What are ADRs?

ADRs document significant technical decisions made during the project. They provide context for why decisions were made and what alternatives were considered.

## Index

### 2026-03-11

- **[20260311-trunk-based-development.md](./20260311-trunk-based-development.md)** - Use trunk-based development (not epic branch strategy)
- **[20260311-use-party-schema-only.md](./20260311-use-party-schema-only.md)** - Use PARTY schema exclusively (no legacy queries)
- **[20260311-uat-fixture-capture-strategy.md](./20260311-uat-fixture-capture-strategy.md)** - UAT integration testing instead of proxy recording
- **[20260311-contractors-only-scope.md](./20260311-contractors-only-scope.md)** - Contractors API only, Settlements out of scope

## Creating a New ADR

1. Copy the template from PROJECT_MANAGEMENT.md
2. Name the file: `YYYYMMDD-decision-title.md`
3. Fill in all sections
4. Add entry to this index
5. Commit and link in relevant Jira tickets

## Template

```markdown
# [Short Title]

**Date:** YYYY-MM-DD
**Status:** Accepted | Rejected | Superseded
**Decider:** [Who made the decision]

## Context
[What is the issue we're facing?]

## Decision
[What did we decide?]

## Rationale
[Why did we decide this?]

## Consequences
[What are the implications? Trade-offs?]

## Alternatives Considered
[What other options did we explore?]
```

---

Last Updated: 2026-03-11
