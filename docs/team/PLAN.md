# Postgres Tuning Agent — Deep Agents Hackathon Hamburg

**Team**: loowtime + 2 teammates · **Track**: Bring your own idea → *More reliable* (+ Act safely als Bonus)
**Modell**: Nebius Token Factory — `openai/gpt-oss-120b` (vor/nach fix, fairer Vergleich)

## Idee

Ein Deep Agent, der Postgres-Datenbanken selbständig optimiert — mit **gemessenen Beweisen** statt LLM-Gefühl:

```
Schema + SQL-Queries + pg_stat_statements
        │
        ▼
      IR (Intermediate Representation)   ← strukturierte Zusammenfassung, kein Roh-Schema im Prompt
        │
        ▼
  Reasoning Agent ──────► schlägt EINE Änderung pro Turn vor (Index, Rewrite, VACUUM, …)
        │
        ▼
  Postgres Sandbox ──► Änderung anwenden (mit Rollback-Sicherung)
        │
        ▼
      Eval ──► EXPLAIN ANALYZE / pg_stat_statements: Zeit + Plan vor/nach
        │
        ▼
    Accept? ──Ja──► Commit ──► zurück zum Agent (nächster Turn)
        │
       Nein
        ▼
     Rollback ──► Stop condition? (max N Versuche / Max-Zeit / keine Verbesserung mehr)
        │
        ▼
      Report (was wurde geändert, Beweis: Zahlen vor/nach, Trace-Link)
```

## Warum das gewinnt (Judge-Kriterien)

- **Tool use & steps**: Der Trace zeigt einen sauberen Loop: Vermutung → Messung → Entscheidung. Kein Modell-Schätzwert wird akzeptiert.
- **Reliability**: Retries mit Rollback; Accept nur nach gemessener Verbesserung; Stop-Condition verhindert Endlos-Loops.
- **Creativity**: IR-Schicht (Agent sieht nie das Roh-Schema), gemessener Accept-Gate, Approval vor jedem Commit.
- **Beweis-Trick**: eine **absichtlich kaputte Version** (Eval ausgeschaltet) — der Agent "akzeptiert" dann eine langsamere Query. Zeigt, dass unser Loop Fehler fängt.

## Regeln (aus dem Brief)

- Agent-Code läuft **nur** in der LangSmith-Sandbox (Postgres dort drin, nicht auf dem Laptop).
- Agent drafts / human approves: Approval-Gate vor jedem Commit.
- Modell vor/nach fix halten (Nebius `openai/gpt-oss-120b`).

## Neue Zuteilung (3 Personen)

| # | Person | Rolle | Aufgabe | Status |
|---|---|---|---|---|
| 1 | Teammitglied 1 | **DB-Setup** | Postgres in der Sandbox installieren/starten, E-Commerce-Schema (users, orders, order_items, ~100k/500k Zeilen via `generate_series`), 5–10 bewusst langsame Queries, `pg_stat_statements` aktivieren, Baseline in `before.json`, alles in `SETUP.md` dokumentiert | [ ] |
| 2 | Teammitglied 2 | **Harness / Loop** | Tools `run_query`, `get_stats`, `apply_change` (Auto-Rollback), `evaluate` (3× EXPLAIN ANALYZE, Vergleich mit `before.json`), Accept-Logik (≥10 % besser) im Graph, Retry max 3/Query, Approval-Gate vor jedem Commit | [ ] |
| 3 | Du (loowtime) | **Agent-Prompt + IR + Demo** | IR-Builder (Schema+Queries+Stats → kompakte IR), `prompts/system.md` (nur IR, EINE Änderung pro Turn, nur gemessene Zahlen), Broken-Version (`EVAL_DISABLED=1`), Demo: Before/After-Tabelle + Trace-Link + `report.md` | [ ] |

Details je Rolle als Copy-Paste-Prompts: [TASKS.md](TASKS.md)

### Ablauf-Reihenfolge
1. **Person 1** startet sofort mit dem Postgres-Check (`which psql initdb`) — das ist der blocking risk.
2. **Person 2** baut parallel die Tool-Skizze gegen ein lokales Stub (psycopg-Interface steht dann).
3. **Person 3** baut IR-Builder + Prompt gegen die stats-Struktur von Person 1.
4. Integration: Person 2 + 3 verdrahten; Person 1 schreibt Baseline nach.

## Erste Schritte (Team 1, sofort)

```bash
# im Sandbox-Terminal:
which psql initdb   # Postgres vorhanden? Wenn nein: apt install postgresql (in der Sandbox)
```

Falls Postgres in der Sandbox nicht installierbar → sofort beim Facilitator nachfragen (keine "live integration", läuft in der VM). Plan B: `EXPLAIN`-Simulator auf Basis des Schemas.
