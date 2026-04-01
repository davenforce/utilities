# Phone Test Failure: 15_mobile-only_contractor_-_cathy_dawson.json
Generated: 2026-03-27 20:28:17 UTC

## Summary
- Contractor GUID: `57356932-5B40-45D2-7A91-08DC3D101C9E`
- Scenario: `phones_mobile_15`
- Legacy phone count: 2
- OMS phone count: 1
- Missing from OMS: 1
- Extra in OMS (not a failure): 0

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Mobile` | `8176961550` |

## Extra in OMS (informational — not failures)

_None_

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Mobile",
    "number": "8176961550",
    "extension": ""
  },
  {
    "type": "Mobile",
    "number": "8181769615",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Mobile","number":"8181769615","extension":""}]
```
