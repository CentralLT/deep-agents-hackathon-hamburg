# Quickstart

You need Python 3.11–3.13 (uv fetches 3.13 for you), [uv](https://docs.astral.sh/uv/), Chrome, your LangSmith API key (Settings → API Keys) and a model key from any provider (Anthropic, OpenAI, Google, …). Set `DEEPAGENT_MODEL=provider:model` and that provider's key in `.env`; the examples there show how. Use a model with strong tool calling: a full Complaint desk run is about 30 model calls and roughly 1 M tokens, so check your cost.

**1. Install** (from the repo root)
```bash
uv sync                                  # creates .venv with the tested versions (uv.lock); fetches Python 3.13 if needed
cd starter && cp .env.example .env       # then fill in your keys
```
Run every command below in `starter/`, prefixed with `uv run`: it always uses this project's `.venv`, even if your terminal or IDE has another environment active. No need to activate anything. (Without uv: create and activate a venv, run `pip install -r starter/requirements.txt` from the repo root, and drop the `uv run`.)

**2. Check and warm up** — `uv run python smoke_test.py --live` ends with `ALL CHECKS PASSED`. It creates your personal sandbox `hackathon-<your user name>` (a cloud VM where all agent code runs), installs pandas and matplotlib there and uploads the four Complaint desk tests to `/root/workspace/inputs/{normal,missing-info,messy,large}/`. First time: under a minute.

**3. Start the agent server** (first time in Studio? read `guide/STUDIO.md`, one page) — `uv run langgraph dev` (in `starter/`; leave it running). Open Studio **in Chrome**: `https://smith.langchain.com/studio/?baseUrl=http://127.0.0.1:2024` (Safari blocks the connection to your laptop; if your browser does too, use `uv run langgraph dev --tunnel`; in Studio choose **Connect to a local server** and add the tunnel URL it prints).

**4. Chat** — pick the `complaint_desk` assistant, start a new thread and say which test folder to use, e.g. "Use the missing-info folder. …" followed by the **baseline request** from `packs/d-complaint-desk/TEST_CASES.md` (word for word, so `score.py` finds `triage.csv` and `drafts/`). Each thread is one conversation with its own output folder; follow-up messages go in the same thread. The server runs one message at a time (a second thread waits); to run several, start it with `uv run langgraph dev --n-jobs-per-worker 4`. Edits to `prompts/system.md` apply to the next message; saving a `.py` file restarts the server, so save code between messages.

**5. Get the files** — the agent's last message lists its files under `/root/workspace/outputs/<thread_id>/`. Copy that ID and run `uv run python pull_outputs.py <thread_id>`; files land in `outputs/<thread_id>/` in the repo root (outside `starter/`, so the server never restarts because of them). Score them: `uv run python score.py <thread_id> <test> --trace` (tier accuracy, draft rules, time, tokens and steps from the trace).

**6. Find the trace** — LangSmith → **Tracing** → project **default**. Studio runs are named `complaint_desk` (the thread ID is in the run's metadata); the smoke test's run is `smoke-test`. Open one to see every model call and tool call (`execute`, `write_file`, …).

**7. At the end** — pull the files you want to keep, then `uv run python cleanup.py` deletes your own sandbox (teammates' sandboxes are left alone). (Otherwise it stops after 15 idle minutes, keeps its files, wakes up on the next message, and is deleted one hour after it stopped.)

**No Studio?** Terminal fallback, same agent and sandbox: `uv run python agent.py --inputs-test normal --label normal` (add `--task-file my_task.md` or type at `you>`; `exit` ends). Files land in `outputs/<time>-<label>/` (repo root), runs are named `<team>:<label>:turn<n>`.

## Safety rules
- Code the agent writes runs only in your sandbox. Do not copy it out and run it on your laptop.
- Never put API keys in prompts, input files or the sandbox.
- The agent drafts, a human decides. Nothing is really sent: do not add a tool that sends anything to a customer.
