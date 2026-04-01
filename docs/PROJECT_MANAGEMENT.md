# Project Overdrive - Agent Playbook

**Epic:** [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
**Project:** API & Webhook Migration (Contractors API → OforceMacroServices)
**Owner:** John Davenport

---

## Overview

This playbook defines how **agents** manage Project Overdrive work on the Jira board. Agents are responsible for creating tickets, moving them through states, implementing code, and keeping the board updated so humans can track progress.

**Key Principles:**

1. **All work lives on the board** - If it's not tracked, it doesn't exist
2. **One ticket per endpoint** - Each endpoint gets ONE ticket covering all phases
3. **Agents move tickets** - Agents update Jira as work progresses
4. **Keep it simple** - Use existing board configuration, don't reinvent the wheel

---

## Ticket Structure

### Epic: ENG-23834

The parent epic tracks the entire migration project. All endpoint tickets link to this epic.

### Endpoint Tickets (Stories)

**One ticket per endpoint** that covers the entire migration lifecycle:

1. Fixture capture
2. Implementation in OMS
3. Testing/QA in UAT
4. Code review and merge

**Title Format:**

```
[Contractors API] Migrate {endpoint_path} to OMS
```

**Examples:**

- `[Contractors API] Migrate /contractor-guids to OMS`
- `[Contractors API] Migrate /contractors/{id} to OMS`
- `[Contractors API] Migrate /contractors/{id}/phones to OMS`

### Infrastructure Tickets

For tooling, fixtures, and environments that aren't endpoint-specific:

**Examples:**

- `[Infrastructure] Setup UAT integration testing environment`
- `[Infrastructure] Build fixture capture tooling`
- `[Infrastructure] Deploy OMS API to UAT`

---

## Definition of Done

Every ticket must meet these criteria before moving to Done:

```markdown
## Definition of Done

- [ ] Fixtures recorded from UAT
- [ ] Tests running and passing
- [ ] Code implemented and passing tests
- [ ] Deployed to UAT
- [ ] QA passed on UAT
- [ ] Code reviewed and approved
- [ ] Merged to epic branch (see GIT_STRATEGY.md)
```

---

## Ticket Template

Use this template when creating endpoint tickets:

```markdown
## Summary

Migrate the `{endpoint_path}` endpoint from legacy Contractors API to OforceMacroServices.

## Endpoint Details

- **Path:** `{endpoint_path}`
- **Method:** GET/POST/PUT/DELETE
- **Traffic:** {percentage}% of total traffic (from ENDPOINT_ANALYSIS.md)
- **Priority:** High/Medium/Low

## Scope

This ticket covers the complete migration lifecycle:

1. Capture fixtures from UAT
2. Implement endpoint in OforceMacroServices
3. Write and pass tests using fixtures
4. Deploy to UAT and run QA
5. Code review and merge to epic branch

## Technical Notes

- **Schema Mapping:** [Link to field mapping docs]
- **Dependencies:** [Other tickets or systems]
- **Risks:** [Known concerns]

## Definition of Done

- [ ] Fixtures recorded from UAT
- [ ] Tests running and passing
- [ ] Code implemented and passing tests
- [ ] Deployed to UAT
- [ ] QA passed on UAT
- [ ] Code reviewed and approved
- [ ] Merged to epic branch
```

---

## Agent Workflow

### 1. Creating Tickets

When starting work on a new endpoint:

1. Create a Jira story using the ticket template
2. Link to ENG-23834 epic
3. Add `Overdrive` label
4. Assign to self (agent name)
5. Move to appropriate state (usually "Backlog" or "Ready for Dev")

### 2. Moving Tickets Through States

As work progresses, agents update ticket status in Jira:

```text
New Request → Backlog → Ready for Dev → In Progress → In Review → QA/Testing → Done
```

**Agent actions:**

- Start work → Move to "In Progress"
- Create PR → Move to "In Review"
- PR merged → Move to "QA/Testing"
- QA passed → Move to "Done"

### 3. Updating Tickets

Agents should comment on tickets when:

- Starting a new phase (e.g., "Capturing fixtures from UAT")
- Encountering blockers (e.g., "Waiting for UAT credentials")
- Making important decisions (e.g., "Mapping address to party_address table")
- Completing work (e.g., "All tests passing, ready for review")

### 4. Creating PRs

See GIT_STRATEGY.md for branching and merging approach.

When creating a PR:

1. Link PR to Jira ticket in description
2. Tag ticket in commit messages
3. Update Jira ticket with PR link in comments

---

## Decision Log (ADRs)

All significant technical decisions should be recorded as Architecture Decision Records (ADRs).

**Location:** `/Users/johndavenport/Documents/github/api_factory/decisions/`

**File Format:** `YYYYMMDD-decision-title.md`

**Example:** `20260311-use-party-schema-only.md`

**Template:**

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

## Work Breakdown

### Phase 1: Infrastructure Setup

Create infrastructure tickets first:

- [ ] `[Infrastructure] Setup UAT integration testing environment`
- [ ] `[Infrastructure] Build fixture capture tooling`
- [ ] `[Infrastructure] Configure CI/CD for OMS UAT deployment`

### Phase 2-4: Endpoint Migration

Create one ticket per endpoint, prioritized by traffic:

**Top Priority (High Traffic):**

1. `/contractor-guids` (28.8% of traffic)
2. `/contractors/{contractor_id}` (12.0%)
3. `/contractors/{contractor_id}/phones` (8.6%)
4. `/contractors/{contractor_id}/deposit-options` (8.2%)
5. `/contractors/{contractor_id}/addresses` (7.4%)

**See:** ENDPOINT_ANALYSIS.md for full prioritization

---

## Agent Checklist: Starting the Project

1. **Transition Epic**
   - [ ] Move ENG-23834 from "New Request" → "In Progress"

2. **Create Infrastructure Tickets**
   - [ ] UAT integration testing environment
   - [ ] Fixture capture tooling
   - [ ] OMS UAT deployment pipeline

3. **Create First 5 Endpoint Tickets**
   - [ ] `/contractor-guids`
   - [ ] `/contractors/{contractor_id}`
   - [ ] `/contractors/{contractor_id}/phones`
   - [ ] `/contractors/{contractor_id}/deposit-options`
   - [ ] `/contractors/{contractor_id}/addresses`

4. **Setup Decisions Directory**
   - [ ] Create `/decisions/` directory
   - [ ] Add `README.md` with ADR index

5. **Create Git Branches**
   - [ ] Create epic branch: `feature/eng-23834-api-migration`
   - [ ] See GIT_STRATEGY.md for details

6. **Start First Ticket**
   - [ ] Move first infrastructure ticket to "In Progress"
   - [ ] Begin work

---

## Tools & Links

- **Jira Epic:** [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
- **Git Strategy:** [GIT_STRATEGY.md](./GIT_STRATEGY.md)
- **Migration Strategy:** [../project/MIGRATION_STRATEGY.md](../project/MIGRATION_STRATEGY.md)
- **Endpoint Analysis:** [../project/ENDPOINT_ANALYSIS.md](../project/ENDPOINT_ANALYSIS.md)
- **Field Mapping:** [../project/CONTRACTORS_API_PARTY_FIELD_MAP.md](../project/CONTRACTORS_API_PARTY_FIELD_MAP.md)
- **Setup Status:** [./SETUP_STATUS.md](./SETUP_STATUS.md)

---

## Summary

**Agent Responsibilities:**

1. Create one ticket per endpoint (using template)
2. Link all tickets to ENG-23834 epic
3. Move tickets through states as work progresses
4. Comment on tickets with updates and decisions
5. Record significant decisions as ADRs in `/decisions/`
6. Follow git strategy for branching and merging
7. Ensure all Definition of Done criteria are met before marking Done

**Next Actions:**

1. Transition ENG-23834 to "In Progress"
2. Create infrastructure tickets
3. Create first 5 endpoint tickets
4. Start work on UAT environment setup

---

Last Updated: 2026-03-11
