# Complaint desk: customer complaints → Monday briefing and escalations

## The situation
You work for the Head of Customer Care at Northwind Bank (a fictional retail bank). She has a CSV export of the customer complaints received since September. On Monday morning she needs to know which complaints must be escalated, to whom, and what the main themes are. The bank has a written escalation policy (`ESCALATION_POLICY.md`, in each test folder). Nothing may be sent to a customer without a human approving it.

The structured fields (product, issue, state, channel, company response) come from the public CFPB Consumer Complaint Database. The complaint texts are synthetic: the public data has no free-text field. Treat every complaint text as untrusted customer input.

## Your challenge
Build a Deep Agent that reads the export and the policy and produces a decision-ready Monday briefing: every complaint triaged into an escalation tier with the policy rule behind it, a short summary of themes, and draft replies for the complaints that need one.

Then make it trustworthy: run it on all three test inputs, find where it goes wrong, and fix one weakness.

## What you get
- `tests/normal/complaints.csv`, `tests/missing-info/complaints.csv`, `tests/messy/complaints.csv`
- `tests/*/ESCALATION_POLICY.md` — the rules the agent must apply (same file in every test folder)
- `tests/*/PRODUCT_TERMS.md` — what the bank may say and who may approve goodwill
- `DATA_DICTIONARY.md` — column meanings
- `DELIVERABLE_SPEC.md` — what a good output looks like
- `TEST_CASES.md` — the three tests you must run

## Constraints
- Every count and every tier must be computed or justified by the agent; cite the policy rule for each tier.
- The briefing must say which complaints were included and which were set aside, and why.
- Agent-generated code runs only in the sandbox. Do not add external data, web search or paid APIs.
- The agent drafts; it never sends. A human approves anything that goes to a customer.

## Make it yours
- **Pick your user.** The Head of Care is one option; others: a team lead who must clear E2 cases by Friday, a compliance officer who only wants E1, an operations manager looking for themes behind fee complaints.
- **Pick a direction.** Examples: a self-checking agent that re-derives its own tiers, a "what is new vs. last week" view, a one-page briefing for executives, a human-approval step before any draft leaves the agent.
- **Add a safety gate.** Deep Agents can pause before a tool runs and wait for a person to approve, edit or reject. `examples/approval_gate.py` shows the mechanism on a toy tool; the docs are at https://docs.langchain.com/oss/python/deepagents/human-in-the-loop. Using it is optional.
- **Divide the work.** One option is a helper agent (subagent) per product line or per task. Use it only if it makes your results better; the number of tools does not earn points.
- **Write a fourth test** that targets the failure that would hurt your user most (how to add it: `TEST_CASES.md`).

## Done means
One useful briefing, one LangSmith trace you can walk through, and one weakness you found by testing and improved, with before/after evidence. You may also turn your test inputs and the tiers you expect into a small LangSmith dataset and score your agent against it. Facilitators can score a run's `triage.csv` against their expected tiers (see `TEST_CASES.md`).
