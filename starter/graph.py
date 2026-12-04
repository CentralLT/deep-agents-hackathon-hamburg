"""Your Deep Agent for LangSmith Studio.

`langgraph dev` starts a local Agent Server; Studio (in the browser) talks to it. langgraph.json
points the server at `agent()` below, a graph factory: the server calls it for every run, so
- edits to prompts/system.md apply to the next message (no restart needed);
- it finds your personal sandbox by name (it never creates a second one) and recreates it if it
  was deleted;
- threads (conversations) and their history are kept by the server, so no checkpointer here.
Tracing: every run is traced to LangSmith (LANGSMITH_TRACING=true in .env).
"""
import asyncio
from pathlib import Path

from deepagents import create_deep_agent                     # the agent harness
from deepagents.backends.langsmith import LangSmithSandbox    # sandbox = file system + shell
from langchain_core.runnables import RunnableConfig
from langgraph_sdk.runtime import ServerRuntime

from db_tools import DB_TOOLS, TuningState
from sandbox_setup import INPUTS, OUTPUTS, ensure_setup, get_or_create_sandbox, model_name

PROMPT_FILE = Path(__file__).resolve().parent / "prompts" / "system.md"


def system_prompt(thread_id: str) -> str:
    """The system prompt, with this conversation's own output folder filled in."""
    text = PROMPT_FILE.read_text(encoding="utf-8")
    return text.replace("{input_dir}", INPUTS).replace("{output_dir}", f"{OUTPUTS}/{thread_id}")


async def agent(config: RunnableConfig, runtime: ServerRuntime):
    thread_id = config.get("configurable", {}).get("thread_id", "no-thread")
    if runtime.execution_runtime is None:
        # Studio is only reading the graph's shape or a thread's history: same agent, no sandbox.
        return create_deep_agent(model=model_name(), system_prompt=system_prompt(thread_id))
    # SandboxClient is synchronous; to_thread keeps the server's event loop free while it waits.
    sandbox = await asyncio.to_thread(get_or_create_sandbox)
    backend = LangSmithSandbox(sandbox=sandbox)
    await asyncio.to_thread(ensure_setup, backend)            # no-op once the sandbox is set up
    return create_deep_agent(
        model=model_name(),                                   # DEEPAGENT_MODEL in .env, or the default
        system_prompt=system_prompt(thread_id),
        backend=backend,                                      # gives the agent file tools + `execute`
        tools=DB_TOOLS,                                       # DB tuning tools (db_tools.py)
        state_schema=TuningState,                             # decision ledger in agent state
        interrupt_on={"db_commit_index": True},               # a human approves every commit
    )


def _upload_pg_run(backend):
    """Retired: the team harness (db_tools.py) talks to Neon directly from the server process.
    Kept as no-op so nothing that still imports it breaks."""
