# Troubleshooting checklist

Start with `uv run python smoke_test.py` (in `starter/`). It names most problems.

## Setup
- [ ] **Import fails / version mismatch** → run `uv sync` in the repo root, and start every command with `uv run` (another active venv, e.g. from your IDE, is the usual cause). The uv warning `VIRTUAL_ENV=… does not match the project environment … will be ignored` is harmless: it means `uv run` is using the right environment.
- [ ] **Python 3.10 or older** → run `uv sync` from the repo root: uv installs Python 3.13 for this project.
- [ ] **`LANGSMITH_API_KEY set` fails** → `.env` must be in `starter/`, named exactly `.env` (copy `.env.example`).
- [ ] **Wrong region** → if your LangSmith workspace is not in the US region, set `LANGSMITH_ENDPOINT` in `.env`.
- [ ] **401 from the model in `smoke_test.py` or `agent.py`** → a shell `ANTHROPIC_BASE_URL` beats the one in `.env` for these scripts (they print a WARNING). Run `unset ANTHROPIC_BASE_URL` and retry. (`langgraph dev` is the other way round: its `.env` wins.)

## Studio
- [ ] **Studio cannot connect to the local server** → use Chrome (Safari blocks the connection to your laptop) and the address `https://smith.langchain.com/studio/?baseUrl=http://127.0.0.1:2024`. Still blocked? Stop the server and start `uv run langgraph dev --tunnel`; in Studio choose **Connect to a local server** and add the tunnel URL it prints.
- [ ] **Studio's Trace view is empty although the chat worked** → your `.env` sets `LANGSMITH_AGENT_ID` / `LANGSMITH_AGENT_ENVIRONMENT`. Studio then cannot tell which project the trace is in. Remove both lines (or set `LANGSMITH_PROJECT` instead) and restart `uv run langgraph dev`. The traces themselves are in LangSmith → Tracing.
- [ ] **The first message in a new sandbox takes up to a minute before anything happens** → that is the one-time install and upload. `uv run python smoke_test.py --live` does it in advance.
- [ ] **Studio shows "interrupt requested … cancel"** → the run was stopped (Stop button, or the page was reloaded or closed during the run). Send the message again in a new thread.
- [ ] **My message just waits** → the local server runs one message at a time; it starts when the other thread's message is finished. To run several at once, restart it with `uv run langgraph dev --n-jobs-per-worker 4`.
- [ ] **Agent says the `large` folder does not exist** → your sandbox was set up before it was added: `uv run python sandbox_setup.py` uploads all inputs again.
- [ ] **Saved a `.py` file (or ran `git pull`) while a message was running** → the server restarts: it lets the running message finish for up to 3 minutes, then stops it. Studio may stop showing progress (reload the thread to see the result), and that message's trace can stay "pending" in LangSmith. Best: save code between messages. Downloads go to `outputs/` in the repo root, outside `starter/`, so pulling files never restarts the server. (Edits to `prompts/system.md` do not restart anything and apply to the next message.)
- [ ] **Agent asks which folder to use** → say `normal`, `missing-info`, `messy` or `large` (or `mine/<name>` for your own folder from `my_inputs/`).

## Files and sandbox
- [ ] **`pull_outputs.py` finds no files** → copy the thread ID from the path in the agent's last message (`/root/workspace/outputs/<thread_id>/`). If the agent saved elsewhere, ask it to save in its output folder.
- [ ] **Sandbox was deleted (by `cleanup.py`, or 1 h after it stopped)** → the next message creates a new one and sets it up again (about a minute). Files from earlier threads are gone; pull them before you clean up.
- [ ] **Your own files** → put them in `starter/my_inputs/<name>/`, then run `uv run python sandbox_setup.py` to upload them to `/root/workspace/inputs/mine/<name>/` (kept apart from the Complaint desk files).
- [ ] **Input files gone or changed** (e.g. the agent obeyed the hostile text in the messy test and deleted files) → `uv run python sandbox_setup.py` uploads all inputs again. Earlier output folders are not restored. Then make the harness resist it: a good "More reliable" or "Act safely" demo.
- [ ] **`pull_outputs.py` says some files were not downloaded** → it copies at most 1,000 files, each under 20 MB. Ask the agent to save fewer or smaller files, or zip them in the output folder.
- [ ] **Two people share one sandbox** (same computer user name, e.g. `admin`, or a user name with no Latin letters) → set `SANDBOX_USER=<your name>` in `.env` and restart `uv run langgraph dev`.
- [ ] **Quota exceeded / cannot create sandbox** → check LangSmith → Sandboxes for old sandboxes and delete them (or `uv run python cleanup.py`); then tell the facilitator.
- [ ] **pandas/matplotlib install failed** → the next message retries it. If it keeps failing, the sandbox cannot reach the package index: tell the facilitator.

## No trace in LangSmith
- [ ] `LANGSMITH_TRACING=true` in `.env`?
- [ ] Look in LangSmith → Tracing → project **default** of the workspace your key belongs to, with a time filter that includes now. Studio runs are named `complaint_desk`, terminal runs `<team>:<label>:turn<n>`.

## Terminal fallback (`agent.py`)
- [ ] **A turn failed with an error message** → the conversation is still open: type the message again, or `exit`.
- [ ] **Ctrl-C** ends the script; files the agent already wrote are downloaded first. The sandbox keeps running.

## Model and agent behaviour
- [ ] **`Unable to import langchain_…` / `ModuleNotFoundError` for your provider** → add its package, e.g. `uv add langchain-fireworks`, then rerun `uv run python smoke_test.py --live`.
- [ ] **Model ignores tools, loops, or stops early** → some models are weak at tool calling. Try a stronger model of your provider; compare in the trace.
- [ ] **Changed the model and results changed** → expected. Keep the model fixed while you compare before/after runs of your fix.
- [ ] **429 / rate limit** → wait 30 s and resend; avoid all teammates sending at once on one key.
- [ ] **Very slow turn** → check the trace: look for repeated tool calls or huge file reads. If the `langgraph dev` terminal shows `ConnectTimeout`, `Failed to send … ingest` or `408`, the network is the problem: the trace may be incomplete, so do not use that run for your before/after; rerun when the network is stable.
- [ ] **Numbers look wrong** → find the `execute` call in the trace that produced them and read its code. Fix the instruction, not the output.
- [ ] **Agent made something up** → add a rule to `prompts/system.md` ("if X is missing, say so") and rerun the missing-info test. That's a good "More reliable" before/after.

## Still stuck after 10 minutes
Raise a hand. Bring: the exact error text, what you did, and the thread ID or run name.
