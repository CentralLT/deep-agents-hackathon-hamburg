# Optional four-person role split

Roles are a default, not a rule. Rotate if someone is stuck or idle. Teams of 2–3 combine roles (Builder + Operator, Tester + Storyteller).

| Role | Owns | Hands to the team |
|---|---|---|
| **Builder** | The harness change: `graph.py`, `prompts/system.md`, tools, middleware, skills | A version of the agent the others can run |
| **Operator** | Running the agent (Studio or `agent.py`), the sandbox, thread IDs and run names | Outputs and trace names for every run, logged in one shared note |
| **Tester** | The baseline measurement, the test cases and the answer to "is it better, and still correct?" | Before/after numbers with their traces |
| **Storyteller** | Why this track matters and the demo | The filled-in demo template and the two-minute story |

Shared rule: every change is tried on a test case and leaves a trace. No trace, no claim.
