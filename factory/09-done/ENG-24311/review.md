# Code Review: ENG-24311 GET /contractors/{id}/phones

**Verdict: Ready for merge — no blockers**
Reviewed: 2026-03-27

---

## ✅ Passes

**Authorization & Security**
- `/contractors/{id}/phones` is explicitly `[AllowAnonymous]` with clear documentation mirroring legacy; intentional and documented
- Parent controller keeps `[Authorize(Policy = "ReadContractors")]` on all other endpoints
- No hardcoded secrets or connection strings anywhere
- All logging uses structured named parameters — no sensitive value interpolation:
  `logger.LogDebug("Contractor GUID not found in xwalk_bridge: {ContractorGuid}", contractorGuid)`

**Architecture & Patterns**
- Clean interface-first pattern: `IGetContractorPhonesService` → `GetContractorPhonesService`
- DTO in correct namespace: `BaseShared.DTOs.Contractor`
- DI registration in `Program.cs` follows existing service registration pattern
- Controller thin — delegates entirely to service

**Code Quality**
- XML documentation on all public classes/methods
- Structured logging with named parameters throughout
- Try-catch with `logger.LogError` on service method; clean rethrow
- `CancellationToken` on async method signature in both interface and implementation

**Testing**
- 9 unit tests in `GetContractorPhonesUnitTests` covering null paths, all 4 type mappings, unknown type fallback, non-phone exclusion, multi-phone return
- Integration fixture tests (43 fixtures, all passing) with superset tolerance strategy
- SQLite in-memory; no PII, no external deps in unit tests
- FluentAssertions used throughout unit tests

---

## ⚠️ Warnings

1. **`[AllowAnonymous]` on phones endpoint** — intentional (mirrors legacy), but warrants explicit acknowledgment in security review. PendingENG-23849 FGA will need to revisit this.

2. **`PHONE_OTHER` → `"Fax"` mapping** — assumption worth verifying against legacy ICM behavior. If wrong, integration tests would have caught it, but document the assumption.

3. **`ContactType.StartsWith("PHONE")`** — intentional for forward-compat with future `PHONE_*` types, but undocumented. A `PHONE_MOBILE_LEGACY`-style type would silently pass through.

4. **Extension hardcoded `""`** — correct per strategy doc, but not commented inline in the DTO.

---

## ❌ Blockers

None.

---

## 💡 Suggestions

1. **Log on unknown phone type fallback** in `MapPhoneType`:
   ```csharp
   if (!PhoneTypeMap.TryGetValue(contactType, out var mapped))
   {
       logger.LogWarning("Unknown PHONE contact type encountered: {ContactType}", contactType);
       return contactType;
   }
   return mapped;
   ```

2. **Test for mapping dictionary completeness** — a single `[Fact]` that pins the 4 known mappings prevents silent drift.

3. **Controller XML on phones endpoint** — `GetContractor` has a `<param>` doc, phones endpoint doesn't. Minor.
