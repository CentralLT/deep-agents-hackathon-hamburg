"""The Postgres tuning agent for LangSmith Studio: a Deep Agent that tunes through guarded DB tools.

Building blocks
- `build(model, checkpointer)` is the graph: the db_tools tools, prompts/tuner.md, a state that keeps
  the decision ledger (TuningState), and a human approval before every db_commit_index.
- No sandbox: the agent has no shell, so its SQL only reaches the database through the guarded tools.
- `agent(config)` is the graph factory the server calls for every run (langgraph.json: pg_tuner),
  so edits to the prompt apply to the next message.

Check a finished run with verify_decisions.py. Needs DATABASE_URL (starter/.env).
"""
from pathlib import Path

from deepagents import create_deep_agent
from langchain_core.runnables import RunnableConfig

from db_tools import DB_TOOLS, TuningState
from sandbox_setup import model_name

PROMPT_FILE = Path(__file__).resolve().parent / "prompts" / "tuner.md"


def build(model, checkpointer=None):
    return create_deep_agent(
        model=model,
        tools=DB_TOOLS,
        system_prompt=PROMPT_FILE.read_text(encoding="utf-8"),
        state_schema=TuningState,
        interrupt_on={"db_commit_index": True},
        checkpointer=checkpointer,
    )


def agent(config: RunnableConfig):
    return build(model_name())
