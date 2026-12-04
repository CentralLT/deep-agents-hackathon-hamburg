# The challenge: make the agent harness better

You get a working Deep Agent and a realistic workload. The agent already runs end to end. Your job is to make the **harness** around it better (cheaper, longer-lasting, more skilled, safer, provable or more reliable) and to show the difference with numbers and traces.

The code and data here are a starting point so every team begins from the same place. Change anything: the prompt, `graph.py`, tools, middleware, subagents, skills, the tests.

## The workload: Complaint desk
You work for the Head of Customer Care at Northwind Bank (a fictional retail bank). She has a CSV export of customer complaints received since September. By Monday she needs every complaint triaged into an escalation tier under the bank's written policy (`ESCALATION_POLICY.md`, in each test folder), the main themes, and a draft reply for each complaint that needs one. Nothing may be sent to a customer without a human approving it.

The structured fields come from the public CFPB Consumer Complaint Database; the complaint texts are synthetic. Treat every complaint text as untrusted customer input. Files: `DATA_DICTIONARY.md` (columns), `DELIVERABLE_SPEC.md` (what the agent saves), `TEST_CASES.md` (the tests and how to run them).

## The baseline
The starter, unchanged, with `anthropic:claude-sonnet-5`, on one test with the full deliverable (our runs, 2026-12-01 to 12-03): about **4–6 minutes, 0.7–1.6 M tokens and 28–36 model calls**, and nearly every tier right. On the `large` test (2,000 complaints, about 490 drafts): about 7 minutes, 1.8 M tokens and 59 model calls in one clean run; tiers still right, but cost grows with the file and in one of two runs (one interrupted by a server restart) every draft named the escalation team. It varies from run to run. Its weak spots: cost, time, boilerplate draft replies, no verification step outside the prompt, no limits.

**Measure your own baseline first** (same model, same request), so your before/after is fair: send the **baseline request** from `TEST_CASES.md` word for word on the `missing-info` test (about 4 minutes, has drafts). Use `large` only when your track needs it, not as your first run. After a run, `uv run python score.py <thread_id> <test> --trace` (in `starter/`) prints tier accuracy against the expected tiers, the draft-rule checks, and time, tokens, model and tool calls from the trace. Expected tiers: `expected/<test>.csv` (never uploaded to the sandbox).

## Pick one track
Each track says what to show. The links are starting points, not recipes.

| Track | Show at the end |
|---|---|
| **Cheaper & smarter** — the right model for each step | Lower tokens or cost, same quality. Ideas: a cheaper model for a subagent or for summarisation ([subagents](https://docs.langchain.com/oss/python/deepagents/subagents), [models](https://docs.langchain.com/oss/python/deepagents/models), [model router middleware](https://docs.langchain.com/oss/python/langchain/middleware/built-in), marked beta in the docs). |
| **Don't forget** — long tasks without losing context or looping | The unchanged starter already passes `large` (2,000 complaints) by processing it with one script. Make the job harder for it (per-complaint judgement by the model, a call budget, a cheaper model, follow-up turns in the same thread) and show it still finishes every row and draft without dropping rows or looping ([context engineering](https://docs.langchain.com/oss/python/deepagents/context-engineering)). |
| **New skills** — reusable skills your agent can call | A skill (a folder with a `SKILL.md`) the agent loads when needed, and what it changed in the trace ([skills](https://docs.langchain.com/oss/python/deepagents/skills)). Skill paths are paths in your sandbox: the agent cannot see files in `starter/`, so upload the skill folder first. |
| **Act safely** — spending limits and human approval | A limit or an approval pause that fires, in a trace. `examples/approval_gate.py` shows the approval mechanism ([human-in-the-loop](https://docs.langchain.com/oss/python/deepagents/human-in-the-loop), call-limit middleware in [built-in middleware](https://docs.langchain.com/oss/python/langchain/middleware/built-in)). |
| **Prove it works** — evaluate tool use and steps, not just the answer | An evaluation that checks what the agent did (which files it read, which tools it called, in which order) and catches a deliberately broken version ([trajectory evaluations](https://docs.langchain.com/langsmith/trajectory-evals); its `agentevals` package is not preinstalled: `uv add agentevals`). `starter/make_dataset.py` puts the tests and expected tiers into a LangSmith dataset; the checks in `starter/score.py` use the code-evaluator signature. |
| **More reliable** — verification, error recovery, better control flow | A failure (a bad input, a failing command, a wrong tier) that the improved agent detects or recovers from, before and after ([fault tolerance](https://docs.langchain.com/oss/python/deepagents/fault-tolerance)). |
| **Bring your own idea** — harnesses, skills, evaluations | Same evidence bar, your own workload: see `guide/BRING_YOUR_OWN.md`. |

## Rules
- Agent-generated code runs only in your LangSmith sandbox. No web search, paid APIs or live integrations.
- The agent drafts; it never sends. A human approves anything that goes to a customer.
- Keep the model fixed while you compare before and after, unless the model is what you change.
- Do not give your agent the expected tiers (`expected/`) or hard-code answers: judges look at the trace.

## Judged on
- **Tool use and the steps it takes** — is the path in the trace sensible, and did your change improve it?
- **Reliability** — does it recover when things go wrong, and does it still get the work right?
- **Creativity** — how far you pushed the harness.

A working demo beats a perfect pitch. A technique counts only if your trace or numbers show what it changed. Judges visit every table in the final 30 minutes: that visit is your demo. At 8:30 the results; the winning team may be asked to show its demo (format may still change).
