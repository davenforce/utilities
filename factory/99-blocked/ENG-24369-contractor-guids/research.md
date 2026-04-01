# ENG-24369: Contractor-Guids Research

## Endpoint Overview

| Attribute | Value |
|-----------|-------|
| Method | GET |
| Route | `/contractor-guids` |
| Auth | PolicyApiAccess (JWT) |
| Legacy Location | `api.contractors/src/Api.Contractors/ContractorGuids/` |

## Query Parameters

| Parameter | Type | Validation | Notes |
|-----------|------|------------|-------|
| `last_name` | string | Required, 1-100 chars | Case-sensitive |
| `date_of_birth` | DateTime | Required | Format: YYYY-MM-DD |
| `government_id` | string | Required, 9 digits | SSN, encrypted before query |
| `country_code` | string | Required, 3 chars | "USA" or "CAN" |

## Legacy Implementation Analysis

### Data Flow
1. Client sends plaintext government_id (9-digit SSN)
2. Server encrypts with TripleDES 2K
3. Query `contractor_guids` table by all PII fields
4. If USA not found, retry with CAN (fallback)
5. Return contractor GUID + decrypted PII

### Encryption
- Algorithm: TripleDES 2K (128-bit, CBC, zero IV, PKCS7)
- Key: `OF_SETTLEMENT__PII_KEY` env var
- Format: 32-char hex string

### USA→CAN Fallback
```
1. Query with country_code = "USA"
2. If no match AND country was "USA":
   - Re-query with country_code = "CAN"
3. Return result or 404
```

## OMS Architecture Decision

**Use tbl_ICS (SettlementContext) instead of separate contractor_guids database.**

### Rationale
- GetContractor.cs already uses tbl_ICS for SSN (lines 351-372)
- SettlementContext already configured
- Same TripleDES encryption format
- tbl_ICS has: LNAME, DOB, SSN (encrypted), contractor_guid

### Data Flow in OMS
```
GetContractor:     OLD GUID → xwalk_bridge → party → tbl_ICS (decrypt SSN)
GetContractorGuids: Encrypted SSN + PII → tbl_ICS → contractor_guid (reverse)
```

### Country Code Handling
- tbl_ICS.DDCountry is unreliable (mostly NULL)
- We accept country_code for API compatibility but don't filter by it
- Multiple matches: return most recent by ModifiedOn

## Database Queries

### tbl_ICS Structure (Relevant Fields)
```sql
SELECT LNAME, DOB, SSN, contractor_guid, MODIFYDATE
FROM tbl_ICS
WHERE LNAME = @lastName
  AND DOB = @dateOfBirth
  AND SSN = @encryptedGovId  -- encrypted comparison
  AND contractor_guid IS NOT NULL
ORDER BY MODIFYDATE DESC
```

### Data Coverage
- 968K+ records with SSN and contractor_guid
- xwalk_bridge has 14,910 CONTRACTOR_GUID mappings

## Implementation Requirements

### Model Changes
- Add `DateOfBirth` property to `TblIc` entity (maps to DOB column)

### Encryption Service
- Add `Encrypt()` method to `IDecryptionService`
- TripleDES is symmetric - same key for encrypt/decrypt

### Files to Create
1. `API/ContractorGuids/Shared/ContractorGuidDtos.cs` - Request/Response DTOs
2. `API/ContractorGuids/GetContractorGuids.cs` - Vertical slice handler
3. `API/Controllers/ContractorGuidsController.cs` - HTTP endpoint

### Files to Modify
1. `TblIc.cs` - Add DateOfBirth property
2. `IDecryptionService.cs` - Add Encrypt() method
3. `TripleDesDecryptionService.cs` - Implement Encrypt()
4. `AesGcmDecryptionService.cs` - Implement Encrypt()
5. `Program.cs` - Register handler

## Feasibility Assessment

| Aspect | Status | Notes |
|--------|--------|-------|
| Data Available | ✅ | tbl_ICS has all needed fields |
| Encryption Key | ✅ | Same key works for both DBs |
| Pattern Exists | ✅ | GetContractor.cs is template |
| Auth | ✅ | ReadContractors policy exists |

**Recommendation**: Proceed to implementation

## Open Questions

1. **Case Sensitivity**: Legacy is case-sensitive for last_name. Keep same?
2. **Profile Photo URI**: Legacy returns this field. tbl_ICS doesn't have it. Return null?
3. **Multiple Matches**: Legacy throws exception. We return most recent - document difference?

## References

- Legacy: `api.contractors/src/Api.Contractors/ContractorGuids/`
- Pattern: `OforceMacroServices/Servers/API/Contractors/GetContractor.cs`
- ENG-24310 Reflection: `factory/08-done/ENG-24310-get-contractor/`
