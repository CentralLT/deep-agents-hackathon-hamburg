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

from pg_tools import make_pg_tools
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
    # upload the harness core so the sandbox always runs the current version
    await asyncio.to_thread(_upload_pg_run, backend)
    return create_deep_agent(
        model=model_name(),                                   # DEEPAGENT_MODEL in .env, or the default
        system_prompt=system_prompt(thread_id),
        backend=backend,                                      # gives the agent file tools + `execute`
        tools=make_pg_tools(backend),                         # DB tuning tools, run in the sandbox
        interrupt_on={"apply_change": True},                  # human approves before anything is applied
    )


def _upload_pg_run(backend):
    """Upload starter/pg_run.py into the sandbox so tools and the sandbox share one copy."""
    try:
        data = PROMPT_FILE.parent.parent.joinpath("pg_run.py").read_bytes()
        files = [("/root/workspace/pg_run.py", data)]
        env = PROMPT_FILE.parent.joinpath(".env")
        if env.exists():
            import re as _re
            m = _re.search(r"^NEON_DB_URL=(.+)$", env.read_text(encoding="utf-8"), _re.M)
            if m:
                # outside the agent workspace, 600 perms; residual: the sandbox user is root
                files.append(("/root/pg_run.env", f"NEON_DB_URL={m.group(1).strip()}\n".encode()))
        backend.upload_files(files)
        backend.execute("chmod 600 /root/pg_run.env 2>/dev/null")
    except Exception as exc:  # noqa: BLE001 - never block the agent on this
        print("WARNING: could not upload pg_run.py:", exc)
