# Phone Test Failure: 02_multi-phone_contractor_-_kenneth_frost_-_home_mobile_work.json
Generated: 2026-03-27 20:28:19 UTC

## Summary
- Contractor GUID: `3CA8A9CF-AF82-4241-6265-08D5C2AF8513`
- Scenario: `phones_multi_02`
- Legacy phone count: 2
- OMS phone count: 3
- Missing from OMS: 1
- Extra in OMS (not a failure): 2

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Business` | `6308585040` |

## Extra in OMS (informational — not failures)

| Type | Number |
|------|--------|
| `Mobile` | `630-558-1514` |
| `Home` | `6305581514` |

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Business",
    "number": "6305581514",
    "extension": ""
  },
  {
    "type": "Business",
    "number": "6308585040",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Mobile","number":"630-558-1514","extension":""},{"type":"Home","number":"6305581514","extension":""},{"type":"Business","number":"630-558-1514","extension":""}]
```
