# Phone Test Failure: 03_work-only_contractor_-_joyce_byrd.json
Generated: 2026-03-27 20:28:22 UTC

## Summary
- Contractor GUID: `3C1632FF-EE04-4115-9EAD-08D5C2AF8513`
- Scenario: `phones_work_03`
- Legacy phone count: 3
- OMS phone count: 2
- Missing from OMS: 1
- Extra in OMS (not a failure): 0

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Business` | `4789359497` |

## Extra in OMS (informational — not failures)

_None_

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Business",
    "number": "4789359497",
    "extension": ""
  },
  {
    "type": "Business",
    "number": "4789571833",
    "extension": ""
  },
  {
    "type": "Home",
    "number": "4789571833",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Home","number":"4789571833","extension":""},{"type":"Business","number":"478-957-1833","extension":""}]
```
