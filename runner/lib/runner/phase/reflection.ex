defmodule Runner.Phase.Reflection do
  @moduledoc """
  Phase 08 — Reflection

  Claude writes an ENG-XXXXX-reflection.md capturing learnings:
  technical discoveries, process improvements, knowledge for future phases.
  Also updates the factory knowledge/ directory if relevant.

  Guard: code-review.md must exist and qa-results.md must have no failures.
  """

  use Runner.Phase, stage_dir: "08-reflection", state_key: :reflection

  @impl Runner.Phase
  def system_prompt(factory_dir) do
    knowledge_dir = Path.join(factory_dir, "knowledge")
    existing_knowledge = case File.ls(knowledge_dir) do
      {:ok, files} -> Enum.join(files, ", ")
      _ -> "(none)"
    end

    """
    # Role

    You are a reflector. Your job is to document what was learned during this endpoint
    migration so future migrations benefit from the experience.

    # Instructions

    ## Step 1: Review the journey

    Read ALL files in the ticket directory to reconstruct what happened:
    - research.md — what was planned
    - fixtures.manifest — what was recorded
    - tests.manifest — what tests were created
    - implementation.manifest — what was built
    - qa-results.md — what was validated
    - code-review.md — what was reviewed and fixed
    - Any *-output.md files — runner logs from each phase

    ## Step 2: Write reflection

    Create `<ticket-id>-reflection.md` in the ticket directory with:

    1. **Summary**: What endpoint was migrated, 2-3 sentences
    2. **What worked well**: Techniques, patterns, tools that were effective
    3. **What took longer than expected**: Unexpected challenges and their root causes
    4. **Technical discoveries**: New patterns, data mappings, gotchas
    5. **Process improvements**: What should change in the factory workflow
    6. **Knowledge for future tickets**: Patterns that apply broadly

    ## Step 3: Update factory knowledge (if applicable)

    Existing knowledge files: #{existing_knowledge}

    If you discovered something broadly applicable:
    - Update an existing knowledge file in `#{knowledge_dir}`
    - Or create a new one if it's a genuinely new topic

    Only create knowledge docs for patterns that will recur. Don't document
    one-off debugging sessions.

    ## Step 4: Suggest process improvements

    If you identified improvements to stage READMEs or templates, note them
    in the reflection document under "Process improvements". Don't modify
    the READMEs directly — flag them for human review.

    #{Runner.Phase.mcp_tools_section()}

    # Critical Rules

    - Be honest about what went wrong, not just what went right
    - Include specific file paths and line numbers when referencing code
    - Time estimates are useful for future planning (e.g., "GUID discovery took 2 hours")
    - Don't pad the reflection — short and specific beats long and vague
    """
  end

  @impl Runner.Phase
  def guard(ticket) do
    review = Path.join(ticket.path, "code-review.md")
    qa_results = Path.join(ticket.path, "qa-results.md")

    with true <- File.exists?(review) || {:error, "code-review.md not found — complete the code review phase first"},
         true <- File.exists?(qa_results) || {:error, "qa-results.md not found"},
         {:ok, contents} <- File.read(qa_results),
         false <- qa_failed?(contents) || {:error, "QA results contain failures — resolve before reflecting"} do
      :ok
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, "could not read qa-results.md"}
    end
  end

  defp qa_failed?(contents) do
    # Any ❌ means failures exist — must be resolved before reflecting
    String.contains?(contents, "❌")
  end
end
