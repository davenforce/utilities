# Git Strategy for Project Overdrive

**Epic:** [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
**Repository:** `/Users/johndavenport/Documents/github/OforceMacroServices`
**Strategy:** Trunk-Based Development

---

## Overview

This project uses **trunk-based development** to integrate with active development on the main branch. All work merges to `main` frequently (at least daily) to avoid integration conflicts and maintain a releasable codebase.

**Key Principles:**

1. **Main is always deployable** - Every commit to main should be production-ready
2. **Short-lived branches** - Feature branches live <1 day, ideally just hours
3. **Frequent integration** - Merge to main at least once per day
4. **Feature flags** - Hide incomplete work behind feature flags, not branches
5. **Small commits** - Commit working increments, not half-finished features

---

## Branch Structure

```text
main (master) ← all development happens here
  ├─ ENG-24174 (short-lived: spike work, merge same day)
  ├─ ENG-24175 (short-lived: contractor-guids, merge same day)
  ├─ ENG-24176 (short-lived: contractors/{id}, merge same day)
  └─ ... (all branches merge within hours/1 day)
```

### Main Branch: `master`

- **Purpose:** Production-ready code at all times
- **Protection:** Require PR review, CI must pass
- **All work merges here:** No long-lived integration branches
- **Deployed from:** UAT and Production deploy from `main`

### Feature Branches: `ENG-{ticket-number}`

- **Purpose:** Temporary workspace for a single ticket (endpoint/task)
- **Lifetime:** <1 day (ideally just hours)
- **Branches from:** `main`
- **Merges to:** `main` (via PR, same day)
- **Rule:** If you can't merge today, use feature flags to hide incomplete work

---

## Why Trunk-Based Development?

**Active Development Conflict:**

- Main branch has active development from other teams
- Long-lived epic branches cause massive merge conflicts
- Integration happens too late, creates "integration hell"

**Trunk-Based Advantages:**

- Continuous integration (literal meaning: integrate continuously)
- Conflicts caught immediately, not weeks later
- Main stays deployable for other teams
- Faster feedback on integration issues
- Forces small, shippable increments

---

## Workflow

### 1. Start Work on a Ticket

```bash
# Always start from latest main
git checkout main
git pull origin main

# Create short-lived branch for ticket
git checkout -b ENG-24175
```

### 2. Make Small, Frequent Commits

```bash
# Work in small increments
# Commit working code frequently (every 30-60 min)
git add .
git commit -m "[ENG-24175] Add contractor DTO structure"
git push -u origin ENG-24175

# Continue working
git commit -m "[ENG-24175] Add contractor repository query"
git push

# Keep going until shippable increment is done
```

### 3. Keep Branch Current (If Work Takes >2 Hours)

```bash
# If main has moved while you work, rebase frequently
git fetch origin
git rebase origin/main
git push --force-with-lease
```

### 4. Merge to Main Same Day

```bash
# When you have a shippable increment (not necessarily complete feature):
# 1. Create PR: ENG-24175 → main
# 2. Request review
# 3. Merge (squash or merge commit, team preference)
# 4. Delete branch immediately

# If feature incomplete: use feature flag to hide it
```

### 5. Feature Flags for Incomplete Work

If you can't finish the endpoint today, hide it behind a feature flag:

```csharp
// appsettings.json
{
  "FeatureFlags": {
    "ContractorGuidsEndpoint": false  // Enable when ready
  }
}

// Controller
[ApiController]
public class ContractorsController : ControllerBase
{
    [HttpGet("contractor-guids")]
    public IActionResult GetContractorGuids()
    {
        if (!_featureFlags.ContractorGuidsEndpoint)
            return NotFound(); // Hidden until ready

        // Implementation
    }
}
```

This allows you to:

- Merge incomplete work to main safely
- Avoid long-lived branches
- Continue work in multiple sessions
- Enable feature when fully tested

---

## Branch Naming Convention

### Format

```text
ENG-{ticket-number}
```

**Examples:**

- `ENG-24174` (spike)
- `ENG-24175` (contractor-guids endpoint)
- `ENG-24176` (contractors by id endpoint)

**Rules:**

- UPPERCASE project key (ENG)
- Exact Jira ticket number
- No prefix, no description, just ticket number

---

## Commit Message Format

```text
[ENG-XXXXX] Short description (imperative mood)

Optional details about what and why.

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Examples:**

```text
[ENG-24175] Add contractor DTO structure

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

```text
[ENG-24175] Implement contractor-guids query against PARTY schema

Uses xwalk_bridge for legacy ID mapping and party_relationship for master/sub.

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

---

## Pull Request Process

### PR Size Guidelines

**Ideal PR:**

- < 400 lines changed
- Single logical change
- Reviewable in < 30 minutes

**If PR Getting Large:**

- Split into multiple shippable increments
- Use feature flags to hide incomplete work
- Merge what's done, continue in new branch

### Creating a PR

**Title:**

```text
[ENG-XXXXX] Brief description of change
```

**Description Template:**

```markdown
## Jira

[ENG-XXXXX](https://ictherightway.atlassian.net/browse/ENG-XXXXX)

## What

Brief description of what this PR does.

## Why

Why this change is needed.

## Testing

- [ ] Tests passing
- [ ] Manually tested in UAT
- [ ] Feature flag configured (if incomplete)

## Notes

Any important context for reviewers.
```

### Review and Merge

**Review Checklist:**

- [ ] Tests passing
- [ ] Code follows OMS patterns
- [ ] No breaking changes to main
- [ ] Feature flags used for incomplete work
- [ ] Schema mapping correct (PARTY schema only)

**Merge Strategy:**

- **Squash commits** if commits are messy/WIP
- **Merge commit** if commits tell a good story
- Delete branch immediately after merge

---

## Working Incrementally

### Breaking Work into Shippable Increments

**Bad (can't merge until done):**

- Create entire /contractor-guids endpoint in one branch over 3 days

**Good (merge multiple times per day):**

1. **Day 1, PR 1:** Add DTO structure → merge to main
2. **Day 1, PR 2:** Add repository layer → merge to main
3. **Day 1, PR 3:** Add controller stub (feature flagged off) → merge to main
4. **Day 2, PR 4:** Implement query logic → merge to main
5. **Day 2, PR 5:** Add integration tests → merge to main
6. **Day 2, PR 6:** Enable feature flag after QA → merge to main

Each PR is small, reviewable, and keeps main stable.

---

## Feature Flag Strategy

### When to Use Feature Flags

Use feature flags when:

- Endpoint not fully tested
- Schema mapping still being validated
- Want to merge code but not expose endpoint yet
- Building incrementally over multiple days

### Feature Flag Implementation

**1. Configuration (appsettings.json):**

```json
{
  "FeatureFlags": {
    "Endpoints": {
      "ContractorGuids": false,
      "ContractorsById": false,
      "ContractorPhones": false
    }
  }
}
```

**2. Service Registration:**

```csharp
public class FeatureFlagService
{
    public bool IsEnabled(string feature) { ... }
}
```

**3. Controller Usage:**

```csharp
[HttpGet("contractor-guids")]
public IActionResult GetContractorGuids()
{
    if (!_features.IsEnabled("Endpoints:ContractorGuids"))
        return NotFound();

    // Implementation
}
```

**4. Enable When Ready:**

Change config, redeploy, no code changes needed.

---

## Handling Conflicts

### Keep Main Updated

```bash
# Before starting work
git checkout main
git pull origin main
git checkout -b ENG-24175

# While working (if main moves)
git fetch origin
git rebase origin/main
git push --force-with-lease
```

### If Conflicts Occur

```bash
# Rebase onto latest main
git fetch origin
git rebase origin/main

# Fix conflicts
# Edit conflicting files
git add <resolved-files>
git rebase --continue

# Force push (safe with --force-with-lease)
git push --force-with-lease
```

---

## Deployment Strategy

### Continuous Deployment

Since main is always deployable:

**UAT Deployment:**

- Deploy from `main` automatically on merge
- Or manual trigger from `main`
- Every merge = new UAT deployment

**Production Deployment:**

- Deploy from `main` when ready
- Use feature flags to control exposure
- Can deploy daily even with incomplete features (flagged off)

### Release Process

**Option 1: Feature Flag Rollout**

1. Merge all endpoint code to main (flagged off)
2. Deploy to production
3. Enable feature flags one endpoint at a time
4. Monitor, rollback flag if issues

**Option 2: Tag-Based Release**

1. Merge all endpoint code to main
2. Tag release: `git tag -a v1.0.0-overdrive`
3. Deploy tagged version to production
4. Enable all endpoints at once

---

## Agent Workflow Summary

**For Each Ticket:**

1. **Start:** Branch from latest main

   ```bash
   git checkout main && git pull && git checkout -b ENG-XXXXX
   ```

2. **Work:** Commit frequently, push often

   ```bash
   # Every 30-60 min or logical unit
   git commit -am "[ENG-XXXXX] Description" && git push
   ```

3. **Stay Current:** Rebase if main moves

   ```bash
   git fetch && git rebase origin/main
   ```

4. **Ship:** Merge to main same day

   ```bash
   # Create PR, get review, merge, delete branch
   ```

5. **Incomplete?** Use feature flag, still merge

   ```csharp
   if (!_features.IsEnabled("Feature")) return NotFound();
   ```

6. **Repeat:** Start next shippable increment

---

## Decision: Trunk-Based vs Feature Branches

**Why NOT Epic Branch Strategy:**

- ❌ Active development on main = merge conflicts
- ❌ Integration happens too late
- ❌ Epic branch diverges from main quickly
- ❌ "Integration hell" when finally merging to main

**Why Trunk-Based Development:**

- ✅ Continuous integration (literal meaning)
- ✅ Conflicts caught immediately
- ✅ Main stays releasable for other teams
- ✅ Forces small, shippable increments
- ✅ Feature flags provide safety net

**Trade-offs:**

- Requires discipline (small commits, feature flags)
- PRs must be reviewed quickly (same day)
- Tests must be comprehensive (main is production)

---

## Tools & Commands

### Quick Reference

```bash
# Start new ticket
git checkout main && git pull && git checkout -b ENG-24175

# Commit and push
git commit -am "[ENG-24175] Description" && git push

# Stay current with main
git fetch && git rebase origin/main && git push --force-with-lease

# Squash commits before PR (optional)
git rebase -i origin/main

# Delete merged branch
git branch -d ENG-24175
git push origin --delete ENG-24175
```

---

## References

- [Trunk Based Development](https://trunkbaseddevelopment.com/)
- [Feature Flags Best Practices](https://martinfowler.com/articles/feature-toggles.html)
- PROJECT_MANAGEMENT.md - Agent playbook
- MIGRATION_STRATEGY.md - Migration phases

---

Last Updated: 2026-03-11
