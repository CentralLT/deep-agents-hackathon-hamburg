# Deep Agents Hackathon — Hamburg

Build a [Deep Agent](https://docs.langchain.com/oss/python/deepagents/overview) that turns a bank's complaint export into a decision-ready Monday briefing, inspect every step in LangSmith, and improve one weakness you find by testing.

## Start here
```bash
git clone https://github.com/CentralLT/deep-agents-hackathon-hamburg.git
cd deep-agents-hackathon-hamburg
```
Then follow **[`starter/QUICKSTART.md`](starter/QUICKSTART.md)** (about 15 minutes: install, keys, smoke test, LangSmith Studio).

## What's in this repo
```
starter/                    the agent you edit and run
  QUICKSTART.md             one page: install, warm up, Studio, files, trace, cleanup
  graph.py, langgraph.json  the agent for LangSmith Studio (`langgraph dev`)
  prompts/system.md         the system prompt your team customises
  sandbox_setup.py          your personal LangSmith sandbox (all agent code runs there)
  agent.py                  terminal fallback: same agent, same sandbox
  pull_outputs.py, cleanup.py, smoke_test.py, requirements.txt, .env.example
packs/d-complaint-desk/     the case: BRIEF, DATA_DICTIONARY, DELIVERABLE_SPEC, TEST_CASES,
                            tests/{normal, missing-info, messy}/, examples/approval_gate.py
guide/                      SCHEDULE, ROLES, TROUBLESHOOTING, DEMO_TEMPLATE, BRING_YOUR_OWN
```

## What you need
- Python 3.11+ and [uv](https://docs.astral.sh/uv/)
- Your own LangSmith workspace and API key (tracing and sandboxes)
- A model API key from any provider LangChain supports (Anthropic, OpenAI, Google, …)
- Chrome (Safari blocks Studio's connection to your laptop)

## Rules
- Code the agent writes runs only in your LangSmith sandbox, never on your laptop.
- Never commit your `.env` or paste keys into prompts or input files.
- The agent drafts; a human decides. Do not add a tool that really sends anything.

## Getting updates
If the facilitator announces a fix: `git pull` (your own edits to `prompts/system.md` or `graph.py` may need a merge; commit them first). If you changed the test files in the sandbox, run `python sandbox_setup.py` to upload them again.

## Data
Northwind Bank, its policy, product terms and all complaint texts are fictional. The structured fields (product, issue, state, channel, company response) come from the public [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/), with the company renamed and IDs and ZIP codes dropped.
