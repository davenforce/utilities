## Summary

- Implement `GET /contractors/{contractor_id}` endpoint migrated from legacy Contractors API to OMS
- Add fixture-based integration testing infrastructure with 50 contractor scenarios
- Add decryption services for PII fields (AES-GCM and TripleDES)

## Changes

- **Endpoint**: `Servers/API/Contractors/GetContractor.cs` - vertical slice handler querying OMS PostgreSQL + Settlement SQL Server
- **DTOs**: `ContractorOutDto` matching legacy API response format
- **Decryption**: `AesGcmDecryptionService`, `TripleDesDecryptionService` for SSN/TIN fields
- **Testing**: Integration tests comparing OMS responses against UAT ground truth
- **Comparison Strategy**: PII redacted to last 4, case-insensitive emails/GUIDs

## Test plan

- [x] 50 fixture-based integration tests passing
- [x] Fixtures recorded from live UAT environment
- [x] PII comparison uses redaction (last 4 digits)
- [ ] Manual verification against UAT API

## Notes

- Fixture data contains PII and is gitignored - regenerate locally via `tools/FixtureRecorder`
- `scenarios.json` contains only contractor GUIDs (safe to commit)

---

🤖 Generated with [Claude Code](https://claude.com/claude-code)
