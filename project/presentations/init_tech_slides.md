---
marp: true
theme: default
paginate: true
backgroundColor: #0f1117
color: #e8eaf0
style: |
  section {
    font-family: 'Segoe UI', system-ui, sans-serif;
    padding: 50px 60px;
  }
  h1 {
    color: #7dd3fc;
    font-size: 2.2em;
    border-bottom: 2px solid #1e40af;
    padding-bottom: 12px;
    margin-bottom: 24px;
  }
  h2 { color: #38bdf8; font-size: 1.4em; margin-bottom: 10px; }
  h3 { color: #7dd3fc; font-size: 1.1em; }
  strong { color: #fbbf24; }
  code {
    background: #1e293b;
    color: #86efac;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 0.85em;
  }
  ul { margin: 0; padding-left: 1.4em; }
  li { margin-bottom: 8px; line-height: 1.5; }
  section.title {
    display: flex;
    flex-direction: column;
    justify-content: center;
    background: linear-gradient(135deg, #0f1117 0%, #0c1f3d 100%);
  }
  section.title h1 { font-size: 2.8em; border: none; }
  section.title p { color: #94a3b8; font-size: 1.1em; }
---

<!-- _class: title -->

# API Migration Strategy

**Record → Build → Verify**

A phased approach to safe, test-driven API migration

---

# The Problem

Migrating multiple API repositories to new backend schemas — **without breaking production**.

### Core Challenges

- No existing test coverage to validate parity
- Multiple services with internal boundary calls (DB, S3, downstream services)
- Clients need to be cut over incrementally
- Risk of subtle regressions in business logic

### The Strategy

**① Proxy Recording** → **② TDD Dev** → **③ Canary Comparison**

---

# Phase 1 — Proxy Recording

Install a **transparent proxy** in front of existing endpoints to capture ground truth.

### What Gets Recorded

- **HTTP layer:** full request + response pairs (headers, body, status)
- **Outbound calls:** downstream services, S3, CLI tool invocations (ideally)
- **Database layer:** SQL queries fired + result sets (ideally)

### Output

A **parameterized fixture library** — real traffic snapshots that become the foundation for every test going forward.

---

# Phase 1 — Recording Architecture

```
Client Request
     │
     ▼
[Proxy Layer]  ◄── logs everything
     │
     ├──► Original API  ──► downstream services (logged)
     │                  ──► database queries   (logged)
     │                  ──► S3 / CLI calls     (logged)
     ▼
 Recorded Fixture
 {
   request:   { method, path, headers, body },
   response:  { status, headers, body },
   internals: [ query_log, service_calls, ... ]
 }
```

Each fixture = one reproducible test scenario, captured from real usage.

---

# Phase 2 — TDD Test Suite

A test suite that calls **controllers directly** 

### Design Goals

- **Fixture-driven:** inputs and expected outputs sourced from Phase 1 recordings
- **Dual-mode:** run against old implementation *or* new
- **Fast:** unit-level controller tests, not integration tests

### The TDD Loop

```
Fixture  →  Test (FAILS)  →  Fix Controller  →  Test (PASSES)  →  Ready for Canary
```

---

# Phase 2 — Development Workflow

```
1.  Phase 1 fixture provides input + expected output
        │
        ▼
2.  Test runs against new controller  →  FAILS
        │
        ▼
3.  Dev implements new controller logic against new schema
        │
        ▼
4.  Test passes  →  endpoint is a canary candidate
```

Every fix is **evidence-backed** — rooted in real traffic, not assumptions about what the old system did.

---

# Phase 3 — Canary Comparison

### How It Works

1. Real client request arrives
2. **Old endpoint** services the request → returns production response to client
3. **New endpoint** services the same request in parallel (shadow mode)
4. Proxy **diffs** the two responses
5. Mismatches → new **failing tests** fed back into Phase 2

### What This Buys You

- Zero production risk — old path always wins
- Continuous, traffic-driven parity checking
- Failing tests that tell you *exactly* what to fix next

---

# Phase 3 — Canary Flow

```
Incoming Request
       │
       ├─────────────────────────────────┐
       ▼                                 ▼
 [ Old Endpoint ]                 [ New Endpoint ]
  (serves client)                  (shadow run)
       │                                 │
       ▼                                 ▼
 Real Response ◄──── [ Proxy Diff ] ────► Shadow Response
       │                   │
       ▼                   ▼
  → Client          Mismatch? → New Failing Test → back to Phase 2
```

Canary scope is **per-endpoint** — migrate incrementally, one at a time.

---

# Putting It All Together

| Phase | Mode | Purpose |
|-------|------|---------|
| **1. Record** | Proxy (recording) | Build fixture library from live traffic |
| **2. Build** | Controller test suite | TDD new services against new schema |
| **3. Canary** | Proxy (comparator) | Shadow test; mismatches loop back to Phase 2 |
| **4. Promote** | Proxy (routing) | Flip individual clients to new API |

### Key Properties

- **Incremental:** one endpoint at a time, one client at a time
- **Self-documenting:** fixture library is living API documentation
- **Reversible:** old path stays hot until canary is clean

---

<!-- _class: title -->

# Summary

**Phase 1** — Record real traffic as parameterized fixtures.

**Phase 2** — TDD new controllers against new schema using those fixtures.

**Phase 3** — Canary: shadow-run new endpoints against live traffic, feed mismatches back as failing tests.

**Ship when canary is clean.**