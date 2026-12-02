# Optional four-person role split

Roles are a default, not a rule. Rotate if someone is stuck or idle. Teams of 2–3 combine roles (Builder + Operator, Tester + Storyteller).

| Role | Owns | Hands to the team |
|---|---|---|
| **Builder** | `prompts/system.md`, any small tool or check you add | A version of the agent the others can run |
| **Operator** | Running the agent (Studio or `agent.py`), the sandbox, thread IDs and run names | Outputs and trace names for every run, logged in one shared note |
| **Tester** | The three test cases and the answer to "is this correct?" | A short list: what failed, in which trace, and the weakness to fix |
| **Storyteller** | The deliverable from the user's point of view, and the demo | The filled-in demo template and the two-minute story |

Shared rule: every change is tried on a test case and leaves a trace. No trace, no claim.
