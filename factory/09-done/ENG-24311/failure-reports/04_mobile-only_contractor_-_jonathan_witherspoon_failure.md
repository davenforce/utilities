# Phone Test Failure: 04_mobile-only_contractor_-_jonathan_witherspoon.json
Generated: 2026-03-27 20:28:21 UTC

## Summary
- Contractor GUID: `93232170-AC16-4335-E510-08DAA4870387`
- Scenario: `phones_mobile_04`
- Legacy phone count: 2
- OMS phone count: 1
- Missing from OMS: 1
- Extra in OMS (not a failure): 0

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Mobile` | `6164088789` |

## Extra in OMS (informational — not failures)

_None_

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Mobile",
    "number": "6163294498",
    "extension": ""
  },
  {
    "type": "Mobile",
    "number": "6164088789",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Mobile","number":"6163294498","extension":""}]
```
