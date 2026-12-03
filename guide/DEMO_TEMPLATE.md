# Two-minute team demo

You show this at your table when the judges visit (final 30 minutes). At 8:30 the winning team may be asked to show it again to everyone.

**Team:** ______  **Track:** ______  **Workload:** Complaint desk / own idea

| Time | Show | Fill in |
|---|---|---|
| 0:00–0:20 | **The problem** | Which weakness of the baseline harness did you go after, and why does it matter? |
| 0:20–0:50 | **What you changed** | Prompt / tool / middleware / subagent / skill / eval: ______ (one sentence on how it works) |
| 0:50–1:30 | **Before and after** | Same test, same request. Before: trace ______ , number ______ . After: trace ______ , number ______ (e.g. from `score.py … --trace`: tier accuracy, tokens, time, model calls). The step in the trace that shows the difference: ______ |
| 1:30–1:50 | **Does it still work?** | Tier accuracy or another check after your change: ______ . What happens when something goes wrong: ______ |
| 1:50–2:00 | **What's still weak** | One honest sentence. |

**Judged on:** tool use and the steps it takes (a sensible path in the trace, improved by your change), reliability (recovers when things go wrong, still gets the work right), creativity (how far you pushed the harness). A working demo beats a perfect pitch. Open both traces and your numbers in tabs before the judges come.
