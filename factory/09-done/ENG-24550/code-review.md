# Code Review: ENG-24550 Deposit Options

## Passes
- Authorization: `[Authorize(Policy = "ReadContractors")]` at class level, inherited by all actions
- No hardcoded secrets (sentinel values are detection logic, not credentials)
- Structured logging with placeholders, no PII interpolation
- Interface-first: `IGetDepositOptionsService` → `GetDepositOptionsService` → DI scoped
- CancellationToken forwarded from `HttpContext.RequestAborted` through all async calls
- Try-catch with `LogError` + rethrow, inner try-catches for graceful degradation
- XML docs on all public interfaces, classes, and methods
- No raw SQL injection — all EF Core LINQ with parameterized predicates
- Null safety throughout with null-coalescing operators

## Warnings
1. **Routing/account numbers returned unmasked** — legacy parity, but banking PII over the wire. Card number is masked but routing/account are not. Flag for security review.
2. **SettlementContext as concrete type** — IPartyContext is injected via interface but SettlementContext is concrete. Makes unit testing harder. TODO: create ISettlementContext.
3. **PaymentCardCustomerId exposed** — payment processor customer ID may need PCI review.
4. **Held funds sentinels hardcoded** — `012345678` / `0123456789` are detection constants. If upstream changes, silently breaks.

## Blockers
None.

## Fixes Applied
- Removed redundant `routing != ""` check (already covered by `string.IsNullOrEmpty`)
