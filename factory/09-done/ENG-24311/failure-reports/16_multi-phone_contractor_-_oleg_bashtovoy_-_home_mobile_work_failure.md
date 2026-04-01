# Phone Test Failure: 16_multi-phone_contractor_-_oleg_bashtovoy_-_home_mobile_work.json
Generated: 2026-03-27 20:28:09 UTC

## Summary
- Contractor GUID: `94C045E1-AE85-4796-4877-08D5C36F2614`
- Scenario: `phones_multi_16`
- Legacy phone count: 2
- OMS phone count: 3
- Missing from OMS: 1
- Extra in OMS (not a failure): 2

## Missing from OMS (legacy phones not found — FAILURES)

| Type | Number |
|------|--------|
| `Home` | `4252520057` |

## Extra in OMS (informational — not failures)

| Type | Number |
|------|--------|
| `Home` | `641-218-9404` |
| `Business` | `(425) 350-4467` |

## Raw Payloads

### Legacy (ICM / fixture)
```json
[
  {
    "type": "Home",
    "number": "4252520057",
    "extension": ""
  },
  {
    "type": "Mobile",
    "number": "4253504467",
    "extension": ""
  }
]
```

### OMS (actual response)
```json
[{"type":"Mobile","number":"4253504467","extension":""},{"type":"Home","number":"641-218-9404","extension":""},{"type":"Business","number":"(425) 350-4467","extension":""}]
```
