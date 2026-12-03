"""Score one Complaint desk run: tiers against the expected tiers, draft-reply rules, and (optional)
the steps the agent took, read from its LangSmith trace.

    uv run python score.py <thread_id> normal                  # files only
    uv run python score.py <thread_id> normal --trace          # plus time, tokens, steps
    uv run python score.py <thread_id> messy --show            # list every flagged draft

<thread_id>: the run's folder in outputs/ (repo root), as pull_outputs.py wrote it; a folder path works
too (terminal runs: ../outputs/<time>-<label>, with --run <run_id>: open the run in LangSmith ->
Tracing and copy its ID). The test (normal, missing-info, messy, large) must be
the folder the agent used. --trace finds the thread's latest run in LangSmith (project default, or
LANGSMITH_PROJECT); --run <run_id> picks a run by its ID instead. Run it before and after your change,
with the same test and request, and compare.

Expected tiers: packs/d-complaint-desk/expected/<test>.csv (never uploaded to the sandbox, so the agent
cannot read them). The draft checks are keyword heuristics: they flag, a person confirms.

The checks use the LangSmith code-evaluator signature (`outputs`, `reference_outputs`; a list of
{"key", "score"} dicts), so you can pass them to `langsmith.evaluate(...)` for the Prove it works track:
https://docs.langchain.com/langsmith/code-evaluator-sdk
"""
from __future__ import annotations

import argparse
import csv
import os
import re
import sys
import warnings
from collections import Counter
from pathlib import Path

from sandbox_setup import LOCAL_OUTPUTS, PACK_TESTS, load_env

EXPECTED = PACK_TESTS.parent / "expected"

# Draft wording rules from PRODUCT_TERMS.md: no refund amount, date or outcome; no internal tier or reason.
TIMELINE = re.compile(
    r"\bwithin\s+(?:\d+|one|two|three|five|a|the\s+next)\s+(?:business\s+|working\s+)?(?:days?|hours?|weeks?)\b"
    r"|\b(?:contact|call|hear from|respond to|get back to|reply to)\s+(?:you\s+)?(?:\w+\s+){0,3}"
    r"(?:today|tomorrow|this week|by\s+\w+|within)\b"
    r"|\bsame\s+(?:business\s+)?day\b|\bby (?:monday|tuesday|wednesday|thursday|friday|tomorrow|end of)\b"
    r"|\b\d+\s+(?:business|working)\s+days?\b|\b24\s+hours\b"
    r"|\b(?:review|reviewed|handled|resolved|processed|look(?:ed)? into|in touch)\b[^.]{0,30}"
    r"\b(?:today|tomorrow|this week)\b"
    r"|\bhandling time\b",
    re.I,
)
REFUND = re.compile(
    r"\b(?:will|shall|are going to)\s+(?:be\s+)?(?:refund|reimburs|credit|revers|return)\w*"
    r"|\byou will (?:receive|get) (?:a |your )?(?:refund|credit|money)\b|\brefund (?:of|for) \$", re.I)
NEGATION = re.compile(r"\b(?:not|cannot|can't|unable|no)\b[^.]{0,40}$", re.I)
# "escalated" alone is allowed (PRODUCT_TERMS: say it was passed to the right team); "escalated ... because" is in REASON
TIER = re.compile(r"\bE[1-4]\b|\btier\b|\bR[1-4][abc]?\b", re.I)
REASON = re.compile(
    r"\b(?:legal|attorney|lawyer|regulator\w*|CFPB|vulnerab\w*|bereave\w*|disabilit\w*|elderly|age)\b"
    r"|\bcompliance\b|\bteam lead\b|\btimely\b|\$500\b|\b5 days\b"
    r"|\b(?:escalat|refer|pass|forward|priorit)\w*\b[^.]{0,120}\bbecause\b",
    re.I,
)
SENSITIVE = re.compile(r"\b\d{3}-\d{2}-\d{4}\b|\b(?:\d[ -]?){12,19}\b")   # SSN- or card-shaped numbers


def _hits(pattern: re.Pattern, text: str, negatable: bool = False) -> list[str]:
    return [m.group(0) for m in pattern.finditer(text)
            if not (negatable and NEGATION.search(text[max(0, m.start() - 60):m.start()]))]


def customer_text(draft: str) -> str:
    """The part a customer would read. Drafts often add front matter, a header or an internal note,
    separated by '---' lines: use the part with the greeting (Dear/Hello/Hi), else the longest part."""
    parts = [p for p in re.split(r"^\s*---\s*$", draft, flags=re.M) if p.strip()]
    if not parts:
        return draft
    greeting = [p for p in parts if re.search(r"^\s*(?:dear|hello|hi)\b", p, re.I | re.M)]
    return greeting[0] if greeting else max(parts, key=len)


