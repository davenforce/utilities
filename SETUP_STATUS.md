# API Factory Setup Status

## ✅ Completed

### Repository Initialization
- Git repository initialized on `master` branch
- Initial commit with project structure
- .gitignore configured for secrets, build artifacts, and PII

### Project Documentation
- **README.md**: Migration strategy overview, source repo links, client analysis
- **project/SCOPE.md**: Goals, success criteria, constraints, risks
- **project/MIGRATION_PLAN.md**: Phased approach, milestones, open questions
- **project/init_tech_slides.md**: Record → Build → Verify strategy (211 lines)
- **project/init_ops_slides.md**: Operational slides (1 line, needs content)

### Configuration
- **.claude/config.json**: Multi-repo context paths configured
  - api.contractors
  - api.settlements
  - webhooks
  - integrations
  - oforce
  - OforceMacroServices
- **JIRA integration placeholder** (needs MCP server setup)

### Data Analysis Resources
- **cognitoclientref.csv**: 15+ clients with API keys and contacts
- **powerbi_reports.csv**: 923 PowerBI reports using these APIs
- **log-count-by-cognitoclientid-*.csv**: Usage analytics for prioritization
- **x-api-key-by-url-path-*.csv**: Endpoint usage timeseries
- **Beta Client Analysis HTML**: Strategic recommendations

## 🔄 In Progress

### Expert Skills (/prime)
- **api.contractors**: Agent encountered permission issues accessing files outside api_factory
  - Need to run /prime from within api.contractors directory
  - Or use /add-dir to grant access

## ⏸️ Blocked / Not Started

### Expert Skills for Other Repos
- [ ] api.settlements - needs priming
- [ ] webhooks (Elixir) - needs priming
- [ ] integrations (Elixir) - needs priming
- [ ] oforce - large monorepo, may need selective priming
- [ ] OforceMacroServices - needs priming

### JIRA Integration
- [ ] JIRA MCP server configuration (user mentioned this might be available)
- [ ] Epic ENG-23834 sub-task template
- [ ] Automation rules for ticket management

### Endpoint Analysis
- [ ] Parse usage CSVs to identify top 10 highest-traffic endpoints
- [ ] Map PowerBI report dependencies per endpoint
- [ ] Create endpoint prioritization matrix (traffic × complexity × client count)

### Recording Proxy Design
- [ ] HTTP layer capture mechanism
- [ ] Database query interception (SQL Server + PostgreSQL)
- [ ] Downstream service call recording
- [ ] Fixture parameterization and PII sanitization
- [ ] S3 storage architecture

### Test Infrastructure
- [ ] Fixture-driven test harness design
- [ ] Controller test template
- [ ] Dual-mode test runner (old vs new implementation)

### Canary Framework
- [ ] Shadow traffic duplication design
- [ ] Response diff engine
- [ ] Mismatch dashboard/reporting
- [ ] Feedback loop to Phase 2

## Next Actions

### Immediate (Today)
1. **Grant directory access** for priming:
   ```bash
   # Option 1: Run prime from each repo
   cd /Users/johndavenport/Documents/github/api.contractors
   claude /prime

   # Option 2: Use /add-dir in this session
   /add-dir /Users/johndavenport/Documents/github/api.contractors
   ```

2. **Set up JIRA MCP** (if available):
   - Configure JIRA MCP server in ~/.claude/config.json
   - Test connection to ENG-23834

3. **Prime remaining source repos**:
   - api.settlements
   - webhooks
   - integrations

### Short Term (This Week)
4. **Analyze usage data**:
   - Write script to parse log CSVs
   - Generate endpoint prioritization report
   - Identify top 10 candidates for Phase 1

5. **Design recording proxy**:
   - Research HTTP proxy options (mitmproxy, Envoy, custom)
   - Evaluate DB query logging mechanisms
   - Sketch fixture format and storage

6. **Create JIRA structure**:
   - Sub-task template for endpoint migration
   - Epic breakdown by service/endpoint
   - Automation rules

### Medium Term (Next 2 Weeks)
7. **Build recording proxy PoC**
8. **Capture 1 week of UAT traffic**
9. **Migrate first endpoint end-to-end (PoC)**
10. **Refine process based on learnings**

## Dependencies & Blockers

### External Dependencies
- VPN/network access to UAT databases
- AWS permissions (RDS, Cognito, S3)
- JIRA MCP server availability
- Client communication channels

### Internal Dependencies
- Source repos must remain stable during analysis
- UAT environment availability
- Production traffic logs for analysis

### Current Blockers
- ❌ Background agents can't access files outside api_factory (permission denied)
  - **Resolution**: Use /add-dir or run /prime from within each repo

## Open Questions

1. **JIRA MCP Setup**: Do you have the JIRA MCP server installed? Need config help?
2. **Priming Strategy**: Run /prime from each repo, or use /add-dir to grant access?
3. **Monorepo Handling**: How to handle oforce (large monorepo) - full prime or selective?
4. **Usage Analysis**: Want me to write a script to analyze the CSV files?
5. **Recording Proxy**: Any preferences on technology (mitmproxy, Envoy, custom)?

## Files Created This Session

```
api_factory/
├── .claude/
│   └── config.json                                  # Multi-repo context paths
├── .gitignore                                       # Secrets, build artifacts
├── README.md                                        # Project overview
├── SETUP_STATUS.md                                  # This file
├── project/
│   ├── SCOPE.md                                     # Goals, constraints, risks
│   ├── MIGRATION_PLAN.md                            # Phased approach, milestones
│   ├── init_ops_slides.md                           # Ops strategy (needs content)
│   ├── init_tech_slides.md                          # Technical strategy (complete)
│   └── resources/
│       ├── cognitoclientref.csv                     # Client API keys
│       ├── powerbi_reports.csv                      # 923 reports
│       ├── log-count-by-cognitoclientid-*.csv       # Usage data
│       ├── x-api-key-by-url-path-*.csv              # Timeseries
│       └── Beta+Client+Analysis+...html             # Strategic analysis
└── [future]
    ├── fixtures/                                    # Recorded traffic
    ├── tests/                                       # Test suite
    ├── proxy/                                       # Recording proxy
    └── docs/                                        # Additional docs
```

## Commit History

- **dbd0efb** - Initial API Factory migration hub setup (14 files)