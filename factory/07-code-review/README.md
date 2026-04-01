# 07 - Code Review

## Purpose
Independent code review against OMS standards. This phase deliberately separates the reviewer from the implementer to reduce confirmation bias.

## Philosophy

The agent that wrote the code should not review it uncritically. This phase enforces a fresh-eyes pass using the OMS code review checklist. Every blocker and warning must be fixed before advancing.

## Review Checklist

### Authorization & Security (mandatory — every item must pass)
- [ ] Every GraphQL query/mutation has `[Authorize(Policy = "...")]` with an appropriate policy
- [ ] Every REST endpoint that reads or modifies data has `[Authorize]` (except documented public e.g. health)
- [ ] Every Blazor page that shows sensitive data has `@attribute [Authorize]` or `<AuthorizeView>`
- [ ] Every GraphQL resolver has feature flag gating
- [ ] No hardcoded secrets, API keys, tokens, passwords, or connection strings in source
- [ ] No tokens, passwords, SSNs, or full account numbers in logs; structured logging only
- [ ] User and external inputs validated; data annotations on DTOs/inputs
- [ ] No `new HttpClient()` — use `IHttpClientFactory` with named clients
- [ ] No open CORS, weak session, or over-broad IAM in new code

### Architecture & Patterns
- [ ] Services follow interface-first pattern
- [ ] CQRS-lite: reads use `IReadOnlyDataContextFactory`, writes use `ICMContext`
- [ ] GraphQL resolvers are thin — logic delegated to services
- [ ] DTOs organized under `Requests/` and `Responses/` by domain

### Code Quality
- [ ] Structured logging with named parameters (no string interpolation)
- [ ] Try-catch with error logging on service methods
- [ ] `CancellationToken` on mutations and long-running operations

### Naming Conventions
- [ ] Classes/Interfaces: PascalCase
- [ ] Private fields: _camelCase
- [ ] Test methods: `{MethodName}_{Scenario}_{ExpectedResult}`

### Testing
- [ ] Tests exist for new service methods
- [ ] Tests verify feature flag gating (enabled + disabled)
- [ ] Tests use Arrange-Act-Assert pattern
- [ ] Tests use FluentAssertions

## Process

1. **Read implementation.manifest and tests.manifest** to identify all files to review
2. **Review each file** against the checklist above
3. **Write `code-review.md`** in the ticket directory with findings:
   - ✅ Passes — what meets standards
   - ⚠️ Warnings — should fix before merge
   - ❌ Blockers — must fix (security, architecture violations)
   - 💡 Suggestions — optional improvements
4. **Fix all blockers and warnings** — update code in place
5. **Re-run tests** to verify nothing broke:
   ```bash
   dotnet test Tests/APITest/APITest.csproj --filter "FullyQualifiedName~AllFixtures" -v n
   ```
6. **Update code-review.md** to mark resolved items

## OMS Skills Available

| Skill | Use for |
|-------|---------|
| `run-code-review` | Full OMS standards review checklist (Cursor skill) |
| `validate-review-readiness` | Verifies implementation artifacts, branch, and tests |
| `validate-pr-readiness` | Final check before PR creation |

## Definition of Done
- ✅ All checklist items reviewed
- ✅ All ❌ blockers resolved
- ✅ All ⚠️ warnings resolved
- ✅ Tests still passing after fixes
- ✅ code-review.md written with findings and resolutions

## Next step
Move to `08-reflection/` to document learnings.
