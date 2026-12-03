# Using LangSmith Studio

**What it is.** Studio is LangSmith's web UI for an agent that runs on your own laptop. `uv run langgraph dev` (in `starter/`) starts a local Agent Server with your agent from `graph.py`; Studio in the browser talks to it. Nothing is deployed. The code your agent writes still runs only in your LangSmith sandbox.

## Open it
1. In `starter/`: `uv run langgraph dev`. Leave it running; its terminal shows errors if something breaks.
2. In **Chrome**: `https://smith.langchain.com/studio/?baseUrl=http://127.0.0.1:2024` (Safari blocks the connection to your laptop; if your browser does too, use `uv run langgraph dev --tunnel` and the URL it prints).
3. Pick the assistant **`complaint_desk`**.

## What you see
- **Chat** and **Graph** views. Chat is a conversation; Graph shows the agent's structure. Use whichever you like; both send messages to the same agent.
- A side panel with **Interact** (send messages, see the reply and every tool call as it streams: `ls`, `read_file`, `execute`, `write_file`, …) and **Trace** (the full trace of a run: every model call and tool call with inputs, outputs, tokens and time).
- A **thread list**. One thread = one conversation with its own memory and its own output folder in your sandbox.

## How to work in it
- **New thread per test.** Start with the folder: *"Use the messy folder. <your request>"*. Keep the request identical across tests (see `packs/d-complaint-desk/TEST_CASES.md`).
- **Follow-ups go in the same thread** ("Shorten the briefing to one page"); the agent remembers the conversation and writes to the same folder.
- **Change the agent:** edit `prompts/system.md` and send your next message; no restart needed. Saving `graph.py` (or any `.py` file) restarts the server: it finishes a running message first (up to 3 minutes). Start a new thread to compare before and after cleanly.
- **One message at a time.** A second thread waits until the first message is done. To run several at once: `uv run langgraph dev --n-jobs-per-worker 4`.

## Get your files and traces
- **Thread ID:** the agent's last message lists its files under `/root/workspace/outputs/<thread_id>/`. *Check in your Studio:* the thread list and the page URL may also show it.
- **Files:** `uv run python pull_outputs.py <thread_id>` → `outputs/<thread_id>/` in the repo root. Score: `uv run python score.py <thread_id> <test> --trace`.
- **Traces:** in Studio's **Trace** panel, or in LangSmith → **Tracing** → project **default** (runs named `complaint_desk`, thread ID in the metadata). Open two traces side by side for your before/after evidence.
- Trace panel empty but the chat worked? See `TROUBLESHOOTING.md` (an agent ID in `.env`).

## Approval gate (optional)
If you add a tool behind `interrupt_on` (see `packs/d-complaint-desk/examples/approval_gate.py`), the run **pauses** before that tool and Studio asks you to decide: approve, edit, reject (or respond). Your decision resumes the same thread. In `graph.py` do not add a checkpointer (the example script needs one, the server already provides it). *Check in your Studio* how the buttons look before you demo it.
