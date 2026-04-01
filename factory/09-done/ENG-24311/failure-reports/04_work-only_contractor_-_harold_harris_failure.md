# Phone Test Failure: 04_work-only_contractor_-_harold_harris.json
Generated: 2026-03-27 20:28:08 UTC

## Summary
- Contractor GUID: `F1BCB46E-0EB0-49A9-E52E-08D5C2F29335`
- Scenario: `phones_work_04`
- Legacy phone count: 2
- OMS phone count: 2
- Missing from OMS: 1
- Extra in OMS (not a failure): 1

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Mobile` | `4048406654` |

## Extra in OMS (informational — not failures)

| Type | Number |
|------|--------|
| `Home` | `4048406654` |

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Business",
    "number": "4048406654",
    "extension": ""
  },
  {
    "type": "Mobile",
    "number": "4048406654",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Home","number":"4048406654","extension":""},{"type":"Business","number":"(404) 840-6654","extension":""}]
```
