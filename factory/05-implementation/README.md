# 05 - Implementation

## Purpose
Implement the endpoint in OMS to match UAT behavior and pass integration tests.

## OMS-First Data Access (Critical Directive)

**Query OMS tables first. Settlement (legacy) is the exception, not the default.**

The whole point of migration is to stop depending on legacy databases. Every endpoint should pull data from OMS PostgreSQL (`party`, `party_contact`, `party_address`, `party_attributes`, `xwalk_bridge`, etc.). Reaching back into Settlement SQL Server (`tbl_ICS`, `tbl_ROLLUPS`, etc.) should only happen when:

1. The data genuinely does not exist in OMS yet (documented migration gap)
2. There is no OMS table or `party_attributes` key that holds the data
3. You have queried OMS thoroughly and confirmed the gap

Before writing a Settlement query, answer: "Is this data anywhere in OMS?" Check:
- `party_attributes` JSONB keys (contains `work`, `person`, `business`, `identity`, `legacy_ids`, `sub_info`, `rollup_info`, `master_info`, `icm_profile`)
- `party_contact`, `party_address`, `party_vehicle`, `party_insurance`
- `party_direct_deposit_change`, `party_direct_deposit_access`, `party_plaid_token`
- `party_relationship` (client linkage)

If the data IS in OMS, use it — even if the Settlement query would be simpler. If it genuinely isn't in OMS, document the gap in the ticket's research.md and proceed with Settlement as a temporary bridge.

### Known Migration Gaps (as of 2026-03-30)

| Data | OMS Status | Source |
|------|-----------|--------|
| Contractor identity (name, DOB, status) | `party` + `party_attributes` | OMS ✅ |
| Phones | `party_contact` (PHONE_*) | OMS ✅ |
| Addresses | `party_address` | OMS ✅ |
| Rollup/business info | `party_attributes.sub_info` / `rollup_info` / `master_info` | OMS ✅ |
| Legacy IC IDs | `party_attributes.legacy_ids` / `xwalk_bridge` | OMS ✅ |
| **Current banking state** (routing, account, card, payment option) | **Not migrated** — `party_direct_deposit_change` is a change log (815 records), not current state | Settlement `tbl_ICS` ⚠️ |
| **Payment card state** (BlueCustID, BlueCardID, ONBlue) | **Not migrated** | Settlement `tbl_ICS` ⚠️ |

## OMS Skills Available

When working in the OforceMacroServices repo, these Cursor skills can scaffold artifacts:

| Skill | Use for |
|-------|---------|
| `create-entity` | Creates EF Core entity models for OMS_Core or ICM_Legacy schema |
| `create-service` | Creates interface + implementation following OMS CQRS-lite patterns |
| `create-dto` | Creates request/response DTOs in BaseShared |
| `register-service` | Registers service in Program.cs DI container |
| `create-graphql-query` | Creates HotChocolate GraphQL query extensions (if needed) |
| `create-graphql-mutation` | Creates HotChocolate GraphQL mutation extensions (if needed) |
| `register-graphql` | Registers GraphQL type extensions in Program.cs |
| `run-code-review` | Pre-PR code review against OMS standards |
| `run-start-work-workflow` | Creates/checks out working branch, transitions Jira to In Progress |
| `validate-review-readiness` | Verifies implementation artifacts, branch, and tests before review |

## Process

1. **Create Entity** (if needed)
   - Location: `OforceMacroServices/Shared/BaseShared/Data/Entities/`
   - Map to database table with proper annotations
   - Skill: `create-entity`

2. **Create/Update DbContext** (if needed)
   - Location: `OforceMacroServices/Shared/BaseShared/Data/Contexts/ReadWrite/`
   - Add DbSet and configure entity

