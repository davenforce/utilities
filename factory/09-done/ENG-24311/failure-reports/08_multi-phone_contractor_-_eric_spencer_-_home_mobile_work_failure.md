# Phone Test Failure: 08_multi-phone_contractor_-_eric_spencer_-_home_mobile_work.json
Generated: 2026-03-27 20:28:07 UTC

## Summary
- Contractor GUID: `71FA1E64-2EC2-4FF0-5468-08DB9F39782A`
- Scenario: `phones_multi_08`
- Legacy phone count: 3
- OMS phone count: 3
- Missing from OMS: 1
- Extra in OMS (not a failure): 1

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Business` | `2402706351` |

## Extra in OMS (informational — not failures)

| Type | Number |
|------|--------|
| `Home` | `3012665673` |

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Mobile",
    "number": "2402168523",
    "extension": ""
  },
  {
    "type": "Business",
    "number": "2402706351",
    "extension": ""
  },
  {
    "type": "Business",
    "number": "3012665673",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Mobile","number":"2402168523","extension":""},{"type":"Home","number":"3012665673","extension":""},{"type":"Business","number":"301-266-5673","extension":""}]
```
