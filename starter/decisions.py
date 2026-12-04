"""The agent's decision ledger: what it tried, how each trial was triaged, and an independent checker.

Building blocks (pure, stdlib only: no database, no LangChain)
- Triage: `RULES` maps raw trial numbers to a `Verdict`, first match wins. `triage(numbers)` walks it.
  Code decides, never the model. `reason(verdict, numbers)` is the one-line explanation.
- Ledger: `Trial` and `Commit` are plain dicts, so they live in graph state and in the LangSmith trace.
  They store raw numbers only. D1, D2, ... are the trials' positions in the ledger, and "held" is computed.
- Check: `check(ledger)` recomputes every verdict from the raw numbers and returns the problems found.
- Report: `report(ledger)` is markdown, decisions sorted into categories, ending with the check result.

Written by db_tools.py (during a run), read by verify_decisions.py (after it).
"""
from __future__ import annotations

from enum import StrEnum
from typing import Callable, Literal, NotRequired, TypedDict

MIN_SPEEDUP = 1.10   # accept only a candidate at least 10% faster (docs/team/PLAN.md)


def ms(x: float) -> str:
    """Milliseconds with enough digits: an index lookup takes 0.006 ms, which .1f shows as 0.0."""
    return f"{x:.3f}" if x < 10 else f"{x:.1f}"


class Kind(StrEnum):
    INDEX = "index"
    REWRITE = "rewrite"
    INDEX_REWRITE = "index+rewrite"


class Verdict(StrEnum):
    ACCEPT = "accept"
    WRONG_RESULTS = "reject: wrong results"
    EMPTY = "inconclusive: empty result"
    SLOWER = "reject: slower"
    BELOW_THRESHOLD = "reject: below threshold"
    REGRESSION = "reject: regression"
    NOISY = "inconclusive: noisy"
    INVALID = "reject: invalid"


class OtherNumbers(TypedDict):
    query: str
    before_ms: float
    before_min_ms: float
    before_max_ms: float
    after_ms: float
    after_min_ms: float
    after_max_ms: float


class Numbers(TypedDict):
    baseline_ms: float
    baseline_min_ms: float
    baseline_max_ms: float
    candidate_ms: float
    candidate_min_ms: float
    candidate_max_ms: float
    same_results: bool | None
    result_rows: NotRequired[int | None]   # rows the query returned in the same_results check
    regressions: NotRequired[list[OtherNumbers]]   # missing on old ledger entries


class Trial(TypedDict):
    step: Literal["trial"]
    call_id: str               # the tool_call_id: the unique link commits point to
    kind: str | None
    query: str
    changes: list[str]         # canonical SQL
    rewrite: str | None
    numbers: Numbers | None
    verdict: str
    reason: str


class Commit(TypedDict):
    step: Literal["commit"]
    call_id: str
    trial: str                 # call_id of the Trial it rests on
    statement: str             # canonical SQL, before commit_index adds IF NOT EXISTS
    post_ms: float | None      # the query re-measured after the commit; None = not measured


def kind(changes: list[str], rewrite: str | None) -> Kind | None:
    if changes and rewrite:
        return Kind.INDEX_REWRITE
    if changes:
        return Kind.INDEX
    if rewrite:
        return Kind.REWRITE
    return None


def speedup(n: Numbers) -> float:
    return n["baseline_ms"] / max(n["candidate_ms"], 1e-6)


def regressed(r: OtherNumbers) -> bool:
    return r["after_ms"] >= r["before_ms"] * MIN_SPEEDUP and r["after_min_ms"] > r["before_max_ms"]


RULES: tuple[tuple[Verdict, Callable[[Numbers], bool]], ...] = (
    (Verdict.WRONG_RESULTS, lambda n: n["same_results"] is False),
    (Verdict.EMPTY, lambda n: n["same_results"] is True and n.get("result_rows") == 0),
    (Verdict.SLOWER, lambda n: speedup(n) < 1.0),
    (Verdict.BELOW_THRESHOLD, lambda n: speedup(n) < MIN_SPEEDUP),
    (Verdict.REGRESSION, lambda n: any(regressed(r) for r in n.get("regressions", []))),
    (Verdict.NOISY, lambda n: n["candidate_max_ms"] >= n["baseline_min_ms"]),
    (Verdict.ACCEPT, lambda n: True),
)


def triage(n: Numbers) -> Verdict:
    return next(verdict for verdict, matches in RULES if matches(n))


def reason(verdict: Verdict, n: Numbers) -> str:
    nums = f"{speedup(n):.2f}x {'faster' if speedup(n) >= 1 else 'as fast'} ({ms(n['baseline_ms'])} -> {ms(n['candidate_ms'])} ms)"
    if verdict == Verdict.WRONG_RESULTS:
        return f"the candidate returns different rows; {nums}"
    if verdict == Verdict.EMPTY:
        return f"both queries returned 0 rows, so same_results proves nothing: use values that return rows; {nums}"
    if verdict == Verdict.SLOWER:
        return f"slower: {nums}"
    if verdict == Verdict.BELOW_THRESHOLD:
        return f"{nums}, below the {MIN_SPEEDUP:.2f}x needed"
    if verdict == Verdict.REGRESSION:
        parts = []
        for r in n.get("regressions", []):
            if not regressed(r):
                continue
            sql = " ".join(r["query"].split())
            parts.append(f"{sql if len(sql) <= 48 else sql[:45] + '...'} {ms(r['before_ms'])} -> {ms(r['after_ms'])} ms")
        return f"{'; '.join(parts)}; {nums}"
    if verdict == Verdict.NOISY:
        return (f"{nums}, but the ranges overlap (candidate max {ms(n['candidate_max_ms'])} ms "
                f">= baseline min {ms(n['baseline_min_ms'])} ms)")
    return f"{nums}, ranges do not overlap"


