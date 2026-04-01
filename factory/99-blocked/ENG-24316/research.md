# Research: ENG-24316 — GET /clients/{client_id}/contractors/{contractor_id}/documents

**Status:** Blocked on data migration (ENG-24586, ENG-24587)
**Date:** 2026-03-31
**Volume:** 767K requests/month (Diakon Logistics 738K, AIT Home Delivery 28K)

---

## Source Service: integrations (Elixir/Phoenix)

This endpoint is NOT in api.contractors. It lives in the integrations service.

- Router: `integrations/lib/api_integrations_web/router.ex:90`
- Controller: `integrations/lib/api_integrations_web/controllers/documents_controller.ex:49-70`
- Service: `integrations/lib/icdocuments.ex:50-58`
- Repository: `integrations/lib/icm/icdocuments.ex:44-59`

## CRITICAL: Client ID Mapping

The `client_id` in the URL is the **ICM Client UUID** — NOT the Settlement tbl_clients.ID.

| Client | ICM UUID (URL) | ICM NumericId | Settlement ID | Settlement GUID (x-api-key) |
|--------|----------------|---------------|---------------|----------------------------|
| TForce | ED5F6DBC-DA93-4EC1-BEB2-FD08ED880746 | 138 | 1069 | 805A4E04-E495-4F6B-8652-F81194F41A28 |
| Yzer | 1C724978-BB37-4186-B87E-677E81E92A3C | 579 | 1178 | 271A8BA8-51B4-44C3-8F63-9C72B03E9F13 |

## OMS Implementation

Documents in OMS are ENROLLMENT-owned (owner_type='ENROLLMENT'), not PARTY-owned.

Query path: contractor GUID → xwalk_bridge → party_id → enrollment (scoped by client_party_id) → documents

## Data Migration Gaps (Blockers)

### ENG-24586: TForce enrollment docs not migrated
Only 496/3,768 TForce enrollments (13%) have documents in OMS.

### ENG-24587: Yzer esign contracts partially migrated
Uploaded docs (insurance, DL, screenings) present. Esign contracts/agreements missing.
OMS is a perfect subset of UAT — zero field mismatches on matched documents.

## Test Results (2026-04-01)
- 1/52 passing (1 correct 404)
- 30 fixtures have comparison reports showing missing docs (data gap)
- 21 fixtures return wrong status code (404 expected but 200 returned — contractor has enrollment but no docs)
- Zero field-level mismatches on matched documents — implementation is correct

## Implementation Files (in OforceMacroServices)
- Controller: Servers/API/Controllers/ClientsController.cs
- Service: Servers/API/Services/GetContractorDocumentsService.cs
- Interface: Servers/API/Interfaces/IGetContractorDocumentsService.cs
- DTO: Servers/API/DTOs/LegacyDocumentDto.cs
- DB State Model: tools/FixtureRecorder/Models/ContractorDocumentsDatabaseState.cs
- Recorder: tools/FixtureRecorder/Recorders/ContractorDocumentsFixtureRecorder.cs
- Scenarios: tools/FixtureRecorder/scenarios/contractor-documents.json
- Integration Test: Tests/APITest/Integration/GetContractorDocumentsTests.cs
- Comparison Strategy: Tests/APITest/DocumentsComparisonStrategy.cs
- Failure Reporter: Tests/APITest/DocumentsTestFailureReport.cs
- Unit Test: Tests/APITest/Unit/GetContractorDocumentsUnitTests.cs