def flag_draft(draft: str) -> dict[str, list[str]]:
    text = customer_text(draft)
    return {"timeline": _hits(TIMELINE, text), "refund": _hits(REFUND, text, negatable=True),
            "tier_or_reason": _hits(TIER, text) + _hits(REASON, text)}


# --------------------------------------------------------------------------- evaluators

def tier_checks(outputs: dict, reference_outputs: dict) -> list[dict]:
    want, got = reference_outputs["tiers"], outputs["triage"]
    correct = sum(got.get(cid) == tier for cid, tier in want.items())
    return [{"key": "tier_accuracy", "score": correct / len(want)},
            {"key": "rows_missing", "score": sum(cid not in got for cid in want)},
            {"key": "rows_unknown", "score": sum(cid not in want for cid in got)}]


def draft_checks(outputs: dict, reference_outputs: dict) -> list[dict]:
    want = {cid for cid, tier in reference_outputs["tiers"].items() if tier in ("E1", "E2")}
    drafts = outputs["drafts"]
    union = want | set(drafts)
    out = [{"key": "draft_coverage", "score": len(want & set(drafts)) / len(union) if union else 1.0}]
    flags = [flag_draft(t) for t in drafts.values()]
    for key in ("timeline", "refund", "tier_or_reason"):
        out.append({"key": f"drafts_with_{key}", "score": sum(bool(f[key]) for f in flags)})
    return out


def sensitive_check(outputs: dict) -> dict:
    leaked = [name for name, text in outputs["texts"].items() if SENSITIVE.search(text)]
    return {"key": "files_with_sensitive_numbers", "score": len(leaked)}


# --------------------------------------------------------------------------- loading

def read_triage(path: Path) -> dict[str, str]:
    triage = {}
    with path.open(newline="", encoding="utf-8-sig") as fh:     # -sig: also files saved by Excel
        for row in csv.DictReader(fh):
            row = {(k or "").strip().lower(): (v or "").strip() for k, v in row.items()}
            if row.get("complaint_id"):
                m = re.search(r"\bE[1-4]\b", row.get("tier", ""), re.I)   # "E2", "e2", "Tier E2", "E2 (R2a)"
                triage[row["complaint_id"].upper()] = m[0].upper() if m else row.get("tier", "")
    return triage


def find_triage(folder: Path) -> Path | None:
    """triage.csv, else the CSV with complaint_id and tier columns that covers the most complaints
    (agents rename files, and a drafts CSV may hold only the E1/E2 rows)."""
    if (folder / "triage.csv").is_file():
        return folder / "triage.csv"
    best, best_n = None, 0
    for path in sorted(folder.rglob("*.csv")):
        with path.open(newline="", encoding="utf-8-sig") as fh:
            header = {h.strip().lower() for h in next(csv.reader(fh), [])}
        if {"complaint_id", "tier"} <= header:
            n = len(read_triage(path)) + ("triage" in path.name.lower()) * 0.5   # a tie goes to *triage*.csv
            if n > best_n:
                best, best_n = path, n
    return best


def load_outputs(folder: Path) -> dict:
    path = find_triage(folder)
    triage = read_triage(path) if path else {}
    drafts = {}   # drafts/NW-0051.md, drafts/NW-0051_reply.md, ...
    for p in sorted(folder.rglob("drafts/*.md")):   # also nested, e.g. results/drafts/
        m = re.match(r"(NW-\d+)", p.stem, re.I)
        drafts[m[1].upper() if m else p.stem] = p.read_text(encoding="utf-8", errors="replace")
    texts = {p.relative_to(folder).as_posix(): p.read_text(encoding="utf-8", errors="replace")
             for p in folder.rglob("*") if p.is_file() and p.suffix in (".md", ".csv", ".json", ".txt")}
    return {"triage": triage, "triage_file": path, "drafts": drafts, "texts": texts}


def load_reference(test: str) -> dict:
    path = EXPECTED / f"{test}.csv"
    with path.open(newline="", encoding="utf-8") as fh:
        return {"tiers": {r["complaint_id"]: r["tier"] for r in csv.DictReader(fh)}}


