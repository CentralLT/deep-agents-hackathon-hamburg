# Two-hour hackathon schedule

| Time | Block | Goal by the end of the block |
|---|---|---|
| 0:00–0:15 | **Set up** | Everyone has run `smoke_test.py --live` or is pairing with someone who has. Studio open, one trace found. |
| 0:15–0:35 | **Baseline and track** | Run the unchanged agent on the `missing-info` test with the **baseline request** from `TEST_CASES.md` (word for word), then `score.py <thread_id> missing-info --trace`: note tier accuracy, time, tokens and model calls. One person runs the measurements, so the team does not hit the model's rate limit. Pick **one** track from the brief (or your own idea, see `BRING_YOUR_OWN.md`) and decide what number or trace will show your improvement. |
| 0:35–1:30 | **Build and measure** | Change the harness. Rerun the same test with the same request after each change and keep the traces. Small working steps beat one big change. |
| 1:30–2:00 | **Judges circulate** | Keep a working version running. Judges come to your table: show the before/after numbers and traces (`DEMO_TEMPLATE.md`). Fix only what breaks. |

**Judges visit every table in the final 30 minutes: that visit is your demo. At 8:30 the results; the winning team may be asked to show its demo (format may still change).**

Facilitator check-ins at 0:15, 0:35 and 1:00. If you are blocked for more than 10 minutes, ask.

**Scope rule:** one working, measured improvement beats several half-finished ones. A technique (subagents, skills, middleware, memory) earns points only when the trace or numbers show what it changed.
