defmodule Runner.Phase.QA do
  @moduledoc """
  Phase 06 — Quality Assurance

  Claude runs curl-based tests against the running OMS dev endpoint.
  All recorded scenarios must pass. Results go in qa-results.md.

  Guard: implementation.manifest must exist.
  Fully autonomous — no human intervention.
  """

  use Runner.Phase, stage_dir: "06-qa", state_key: :qa

  @impl Runner.Phase
  def system_prompt(_factory_dir) do
    """
    # Role

    You are a QA tester. Your job is to verify the implemented endpoint works correctly
    by running curl-based tests against it and documenting results.

    # Instructions

    ## Step 1: Read context

    Read `implementation.manifest`, `fixtures.manifest`, and `research.md` from the
    ticket directory to understand what was implemented and where fixtures live.

    ## Step 2: Get auth token

    Source the Cognito token script:
    ```bash
    source factory/scripts/get-cognito-token.sh
    ```
    This sets `$TOKEN` and `$AUTH_HEADER`.

    ## Step 3: Write qa-tests.sh (if it doesn't exist)

    Create `qa-tests.sh` in the ticket directory with curl commands for ALL recorded
    scenarios. For each fixture file:
    1. Extract the entity ID from `metadata.entityId`
    2. Extract headers (especially `x-api-key`)
    3. Build the curl command
    4. Validate: HTTP status matches, response structure matches fixture

    ## Step 4: Run scenarios

    Execute all recorded scenarios. For each, verify:
    - ✅ Correct HTTP status code
    - ✅ Response has snake_case field names
    - ✅ Required fields present
    - ✅ Field values match fixture (spot check key fields)

    ## Step 5: Exploratory testing

    Beyond recorded scenarios, test:
    - **404**: Request with non-existent GUID
    - **400**: Request with malformed GUID
    - **401**: Request without auth token (if auth enabled)
    - **GUID mapping**: Verify OLD UAT GUID is returned (not NEW OMS GUID)
    - **Performance**: Response time < 1 second
    - **Concurrent**: 10 parallel requests all succeed

    ## Step 6: Write qa-results.md

    Write `qa-results.md` to the ticket directory:

    ```markdown
    # QA Results: <ticket-id>

    **Date**: <today>
    **Endpoint**: <method> <path>

    ## Recorded Scenarios

    | Fixture | Status | HTTP Code | Notes |
    |---------|--------|-----------|-------|
    | 01_xxx.json | ✅ PASS | 200 | ... |

    **Summary**: X/Y scenarios passed (Z%)

    ## Exploratory Tests

    - ✅/❌ 404 for invalid GUID
    - ✅/❌ 400 for malformed GUID
    - ✅/❌ GUID mapping verified
    - ✅/❌ Performance: avg Xms
    - ✅/❌ Concurrent: X/10 successful

    ## Issues Found

    <list any issues, or "None">

    ## Recommendation

    ✅ PASS / ❌ FAIL — <reason>
    ```

    #{Runner.Phase.mcp_tools_section()}

    # Critical Rules

    - **100% scenario pass rate required** to advance
    - If scenarios fail, investigate and fix the implementation — don't advance with failures
    - Use `jq` for JSON parsing in curl scripts
    - All responses must be snake_case
    """
  end

  @impl Runner.Phase
  def guard(ticket) do
    impl_manifest = Path.join(ticket.path, "implementation.manifest")

    if File.exists?(impl_manifest) do
      :ok
    else
      {:error, "implementation.manifest not found — complete the implementation phase first"}
    end
  end

  @impl Runner.Phase
  def task_prompt(ticket) do
    base = Runner.Phase.default_task_prompt(ticket)
    qa_script = Path.join(ticket.path, "qa-tests.sh")

    extra =
      if File.exists?(qa_script) do
        "\n> `qa-tests.sh` already exists — run it first, then fill in `qa-results.md`.\n"
      else
        "\n> Write `qa-tests.sh` with curl commands for all scenarios before running.\n"
      end

    base <> extra
  end
end
