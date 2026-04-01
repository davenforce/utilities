# Development Documentation

Setup and development guides for the API Factory project.

## Documents

### 📋 [PROJECT_MANAGEMENT.md](./PROJECT_MANAGEMENT.md)
Agent playbook for managing ENG-23834 (Project Overdrive):
- One ticket per endpoint strategy
- Jira board workflow for agents
- Definition of Done checklist
- Ticket templates and examples
- ADR (Architecture Decision Record) guidelines

### 🌿 [GIT_STRATEGY.md](./GIT_STRATEGY.md)
Git branching and merging strategy:
- Epic branch for continuous integration
- Endpoint branches for parallel development
- PR process and commit message format
- Conflict resolution and best practices

### 🚀 [LOCAL_DEVELOPMENT.md](./LOCAL_DEVELOPMENT.md)
Local development environment setup:
- Environment variables and secrets
- Database connections (UAT/Dev)
- Running services locally
- Testing workflows

### 📝 [SETUP_STATUS.md](./SETUP_STATUS.md)
Current setup status and configuration:
- Infrastructure setup progress
- Environment configurations
- MCP server setup
- Database connectivity status
- Testing tooling status

---

## Quick Start

1. **Environment Setup:**
   ```bash
   # Copy environment template
   cp .env.uat.example .env.local

   # Configure your UAT credentials
   vim .env.local
   ```

2. **MCP Server Setup:**
   See [project/knowledge/setup/mcp_server_setup.md](../project/knowledge/setup/mcp_server_setup.md)

3. **Database Access:**
   See UAT database connection strings in [project/STATUS.md](../project/STATUS.md)

4. **Run Tests:**
   ```bash
   dotnet test
   ```

5. **Record Fixtures:**
   ```bash
   ./scripts/record-from-local-uat.sh
   ```

---

## Related Documentation

- **Project Planning:** [project/README.md](../project/README.md)
- **Knowledge Base:** [project/knowledge/README.md](../project/knowledge/README.md)
- **Scripts:** [scripts/README.md](../scripts/README.md)

---

Last Updated: 2026-03-11
