# ENG-24550: Migrate GET /contractors/{contractor_id}/deposit-options

## Summary

Migrates the deposit-options endpoint from legacy `api.contractors` to OMS. Returns banking/payment method info (direct deposit, payment cards, held funds) for a contractor by GUID.

- OMS-first data access: identity, client, and business info from OMS; DD changes from `party_direct_deposit_change`; Settlement fallback for original banking state and payment card fields
- 49 integration tests + 49 unit tests passing against UAT fixtures
- Introduced `ISettlementContext` interface (replaces concrete `SettlementContext` injection across all services)

## Changes

### New files
| File | Purpose |
|------|---------|
| `Interfaces/IGetDepositOptionsService.cs` | Service contract |
| `Services/GetDepositOptionsService.cs` | OMS-first implementation with Settlement fallback |
| `DTOs/Contractor/LegacyDepositOptionsOutDto.cs` | Response DTO (21 fields) |
| `LegacyData/ISettlementContext.cs` | Interface for Settlement DbContext |
| `LegacyData/SettlementModels/TblClient.cs` | Client entity for name lookup |
| `Comparisons/DepositOptionsComparisonStrategy.cs` | Field-by-field test comparison |
| `Integration/GetDepositOptionsTests.cs` | 49 fixture-driven integration tests |
| `Unit/GetDepositOptionsUnitTests.cs` | 49 SQLite in-memory unit tests |
| `FailureReports/DepositOptionsTestFailureReport.cs` | Markdown failure reports |

### Modified files
| File | Change |
|------|--------|
| `ContractorsController.cs` | Added `deposit-options` endpoint + `IGetDepositOptionsService` injection |
| `Program.cs` | Registered `IGetDepositOptionsService` + `ISettlementContext` |
| `GetContractorService.cs` | `SettlementContext` → `ISettlementContext` |
| `SettlementContext.cs` | Implements `ISettlementContext` |
| `TblIc.cs` | Added banking columns (DIRECTDEPOSIT, ROUTINGNUM, ACCTNUM, etc.) |
| `ContractorMockModels.cs` | Added `DepositOptionsMockData` + `DepositOptionsBankingMock` |

## Data access architecture

```
OMS (PostgreSQL):
  xwalk_bridge         → resolve contractor GUID
  party_relationship   → clientId, clientName
  party_attributes     → business/rollup info
  party_direct_deposit_change → current DD (when available)

Settlement fallback (SQL Server):
  tbl_ICS              → original DD + payment card fields
```

## Business logic replicated from legacy SP

- Held funds detection: sentinel routing `012345678` + account `0123456789`
- PaymentOption -1 only when DIRECTDEPOSIT=1 AND held funds
- Payment card status: Active (ONBlue=1, DD=3), Available (ONBlue=1), Ordered (ONBlue=2)
- Card number mask: show last 4 characters
- Bank account type names: 0=None, 1=Personal Checking, 2=Personal Savings, 3=Business Checking, 4=Business Savings

## Test plan

- [x] 49 integration tests (HTTP stack, fixture comparison)
- [x] 49 unit tests (SQLite in-memory, service layer)
- [x] 404 for non-existent GUID
- [x] 400/404 for empty GUID
- [x] snake_case response format verified
- [x] All 21 fields present per response item
- [x] Response time <2s
- [x] Cognito JWT auth verified

## Known issues

- **ENG-24571**: Wendell Page (MASTER) `hasBusiness` divergence between OMS `party_attributes.master_info` and legacy `tbl_ROLLUPS`. 1 fixture skipped.
- `party_direct_deposit_change` table not available in all environments — service degrades gracefully to Settlement-only

🤖 Generated with [Claude Code](https://claude.com/claude-code)
