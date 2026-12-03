# Bring your own idea

Same starter, demo format and judging as the Complaint desk tracks: you improve a harness (or skills, or evaluations) and show before/after numbers and traces, on your own workload. Show a facilitator these answers within the first 15 minutes:

| **User** · **Decision or job** | Who uses the output, and what will they do differently? |
|---|---|
| **Inputs** · **Deliverable** | Which files does the agent read, which does it save? |
| **What "correct" means** | How will you check a number, claim or verdict? |
| **Three tests** | Folders `normal`, `missing-info`, `messy` in `starter/my_inputs/`; upload with `uv run python sandbox_setup.py`. They land in `/root/workspace/inputs/mine/`, apart from the Complaint desk files: say "Use the mine/normal folder. …". Change the intro of `prompts/system.md` to your case. `my_inputs/` is not ignored by git, so your team can commit and share it: synthetic data only. |

**Rules:** synthetic or public data only (no customer, personal or confidential data, no credentials). Fits in two hours: no live integrations, logins, web search or frontend. The agent produces files; it never sends, posts or buys. Same evidence bar: a measured before/after with both traces.
