# Deep Agents Hackathon — Hamburg

Start from a working [Deep Agent](https://docs.langchain.com/oss/python/deepagents/overview) and a realistic workload (a bank's complaint desk), then make the harness better: cheaper, longer-lasting, more skilled, safer, provable or more reliable. Inspect every step in LangSmith and show the difference with numbers and traces. **The challenge and tracks: [`packs/d-complaint-desk/BRIEF.md`](packs/d-complaint-desk/BRIEF.md).**

## Start here
```bash
git clone https://github.com/CentralLT/deep-agents-hackathon-hamburg.git
cd deep-agents-hackathon-hamburg
uv sync                                   # Python 3.13 + the tested package versions in .venv
cd starter && cp .env.example .env        # add your LangSmith key and a model key
uv run python smoke_test.py --live        # ends with ALL CHECKS PASSED
uv run langgraph dev                      # then open Studio in Chrome
```
The full walkthrough (keys, Studio, getting your files, finding traces, cleanup) is **[`starter/QUICKSTART.md`](starter/QUICKSTART.md)**, about 15 minutes.

## What's in this repo
```
pyproject.toml, uv.lock     the Python environment (`uv sync`)
starter/                    the agent you edit and run
  QUICKSTART.md             one page: install, warm up, Studio, files, trace, cleanup
  graph.py, langgraph.json  the agent for LangSmith Studio (`langgraph dev`)
  prompts/system.md         the system prompt your team customises
  sandbox_setup.py          your personal LangSmith sandbox (all agent code runs there)
  agent.py                  terminal fallback: same agent, same sandbox
  score.py                  score a run: expected tiers, draft rules, time, tokens, steps
  make_dataset.py           optional: the tests as a LangSmith dataset
  pull_outputs.py, cleanup.py, smoke_test.py, requirements.txt, .env.example
packs/d-complaint-desk/     BRIEF (challenge and tracks) and the workload: DATA_DICTIONARY, DELIVERABLE_SPEC, TEST_CASES,
                            tests/{normal, missing-info, messy, large}/, expected/, examples/approval_gate.py
guide/                      STUDIO (how to use Studio), SCHEDULE, ROLES, TROUBLESHOOTING, DEMO_TEMPLATE, BRING_YOUR_OWN
```

## What you need
- [uv](https://docs.astral.sh/uv/) (it installs Python 3.13 for you), or Python 3.11–3.13 with pip
- Your own LangSmith workspace and API key (tracing and sandboxes)
- A model API key from any provider LangChain supports (Anthropic, OpenAI, Google, …)
- Chrome (Safari blocks Studio's connection to your laptop)

## Rules
- Code the agent writes runs only in your LangSmith sandbox, never on your laptop.
- Never commit your `.env` or paste keys into prompts or input files.
- The agent drafts; a human decides. Do not add a tool that really sends anything.

## Getting updates
If the facilitator announces a fix: wait until no message is running (a pull that changes a `.py` file restarts `langgraph dev` and stops a running message), then `git pull` and `uv sync` (your own edits to `prompts/system.md` or `graph.py` may need a merge; commit them first). If you changed the test files in the sandbox, run `uv run python sandbox_setup.py` (in `starter/`) to upload them again.

## Data
Northwind Bank, its policy, product terms and all complaint texts are fictional. The structured fields (product, issue, state, channel, company response) come from the public [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/), with the company renamed and IDs and ZIP codes dropped.