# ---- check ----------------------------------------------------------------------------------

def _labels(ledger: list[dict]) -> dict[str, str]:
    """Trial call_id -> D1, D2, ... in ledger order."""
    trials = [e["call_id"] for e in ledger if e["step"] == "trial"]
    return {call_id: f"D{i}" for i, call_id in enumerate(trials, 1)}


def _held(trial: dict, commit: dict) -> bool:
    return commit["post_ms"] is not None and trial["numbers"]["baseline_ms"] / max(commit["post_ms"], 1e-6) >= MIN_SPEEDUP


def check(ledger: list[dict]) -> list[str]:
    """Recompute every step from its raw numbers. An empty list means every step checks out."""
    labels = _labels(ledger)
    problems: list[str] = []
    seen: dict[str, dict] = {}
    for e in ledger:
        if e["step"] == "trial":
            label = labels[e["call_id"]]
            n = e["numbers"]
            if n is not None:
                again = triage(n)
                if e["verdict"] != again:
                    problems.append(f"{label}: recorded `{e['verdict']}` but the numbers say `{again}` "
                                    f"(speedup {speedup(n):.2f}x, same_results {n['same_results']})")
            elif e["verdict"] != Verdict.INVALID:
                problems.append(f"{label}: no measurement, but recorded `{e['verdict']}` instead of `{Verdict.INVALID}`")
            seen[e["call_id"]] = e
        elif e["step"] == "commit":
            t = seen.get(e["trial"])
            if t is None:
                problems.append(f"commit {e['call_id']}: rests on a trial that is not earlier in the ledger ({e['trial']})")
                continue
            label = labels[t["call_id"]]
            again = triage(t["numbers"]) if t["numbers"] else Verdict.INVALID
            if again != Verdict.ACCEPT:
                problems.append(f"commit of {label}: the trial recomputes to `{again}`, not `{Verdict.ACCEPT}`")
            if e["statement"] not in t["changes"]:
                problems.append(f"commit of {label}: `{e['statement']}` is not one of the trial's changes")
            if t["numbers"] is not None and not _held(t, e):
                problems.append(f"commit of {label}: did not hold, "
                                + ("not verified after the commit" if e["post_ms"] is None
                                   else f"post-commit {ms(e['post_ms'])} ms vs baseline {ms(t['numbers']['baseline_ms'])} ms"))
    return problems


# ---- report ---------------------------------------------------------------------------------

COMMITTED, NOT_COMMITTED = "Accepted and committed", "Accepted, not committed"
CATEGORY = {   # verdict -> report section; an accepted trial splits on whether it was committed
    Verdict.WRONG_RESULTS: "Rejected: wrong results",
    Verdict.EMPTY: "Inconclusive: empty result",
    Verdict.SLOWER: "Rejected: slower",
    Verdict.BELOW_THRESHOLD: "Rejected: below threshold",
    Verdict.REGRESSION: "Rejected: regression",
    Verdict.NOISY: "Inconclusive",
    Verdict.INVALID: "Invalid",
}
SECTIONS = (COMMITTED, NOT_COMMITTED, *CATEGORY.values())


def _short(text: str, width: int = 70) -> str:
    text = " ".join(text.split()).replace("|", "\\|")
    return text if len(text) <= width else text[: width - 3] + "..."


def _category(t: dict, committed: bool) -> str:
    if t["verdict"] == Verdict.ACCEPT:
        return COMMITTED if committed else NOT_COMMITTED
    return CATEGORY[Verdict(t["verdict"])]


def report(ledger: list[dict]) -> str:
    commits = {e["trial"]: e for e in ledger if e["step"] == "commit"}
    rows: dict[str, list[str]] = {}
    labels = _labels(ledger)
    for t in (e for e in ledger if e["step"] == "trial"):
        label = labels[t["call_id"]]
        n = t["numbers"]
        change = _short("; ".join(t["changes"]) or t["rewrite"] or "-")
        nums = f"{ms(n['baseline_ms'])} -> {ms(n['candidate_ms'])}" if n else "-"
        fast = f"{speedup(n):.2f}x" if n else "-"
        why = t["reason"]
        c = commits.get(t["call_id"])
        if c is not None and n is not None:
            post = "not measured" if c["post_ms"] is None else f"{ms(c['post_ms'])} ms"
            why += f"; committed, post-commit {post}, {'held' if _held(t, c) else 'did not hold'}"
        rows.setdefault(_category(t, c is not None), []).append(
            f"| {label} | {t['kind'] or '-'} | {change} | {nums} | {fast} | {_short(why, 140)} |")
    out = ["# Decisions"]
    for section in SECTIONS:
        if section in rows:
            out += ["", f"## {section}", "",
                    "| # | kind | change | ms (baseline -> candidate) | speedup | reason |",
                    "|---|---|---|---|---|---|", *rows[section]]
    problems = check(ledger)
    out += ["", "## Verification", "",
            "\n".join(f"- {p}" for p in problems) or f"all {len(ledger)} steps check out"]
    return "\n".join(out)