3. **Create Service**
   - Location: `OforceMacroServices/Servers/API/Services/`
   - Interface + Implementation
   - Business logic matching legacy implementation
   - Database queries using EF Core LINQ
   - Skill: `create-service`

   **GUID Translation Pattern** (ENG-24310 learning):
   - Contractors migrated from UAT get NEW GUIDs in OMS
   - OLD UAT GUID stored in `xwalk_bridge` with `id_type = 'CONTRACTOR_GUID'`
   - Accept OLD GUID, translate via xwalk_bridge, return OLD GUID:

   ```csharp
   public async Task<ContractorOutDto?> GetContractorAsync(Guid contractorId)
   {
       // 1. Look up OLD UAT GUID in xwalk_bridge to get NEW OMS party_id
       var xwalk = await _partyContext.XwalkBridges
           .Where(x => x.IdType == "CONTRACTOR_GUID" &&
                       x.ExternalId == contractorId.ToString().ToUpper())
           .FirstOrDefaultAsync();

       if (xwalk == null)
           return null;

       // 2. Query party schema using NEW OMS party_id
       var contractor = await _partyContext.Parties
           .Include(p => p.Addresses)
           .Include(p => p.Contacts)
           .Include(p => p.XwalkBridges)
           .Where(p => p.Id == xwalk.PartyId && p.PartyType == "PERSON")
           .FirstOrDefaultAsync();

       if (contractor == null)
           return null;

       // 3. Return OLD GUID in response for backward compatibility
       var oldContractorGuid = contractor.XwalkBridges
           .Where(x => x.IdType == "CONTRACTOR_GUID")
           .OrderByDescending(x => x.CreatedAt)
           .FirstOrDefault();

       return new ContractorOutDto
       {
           Id = oldContractorGuid != null
               ? Guid.Parse(oldContractorGuid.ExternalId)
               : contractor.Id,
           // ... map other fields
       };
   }
   ```

   **Why this pattern**:
   - Backward compatible with existing clients using OLD GUIDs
   - Fixtures can use OLD UAT GUIDs as recorded
   - No breaking changes for API consumers
   - Transparent migration: clients don't need to know about NEW GUIDs

4. **Create Controller**
   - Location: `OforceMacroServices/Servers/API/Controllers/`
   - REST endpoint matching UAT spec
   - Proper HTTP status codes (200, 400, 404, etc.)
   - Parameter binding (query params, path params, body)

   **Authorization Pattern**:
   - Legacy: `RequireSettlementClientId()` for client-based access control
   - OMS Target: OpenFGA/ReBAC (see `Contractor.GraphQL.Queries.ContractorGridQueries`)
   - For now: Add `TODO` comment documenting auth requirement
   - Create follow-up ticket for FGA/ReBAC integration

5. **Register services** in `Program.cs` (Skill: `register-service`)
   ```csharp
   builder.Services.AddDbContext<YourContext>(...);
   builder.Services.AddScoped<IYourService, YourService>();
   ```

6. **Run tests** — investigate any failure before moving on
   ```bash
   dotnet test --filter "FullyQualifiedName~EndpointTests"
   ```

   When a test fails, follow the investigation decision tree before deciding it's a data issue:

   ```
   test fails
     │
     ├─► Is the OMS query returning the right rows?
     │     Check with MCP → if not, fix the handler
     │
     ├─► Is the field mapping correct?
     │     Compare legacy api.contractors code with OMS service → if not, fix the mapping
     │
     ├─► Is the comparison strategy too strict?
     │     Check ComparisonStrategy.cs rules → if so, loosen the rule
     │
     ├─► Is the data missing from OMS entirely?
     │     Query both databases → document gap, file Jira, keep fixture
     │
     └─► Is UAT data itself corrupt or non-deterministic?
           Only skip as a last resort — skipReason must include Jira ticket number
   ```

   **Never skip a scenario without querying both databases first.** What looks like a data issue is often a code bug.

7. **Create implementation.manifest** with paths to implementation files
   ```
   /Users/.../OforceMacroServices/Servers/API/Controllers/YourController.cs
   /Users/.../OforceMacroServices/Servers/API/Services/YourService.cs
   /Users/.../OforceMacroServices/Shared/BaseShared/Data/Entities/YourEntity.cs
   ```

## Definition of Done
- ✅ All integration tests passing
- ✅ OMS responses match UAT fixtures
- ✅ Code follows OMS patterns (thin controllers, service layer)
- ✅ No security vulnerabilities (SQL injection, XSS, etc.)

## Next step
Move to `06-qa/` for autonomous curl-based validation.
