# QA Plan: ENG-24311 GET /contractors/{id}/phones

**Branch:** `ENG-24311`
**Status:** In QA

---

## Overview

Run the integration test suite (`GetContractorPhonesTests` + `GetContractorTests`) against a
local seeded QA database instead of the shared UAT dev database.

Two blockers must be resolved first:
1. **QASeeder path bug** — fixture scan is not recursive; currently seeds zero fixtures
2. **Connection string swap** — API `appsettings.Development.json` points at UAT dev; override locally via user secrets

---

## Step 1 — Fix QASeeder (code change required)

### The bug

```csharp
// Program.cs line 39 — NOT recursive
var fixtureFiles = Directory.GetFiles(fullFixturesPath, "*.json");
```

Fixtures live in subdirectories (`contractors/`, `contractor-phones/`, `contractor-guids/`).
The current scan finds nothing.

### The fix

```csharp
// Scan all subdirectories; fixtures without DatabaseState are skipped gracefully
var fixtureFiles = Directory.GetFiles(fullFixturesPath, "*.json", SearchOption.AllDirectories);
```

One-line change. Phone fixtures (`contractor-phones/`) have no `DatabaseState` so they hit
`if (db?.Party == null) continue;` and are skipped — no other changes needed.

Contractor fixtures already include `PHONE_*` contacts in `DatabaseState.Contacts`, so
seeding contractors seeds all phone data automatically.

---

## Step 2 — Set up local databases

### OMS (PostgreSQL)

```bash
createdb oms_qa
# Schema must already exist (run DDL separately if not)
```

### Settlement (SQL Server)

```bash
docker run -d --name sql2025 \
  -e 'ACCEPT_EULA=Y' \
  -e 'MSSQL_SA_PASSWORD=DevPassword123!' \
  -p 1433:1433 \
  mcr.microsoft.com/mssql/server:2025-latest

docker exec -it sql2025 /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'DevPassword123!' -C \
  -Q "CREATE DATABASE settlement_qa"
```

---

## Step 3 — Seed local databases

```bash
cd tools/QASeeder
dotnet run
```

Expected output:
```
Loading fixtures from: .../Tests/APITest/Fixtures/Data
Found N fixture files
=== Seeding OMS (PostgreSQL) ===
  Schema verified
  ✓ <scenario>  (x N)
=== Seeding Settlement (SQL Server) ===
  Schema verified
  ✓ <scenario>  (x N)
✓ Seeding complete!
=== Verification ===
OMS: N parties, N xwalks, N addresses, N contacts
Settlement: N contractors, N IC-locations, N locations
```

Verify phone contacts seeded:
```sql
-- Run against oms_qa
SELECT contact_type, COUNT(*) FROM party_contact
WHERE contact_type LIKE 'PHONE%'
GROUP BY contact_type;
```

---

## Step 4 — Swap all connection strings to local QA

The canonical environment configs live in `api_factory/project/environments/`.
Use `use-env.sh` to copy the right one to every `appsettings.Development.json` at once —
no user secrets, no hidden state, just files on disk.

```bash
cd /path/to/api_factory
./scripts/use-env.sh local-qa
```

This copies `project/environments/appsettings.LocalQa.json` to:
- `OforceMacroServices/Servers/API/appsettings.Development.json`
- `OforceMacroServices/Tests/APITest/appsettings.Development.json`

Verify:
```bash
cat ../OforceMacroServices/Servers/API/appsettings.Development.json | grep -A4 ConnectionStrings
```

To switch back to UAT dev after QA:
```bash
./scripts/use-env.sh dev
```

---

## Step 6 — Run QA test suite

```bash
cd Tests/APITest

# Phones endpoint
dotnet test --filter "GetContractorPhonesTests"

# Contractor endpoint (regression)
dotnet test --filter "GetContractorTests"

# Full suite
dotnet test
```

**Expected:** 157/157 pass (145 existing + phones integration running against local data)

---

## Pass criteria

| Check | Expected |
|---|---|
| `GetContractorPhonesTests` | All 43 pass |
| `GetContractorTests` | All pass (no regression) |
| `GetContractorUnitTests` | All pass |
| `GetContractorPhonesUnitTests` | All 12 pass |
| Phone contacts in `oms_qa` | PHONE_MOBILE, PHONE_HOME, PHONE_WORK all present |
| 404 fixtures | Return 404 correctly |
| Auth on phones endpoint | 401 without valid Cognito token |

---

## Known issues (not QA blockers)

See `issues/` directory:
- **ISSUE-01**: 142 GUIDs with duplicate xwalk entries — `FirstOrDefaultAsync` non-deterministic
- **ISSUE-02**: 6 migration gap fixtures removed from suite pending re-capture

These do not block QA pass — they are tracked separately.
