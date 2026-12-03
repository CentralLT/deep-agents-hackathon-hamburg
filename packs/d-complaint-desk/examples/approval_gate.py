"""Optional building block: pause the agent before a side-effecting tool runs.

Shows only the mechanism (a `send_reply` tool behind `interrupt_on`, a checkpointer, a resume),
not a solution to the complaint desk. Docs: https://docs.langchain.com/oss/python/deepagents/human-in-the-loop
Run from the repo root (keys come from the environment):
  uv run --env-file starter/.env python packs/d-complaint-desk/examples/approval_gate.py
"""
import os

from deepagents import create_deep_agent
from langchain_core.tools import tool
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import Command

OUTBOX = []  # stands in for a mail system: nothing is ever really sent


@tool
def send_reply(complaint_id: str, text: str) -> str:
    """Send a reply to the customer of a complaint."""
    OUTBOX.append((complaint_id, text))
    return f"Reply for {complaint_id} sent."


agent = create_deep_agent(
    model=os.environ.get("DEEPAGENT_MODEL", "anthropic:claude-sonnet-5"),   # same model as your agent
    tools=[send_reply],
    system_prompt="You are a care agent. Replies go out only through send_reply.",
    interrupt_on={"send_reply": True},          # approve / edit / reject allowed
    checkpointer=InMemorySaver(),               # required to pause and resume
)
config = {"configurable": {"thread_id": "approval-demo"}}

result = agent.invoke(
    {"messages": [("user", "Write one short reply to complaint NW-0001 (card charged twice) and send it.")]},
    config,
)
while result.get("__interrupt__"):
    # One pause can hold several tool calls (e.g. two send_reply calls in one turn):
    # give one decision per request, in the same order.
    decisions = []
    for request in result["__interrupt__"][0].value["action_requests"]:
        print(f"\nPAUSED before {request['name']}: {request['args']}")
        answer = input("approve / reject? ").strip().lower()
        decisions.append({"type": "approve"} if answer == "approve"
                         else {"type": "reject", "message": "Not approved."})
    result = agent.invoke(Command(resume={"decisions": decisions}), config)

print("\nOUTBOX:", OUTBOX)
print("AGENT:", result["messages"][-1].text)
