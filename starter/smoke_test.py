"""Check your setup.

    uv run python smoke_test.py          # offline: keys, packages, langgraph.json, input files (free)
    uv run python smoke_test.py --live   # also: get or create your sandbox, set it up, one model call

The live test leaves your sandbox running (it is the one Studio will use), so your first
message in Studio does not have to wait for the one-time setup.
"""
import importlib
import json
import os
import sys
import uuid
from pathlib import Path

from sandbox_setup import HERE, PACK_TESTS, TESTS, load_env, model_name, sandbox_name, trace_location

failures = 0

# provider prefix of DEEPAGENT_MODEL -> (python package, key variables: any one is enough)
PROVIDERS = {
    "anthropic": ("langchain_anthropic", ["ANTHROPIC_API_KEY"]),
    "openai": ("langchain_openai", ["OPENAI_API_KEY"]),
    "google_genai": ("langchain_google_genai", ["GOOGLE_API_KEY", "GEMINI_API_KEY"]),
    "openrouter": ("langchain_openrouter", ["OPENROUTER_API_KEY"]),
    "fireworks": ("langchain_fireworks", ["FIREWORKS_API_KEY"]),
    "groq": ("langchain_groq", ["GROQ_API_KEY"]),
    "mistralai": ("langchain_mistralai", ["MISTRAL_API_KEY"]),
    "ollama": ("langchain_ollama", []),          # local model server, no key
}


def check(ok: bool, text: str) -> None:
    global failures
    failures += not ok
    print(("PASS " if ok else "FAIL ") + text)


def offline() -> None:
    check(sys.version_info >= (3, 11), f"Python {sys.version.split()[0]} (need 3.11+)")
    for module in ("deepagents", "langsmith.sandbox", "langgraph_api", "langgraph_sdk.runtime"):
        try:
            importlib.import_module(module)
            check(True, f"import {module}")
        except ImportError as exc:
            check(False, f"import {module}: {exc} (run `uv sync` in the repo root, then use `uv run`)")
    check(bool(os.environ.get("LANGSMITH_API_KEY")), "LANGSMITH_API_KEY set (in .env)")
    provider = model_name().split(":")[0] if ":" in model_name() else ""
    check(bool(provider), f"DEEPAGENT_MODEL is 'provider:model' (got {model_name()!r})")
    if provider in PROVIDERS:
        package, keys = PROVIDERS[provider]
        try:
            importlib.import_module(package)
            check(True, f"import {package} (for {provider})")
        except ImportError:
            check(False, f"import {package}: run `uv add {package.replace('_', '-')}`")
        if keys:
            check(any(os.environ.get(k) for k in keys), f"{' or '.join(keys)} set (model {model_name()})")
    elif provider:
        print(f"NOTE provider {provider!r} is not in this script's list: install its langchain "
              "package and set its key yourself; `--live` makes one model call to check it.")
    check(os.environ.get("LANGSMITH_TRACING", "").lower() == "true", "LANGSMITH_TRACING=true")
    try:
        config = json.loads((HERE / "langgraph.json").read_text())
        graph_file = config["graphs"]["complaint_desk"].split(":")[0]
        check((HERE / graph_file).exists() and (HERE / config["env"]).exists(),
              "langgraph.json valid, graph.py and .env found")
    except (OSError, KeyError, ValueError) as exc:
        check(False, f"langgraph.json: {exc}")
    for test in TESTS:
        names = sorted(p.name for p in (PACK_TESTS / test).glob("*") if p.is_file())
        check("complaints.csv" in names, f"inputs {test}: {', '.join(names) or 'missing'}")
        check((PACK_TESTS.parent / "expected" / f"{test}.csv").exists(), f"expected tiers for {test} (score.py)")
    check("{output_dir}" in (HERE / "prompts" / "system.md").read_text(),
          "prompts/system.md has the {output_dir} placeholder")


def live() -> None:
    from deepagents.backends.langsmith import LangSmithSandbox
    from langchain.chat_models import init_chat_model
    from langchain_core.tracers.langchain import wait_for_all_tracers

    from sandbox_setup import ensure_setup, get_or_create_sandbox

    backend = LangSmithSandbox(sandbox=get_or_create_sandbox())
    check(True, f"sandbox {backend.id} is ready")
    ran = ensure_setup(backend)
    result = backend.execute("python3 -c 'import pandas, matplotlib; print(pandas.__version__)' "
                             "&& ls /root/workspace/inputs")
    check(result.exit_code == 0, f"setup {'ran now' if ran else 'was already done'}: "
          f"{' '.join((result.output or '').split())}")
    run_id = uuid.uuid4()
    reply = init_chat_model(model_name()).invoke(
        "Reply with the single word OK.", {"run_name": "smoke-test", "run_id": run_id})
    check("OK" in reply.text.upper(), f"model {model_name()} replied {reply.text.strip()[:40]!r}")
    wait_for_all_tracers()
    print(f"     Trace: {trace_location()}, run 'smoke-test' (run ID {run_id}).")
    print(f"     Your sandbox {sandbox_name()} stays up; it stops by itself when idle.")


if __name__ == "__main__":
    load_env()
    offline()
    if "--live" in sys.argv and not failures:
        live()
    print("\nALL CHECKS PASSED" if not failures else f"\n{failures} CHECK(S) FAILED")
    sys.exit(1 if failures else 0)
