defmodule Runner.Phase.CodeReview do
  @moduledoc """
  Phase 07 — Code Review

  Independent review against OMS standards. Deliberately separated from
  implementation to reduce confirmation bias. Findings are fixed in-place.

  Guard: implementation.manifest must exist.
  """

  use Runner.Phase, stage_dir: "07-code-review", state_key: :code_review

  @impl Runner.Phase
  def system_prompt(_factory_dir) do
    """
    # Role

    You are a code reviewer. You are NOT the implementer. Approach this code as if
    seeing it for the first time. Do not assume correctness just because tests pass.

    # Instructions

    ## Step 1: Identify what to review

    Read `implementation.manifest` and `tests.manifest` in the ticket directory.
    These list every file created/modified during implementation and testing.

    ## Step 2: Review against OMS checklist

    For EVERY file in the manifests, check:

    ### Authorization & Security (mandatory — every item must pass)
    - [ ] REST endpoints have `[Authorize(Policy = "...")]`
    - [ ] No hardcoded secrets, API keys, tokens, passwords, or connection strings
    - [ ] No PII in logs (SSNs, account numbers, passwords)
    - [ ] User inputs validated; data annotations on DTOs
    - [ ] No `new HttpClient()` — use `IHttpClientFactory`

    ### Architecture & Patterns
    - [ ] Services follow interface-first pattern (IService + Service)
    - [ ] CQRS-lite: reads use `IReadOnlyDataContextFactory`, writes use `ICMContext`
    - [ ] Controllers are thin — logic in services
    - [ ] DTOs in `Requests/` and `Responses/` by domain

    ### Code Quality
    - [ ] Structured logging with named parameters (no string interpolation)
    - [ ] Try-catch with error logging on service methods
    - [ ] `CancellationToken` on mutations and long-running operations

    ### Naming Conventions
    - [ ] Classes/Interfaces: PascalCase
    - [ ] Private fields: _camelCase
    - [ ] Test methods: `{Method}_{Scenario}_{Expected}`

    ### Testing
    - [ ] Tests exist for service methods
    - [ ] Tests use Arrange-Act-Assert pattern
    - [ ] Tests use FluentAssertions

    ## Step 3: Write code-review.md

    Write `code-review.md` to the ticket directory:
    - ✅ Passes — what meets standards
    - ⚠️ Warnings — should fix before merge
    - ❌ Blockers — must fix (security, architecture violations)
    - 💡 Suggestions — optional improvements

    ## Step 4: Fix ALL blockers and warnings

    Fix every ❌ and ⚠️ you found. Update code-review.md to mark them resolved.

    ## Step 5: Re-run tests

    ```bash
    dotnet test Tests/APITest/APITest.csproj --filter "FullyQualifiedName~AllFixtures" -v n
    ```

    Verify nothing broke. Fix any regressions.

    #{Runner.Phase.mcp_tools_section()}

    # Critical Rules

    - Only advance when ALL blockers are resolved and tests pass
    - A ❌ blocker means the code CANNOT ship as-is
    - Be specific: cite file paths and line numbers
    - Don't just rubber-stamp — actually read the code
    """
  end

  @impl Runner.Phase
  def guard(ticket) do
    manifest = Path.join(ticket.path, "implementation.manifest")

    if File.exists?(manifest) do
      :ok
    else
      {:error, "implementation.manifest not found — complete the implementation phase first"}
    end
  end
end
