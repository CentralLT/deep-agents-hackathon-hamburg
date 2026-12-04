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
from typing import Callable, TypedDict

MIN_SPEEDUP = 1.10   # accept only a candidate at least 10% faster (docs/team/PLAN.md)


class Kind(StrEnum):
    INDEX = "index"
    REWRITE = "rewrite"
    INDEX_REWRITE = "index+rewrite"


class Verdict(StrEnum):
    ACCEPT = "accept"
    WRONG_RESULTS = "reject: wrong results"
    SLOWER = "reject: slower"
    BELOW_THRESHOLD = "reject: below threshold"
    NOISY = "inconclusive: noisy"
    INVALID = "reject: invalid"


class Numbers(TypedDict):
    baseline_ms: float
    baseline_min_ms: float
    baseline_max_ms: float
    candidate_ms: float
    candidate_min_ms: float
    candidate_max_ms: float
    same_results: bool | None


class Trial(TypedDict):
    step: str                  # "trial"
    call_id: str               # the tool_call_id: the unique link commits point to
    kind: str | None
    query: str
    changes: list[str]         # canonical SQL
    rewrite: str | None
    numbers: Numbers | None
    verdict: str
    reason: str


class Commit(TypedDict):
    step: str                  # "commit"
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


RULES: tuple[tuple[Verdict, Callable[[Numbers], bool]], ...] = (
    (Verdict.WRONG_RESULTS, lambda n: n["same_results"] is False),
    (Verdict.SLOWER, lambda n: speedup(n) < 1.0),
    (Verdict.BELOW_THRESHOLD, lambda n: speedup(n) < MIN_SPEEDUP),
    (Verdict.NOISY, lambda n: n["candidate_max_ms"] >= n["baseline_min_ms"]),
    (Verdict.ACCEPT, lambda n: True),
)


def triage(n: Numbers) -> Verdict:
    return next(verdict for verdict, matches in RULES if matches(n))


def reason(verdict: Verdict, n: Numbers) -> str:
    nums = f"{speedup(n):.2f}x {'faster' if speedup(n) >= 1 else 'as fast'} ({n['baseline_ms']:.1f} -> {n['candidate_ms']:.1f} ms)"
    if verdict == Verdict.WRONG_RESULTS:
        return f"the candidate returns different rows; {nums}"
    if verdict == Verdict.SLOWER:
        return f"slower: {nums}"
    if verdict == Verdict.BELOW_THRESHOLD:
        return f"{nums}, below the {MIN_SPEEDUP:.2f}x needed"
    if verdict == Verdict.NOISY:
        return (f"{nums}, but the ranges overlap (candidate max {n['candidate_max_ms']:.1f} ms "
                f">= baseline min {n['baseline_min_ms']:.1f} ms)")
    return f"{nums}, ranges do not overlap"


# ---- check ----------------------------------------------------------------------------------

def _trials(ledger: list[dict]) -> list[dict]:
    return [e for e in ledger if e["step"] == "trial"]


def _label(ledger: list[dict], call_id: str) -> str:
    ids = [t["call_id"] for t in _trials(ledger)]
    return f"D{ids.index(call_id) + 1}" if call_id in ids else f"unknown trial {call_id}"


def _held(trial: dict, commit: dict) -> bool:
    return commit["post_ms"] is not None and trial["numbers"]["baseline_ms"] / max(commit["post_ms"], 1e-6) >= MIN_SPEEDUP


def check(ledger: list[dict]) -> list[str]:
    """Recompute every step from its raw numbers. An empty list means every step checks out."""
    problems: list[str] = []
    seen: dict[str, dict] = {}
    for i, e in enumerate(ledger):
        if e["step"] == "trial":
            label = f"D{len(_trials(ledger[:i])) + 1}"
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
            label = _label(ledger, t["call_id"])
            if t["numbers"] is None or triage(t["numbers"]) != Verdict.ACCEPT:
                problems.append(f"commit of {label}: the trial does not recompute to `{Verdict.ACCEPT}`"
                                + (f" (it is `{triage(t['numbers'])}`, speedup {speedup(t['numbers']):.2f}x)" if t["numbers"] else ""))
            if e["statement"] not in t["changes"]:
                problems.append(f"commit of {label}: `{e['statement']}` is not one of the trial's changes")
            if t["numbers"] is not None and not _held(t, e):
                problems.append(f"commit of {label}: did not hold, "
                                + ("not verified after the commit" if e["post_ms"] is None
                                   else f"post-commit {e['post_ms']:.1f} ms vs baseline {t['numbers']['baseline_ms']:.1f} ms"))
    return problems


# ---- report ---------------------------------------------------------------------------------

SECTIONS = ("Accepted and committed", "Accepted, not committed", Verdict.WRONG_RESULTS, Verdict.SLOWER,
            Verdict.BELOW_THRESHOLD, "Inconclusive", "Invalid")
_TITLES = {Verdict.WRONG_RESULTS: "Rejected: wrong results", Verdict.SLOWER: "Rejected: slower",
           Verdict.BELOW_THRESHOLD: "Rejected: below threshold"}


def _short(text: str, width: int = 70) -> str:
    text = " ".join(text.split()).replace("|", "\\|")
    return text if len(text) <= width else text[: width - 3] + "..."


def _category(t: dict, committed: bool) -> str | Verdict:
    v = t["verdict"]
    if v == Verdict.ACCEPT:
        return SECTIONS[0] if committed else SECTIONS[1]
    if v == Verdict.NOISY:
        return "Inconclusive"
    if v == Verdict.INVALID:
        return "Invalid"
    return Verdict(v) if v in Verdict._value2member_map_ else "Invalid"


def report(ledger: list[dict]) -> str:
    commits = {e["trial"]: e for e in ledger if e["step"] == "commit"}
    rows: dict[str | Verdict, list[str]] = {}
    for i, t in enumerate(_trials(ledger), 1):
        n = t["numbers"]
        change = _short("; ".join(t["changes"]) or t["rewrite"] or "-")
        nums = f"{n['baseline_ms']:.1f} -> {n['candidate_ms']:.1f}" if n else "-"
        fast = f"{speedup(n):.2f}x" if n else "-"
        why = t["reason"]
        c = commits.get(t["call_id"])
        if c is not None and n is not None:
            post = "not measured" if c["post_ms"] is None else f"{c['post_ms']:.1f} ms"
            why += f"; committed, post-commit {post}, {'held' if _held(t, c) else 'did not hold'}"
        rows.setdefault(_category(t, c is not None), []).append(
            f"| D{i} | {t['kind'] or '-'} | {change} | {nums} | {fast} | {_short(why, 140)} |")
    out = ["# Decisions"]
    for section in SECTIONS:
        if section in rows:
            out += ["", f"## {_TITLES.get(section, section)}", "",
                    "| # | kind | change | ms (baseline -> candidate) | speedup | reason |",
                    "|---|---|---|---|---|---|", *rows[section]]
    problems = check(ledger)
    steps = len(ledger)
    out += ["", "## Verification", "",
            f"all {steps} steps check out" if not problems else "\n".join(f"- {p}" for p in problems)]
    return "\n".join(out)
