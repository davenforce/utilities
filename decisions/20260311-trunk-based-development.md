# Use Trunk-Based Development (Not Epic Branch)

**Date:** 2026-03-11
**Status:** Accepted
**Decider:** John Davenport

## Context

Project Overdrive involves migrating Contractors API endpoints to OforceMacroServices over several months. We needed to decide on a git branching strategy.

The OforceMacroServices repository has active development from multiple teams on the `main` branch. We initially considered a git-flow style approach with a long-lived epic branch (`ENG-23834`) that would integrate all endpoint work before merging to main.

**Two options:**
1. **Epic Branch Strategy:** Long-lived `ENG-23834` branch, all endpoint branches merge to epic, final merge to main when complete
2. **Trunk-Based Development:** Short-lived branches (<1 day), all work merges directly to main, use feature flags for incomplete work

## Decision

**We will use trunk-based development. All work merges directly to `main` via short-lived branches (<1 day).**

Git workflow:
- Create ticket branch from main: `git checkout -b ENG-XXXXX`
- Commit frequently, merge to main same day
- Use feature flags to hide incomplete endpoints
- Delete branch after merge
- No long-lived integration branches

## Rationale

**1. Active Development Conflict**
- Main branch has active commits from other teams daily
- Long-lived epic branch would diverge significantly
- Merging epic branch after weeks/months = "integration hell"
- Conflicts caught late are expensive to resolve

**2. Continuous Integration (Literal Meaning)**
- Trunk-based = integrate continuously, not "continuous conflict resolution"
- Conflicts caught immediately (same day), not weeks later
- Integration issues surface early when context is fresh

**3. Main Stays Deployable**
- Other teams depend on stable main branch
- Epic branch strategy blocks main for months
- Trunk-based keeps main releasable for everyone

**4. Forces Better Practices**
- Small, shippable increments (can't sit on branch for days)
- Feature flags enforce decoupling (deploy code ≠ enable feature)
- Frequent PRs = faster feedback

## Consequences

### Positive
- ✅ No merge conflicts from divergent branches
- ✅ Integration happens continuously
- ✅ Main stays deployable for other teams
- ✅ Faster feedback on integration issues
- ✅ Smaller, more reviewable PRs

### Negative
- ❌ Requires discipline (merge daily, use flags)
- ❌ PRs must be reviewed quickly (same day)
- ❌ Tests must be comprehensive (main = production)
- ❌ Feature flags add complexity

### Mitigations
- **Daily merge discipline:** Agents trained to merge same day
- **Feature flags:** Simple config-based flags, not complex framework
- **Small PRs:** Break work into shippable increments (<400 lines)
- **Fast reviews:** Agents review each other's PRs promptly

## Alternatives Considered

### 1. Epic Branch Strategy (Git-Flow Style)

Create long-lived `ENG-23834` branch, all endpoint branches merge there, final merge to main when project complete.

**Rejected because:**
- Main has active development = massive merge conflicts
- Integration happens too late (weeks/months)
- Blocks main branch for other teams
- "Integration hell" when finally merging

### 2. Release Branch Strategy

Main for active development, release branches for production.

**Rejected because:**
- Doesn't solve integration conflict problem
- Adds complexity (main vs release branches)
- Not needed for our use case (main is production)

### 3. No Branches (Direct Commits to Main)

Pair programming on main, no branches at all.

**Rejected because:**
- Need PR reviews (quality gate)
- Want CI to run before merge
- Agents work async, not pairing

## Implementation

**Immediate Actions:**
1. ✅ Delete epic branch `ENG-23834`
2. ✅ Update GIT_STRATEGY.md with trunk-based workflow
3. ⏳ Implement feature flag service in OMS
4. ⏳ Train agents on trunk-based workflow

**Feature Flag Setup:**
```csharp
// appsettings.json
{
  "FeatureFlags": {
    "Endpoints": {
      "ContractorGuids": false,
      "ContractorsById": false,
      // ... all migrated endpoints start disabled
    }
  }
}

// Controller
if (!_features.IsEnabled("Endpoints:ContractorGuids"))
    return NotFound();
```

**Agent Workflow:**
1. Branch from main: `git checkout -b ENG-XXXXX`
2. Work in shippable increments
3. Merge to main same day (feature flagged if incomplete)
4. Delete branch
5. Repeat

## References

- [GIT_STRATEGY.md](../docs/GIT_STRATEGY.md)
- [Trunk Based Development](https://trunkbaseddevelopment.com/)
- [Feature Toggles (Fowler)](https://martinfowler.com/articles/feature-toggles.html)

---

Last Updated: 2026-03-11