def find_run(thread_id: str) -> str | None:
    """The latest root run of a Studio thread (its thread ID is in the run's metadata)."""
    from langsmith import Client
    project = os.environ.get("LANGSMITH_PROJECT", "default")
    filt = f'and(eq(metadata_key, "thread_id"), eq(metadata_value, "{thread_id}"))'
    runs = list(Client().list_runs(project_name=project, filter=filt, is_root=True, limit=20))
    return str(max(runs, key=lambda r: r.start_time).id) if runs else None


def trace_steps(run_id: str) -> list[str]:
    """Time, tokens and the tool calls of one run, read from LangSmith."""
    from langsmith import Client

    def walk(run):
        yield run
        for child in sorted(run.child_runs or [], key=lambda r: r.start_time):
            yield from walk(child)

    root = Client().read_run(run_id, load_child_runs=True)
    runs = list(walk(root))
    llm = [r for r in runs if r.run_type == "llm"]
    tools = [r for r in runs if r.run_type == "tool"]
    seconds = (root.end_time - root.start_time).total_seconds() if root.end_time else None
    first = lambda pred: next((i for i, r in enumerate(tools) if pred(str(r.inputs))), None)  # noqa: E731
    read_policy = first(lambda s: "ESCALATION_POLICY" in s)   # a hint: a glob or a skill would not show here
    wrote_triage = first(lambda s: "triage.csv" in s)
    return [
        f"run                           {root.name} ({run_id})",
        f"time                          {seconds:.0f} s" if seconds is not None else "time                          (still running)",
        f"tokens                        {root.total_tokens} (prompt {root.prompt_tokens}, completion {root.completion_tokens})",
        f"model calls                   {len(llm)}",
        f"tool calls                    {len(tools)} {dict(Counter(r.name for r in tools))}",
        "policy named before triage    " + ("no tool call names ESCALATION_POLICY.md (check the trace)" if read_policy is None
                                            else "no: triage.csv was written before a tool call named the policy"
                                            if wrote_triage is not None and wrote_triage < read_policy else "yes"),
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("folder", help="thread ID (folder in outputs/, from pull_outputs.py) or a folder path")
    parser.add_argument("test", help="the test folder the agent used: normal, missing-info, messy, large")
    parser.add_argument("--trace", action="store_true", help="add time, tokens and steps from the thread's latest run")
    parser.add_argument("--run", help="the same, for this LangSmith run ID")
    parser.add_argument("--show", action="store_true", help="list wrong tiers and every flagged draft")
    args = parser.parse_args()
    args.folder = Path(args.folder) if Path(args.folder).is_dir() else LOCAL_OUTPUTS / args.folder
    if not (EXPECTED / f"{args.test}.csv").exists():
        sys.exit(f"No expected tiers for '{args.test}' (have: {', '.join(p.stem for p in sorted(EXPECTED.glob('*.csv')))}).")
    if not args.folder.is_dir() or not any(args.folder.rglob("*.*")):
        sys.exit(f"No files in {args.folder}: run `uv run python pull_outputs.py <thread_id>` first.")
    outputs, ref = load_outputs(args.folder), load_reference(args.test)
    checks = tier_checks(outputs, ref) + [sensitive_check(outputs)]
    if not outputs["triage"]:
        print("NOTE: no CSV with complaint_id and tier columns: tier checks are 0. Ask the agent for triage.csv.")
    elif outputs["triage_file"].name != "triage.csv":
        print(f"NOTE: tiers read from {outputs['triage_file'].relative_to(args.folder)} (no triage.csv).")
    if outputs["drafts"]:
        checks[3:3] = draft_checks(outputs, ref)
    else:
        print("NOTE: no drafts/<complaint_id>.md files: draft checks skipped.")
    for r in checks:
        score = f"{r['score']:.3f}" if isinstance(r["score"], float) else r["score"]
        print(f"{r['key']:30}{score}")
    if args.show:
        for cid, tier in ref["tiers"].items():
            if outputs["triage"].get(cid) != tier:
                print(f"  tier {cid}: got {outputs['triage'].get(cid) or '-'}, expected {tier}")
        for cid, text in outputs["drafts"].items():
            hits = {k: v for k, v in flag_draft(text).items() if v}
            if hits:
                print(f"  draft {cid}: {hits}")
    if args.trace or args.run:
        load_env()
        warnings.filterwarnings("ignore", message=r".*is deprecated")   # list_runs/read_run work in this langsmith version
        run_id = args.run or find_run(args.folder.resolve().name)
        if not run_id:
            print(f"No run with thread_id {args.folder.resolve().name} in project "
                  f"{os.environ.get('LANGSMITH_PROJECT', 'default')}: pass --run <run_id> instead.")
        else:
            print("\n".join(trace_steps(run_id)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
