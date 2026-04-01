# QA Results: ENG-24550

**Date**: 2026-03-31
**Environment**: Local (seeded from fixtures)
**Endpoint**: GET /contractors/{contractor_id}/deposit-options

## Recorded Scenarios

**49/49 passed (100%)** — all return 200 with correct array length and clientId=1178.

Skipped: 22_yzer_wendell_page (ENG-24571 — HasBusiness data migration gap)

## Exploratory Tests

| Test | Result | Notes |
|------|--------|-------|
| 404 for non-existent GUID | PASS | |
| 400/404 for empty GUID | PASS | Returns 404 |
| Response is JSON array | PASS | |
| snake_case field names | PASS | `client_id`, `payment_option_name`, etc. |
| All 21 fields present | PASS | |
| Response time | PASS | 7ms |

## Auth

Cognito client_credentials flow via `factory/scripts/get-cognito-token.sh`. Reads creds from `project/secrets/appsettings.Development.json`. Token endpoint: `api-uat-oforce-com.auth.us-east-1.amazoncognito.com/oauth2/token`.

## Issues Found

1. **ENG-24571** — Wendell Page (MASTER) has `hasBusiness` divergence between OMS party_attributes and legacy tbl_ROLLUPS. Fixture skipped. Low severity.

## Recommendation

**PASS** — Ready for reflection phase.
