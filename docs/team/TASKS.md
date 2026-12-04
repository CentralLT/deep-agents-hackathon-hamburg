# Task-Karten (je ein Prompt zum Reinkopieren)

## Teammitglied 1 — DB-Setup

> Du bist für die Datenbank verantwortlich. Im LangSmith-Sandbox-Terminal:
> 1. Prüfe `which psql initdb`. Wenn fehlend: `apt-get update && apt-get install -y postgresql postgresql-contrib` (falls kein Netz: STOPP und Facilitator fragen).
> 2. Initiiere einen Cluster, starte Postgres, aktiviere `pg_stat_statements` (shared_preload_libraries + CREATE EXTENSION).
> 3. Erstelle 2–3 Tabellen mit realistischem E-Commerce-Schema (users, orders, order_items) und fülle sie per `generate_series` mit ~100k Zeilen (orders), ~500k (order_items).
> 4. Schreibe 5–10 typische, bewusst langsame Queries (JOIN ohne Index, LIKE '%…%', Aggregation über vollem Table, Subquery statt JOIN, ORDER BY ohne Index).
> 5. Führe jede Query 3× mit `EXPLAIN ANALYZE` aus, speichere die Medians in `before.json` (query_id, sql, plan, ms).
> 6. Dokumentiere in `SETUP.md`: wie man den Cluster startet, wo die Files liegen, wie man die Baseline reproduziert.
> Ziel: Ein Teammitglied kann nach deiner SETUP.md die DB in <2 Minuten nachbauen.

## Teammitglied 2 — Harness

> Du baust die Werkzeuge und den Loop. Basis: `starter/` aus deep-agents-hackathon-hamburg.
> 1. Tools für den Deep Agent:
>    - `run_query(sql)` → führt SQL aus, gibt Zeilen + EXPLAIN ANALYZE zurück
>    - `get_stats()` → pg_stat_statements-Top-Queries mit times
>    - `apply_change(ddl)` → wendet DDL an (CREATE INDEX / ALTER …), vorher Snapshot der Objektdefinition; bei Fehler oder `rollback()` wird der alte Zustand wiederhergestellt
>    - `evaluate(query_id)` → führt die Query 3× aus, vergleicht mit before.json, gibt (before_ms, after_ms, plan_change) zurück
> 2. Accept-Logik im Graph: nur wenn after_ms < before_ms (z.B. ≥10% besser), wird committet; sonst Rollback + Retry (max 3 Versuche pro Query, dann Stop).
> 3. Approval-Gate: vor jedem `apply_change` ein human-approval-Interrupt (siehe packs/d-complaint-desk/examples/approval_gate.py).
> 4. Stop-Condition global: max 10 Turns, max Zeit-Budget; danach Report.
> Ziel: `uv run python agent.py` führt den kompletten Loop end-to-end aus.

## Du — Agent + Demo

> 1. `prompts/system.md`: Der Agent bekommt nur die IR (kein Roh-Schema), nennt pro Turn EINE Änderung, begründet sie mit einer Zahl aus `get_stats()`/`evaluate()`, und darf nichts akzeptieren, was nicht gemessen wurde.
> 2. IR-Builder: kleiner Python-Skript, das Schema + Top-Queries + Stats in ein kompaktes JSON/Markdown verwandelt (das ist das "IR"-Node im Diagramm).
> 3. Broken-Version: env-Flag `EVAL_DISABLED=1`, das die Accept-Prüfung überspringt — für den Beweis-Run, dass der Loop sonst Fehler fängt.
> 4. Demo: Before/After-Tabelle (Query, ms vorher, ms nachher, Änderung), Trace-Link im LangSmith, Report.md als Deliverable.
