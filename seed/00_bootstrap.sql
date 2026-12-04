-- Shop demo for the tuning agents.
--
-- One schema, six tables, a few thousand rows, and the named workload.
-- Rows are derived from generate_series, so a second run on a fresh
-- database produces the same data. The script refuses to run when `shop`
-- already exists. It does not drop other schemas.
--
-- Usage:
--   psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f seed/00_bootstrap.sql

BEGIN;

SET LOCAL statement_timeout = 0;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_catalog.pg_namespace WHERE nspname = 'shop') THEN
        RAISE EXCEPTION
            'shop schema already exists; refusing to re-seed (apply to a fresh database)';
    END IF;
END;
$$;

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

CREATE SCHEMA shop;

CREATE TABLE shop.customers (
    id         integer PRIMARY KEY,
    email      text NOT NULL UNIQUE,
    city       text NOT NULL,
    created_at timestamptz NOT NULL
);

CREATE TABLE shop.orders (
    id          integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES shop.customers (id),
    status      text NOT NULL,
    total_cents integer NOT NULL,
    created_at  timestamptz NOT NULL,
    CONSTRAINT orders_status_known CHECK (status IN ('new', 'paid', 'shipped', 'cancelled')),
    CONSTRAINT orders_total_nonneg CHECK (total_cents >= 0)
);

CREATE TABLE shop.order_items (
    id         integer PRIMARY KEY,
    order_id   integer NOT NULL REFERENCES shop.orders (id),
    sku        text NOT NULL,
    qty        integer NOT NULL,
    unit_cents integer NOT NULL,
    CONSTRAINT order_items_qty_pos CHECK (qty > 0),
    CONSTRAINT order_items_unit_nonneg CHECK (unit_cents >= 0)
);

CREATE TABLE shop.reviews (
    id          integer PRIMARY KEY,
    customer_id integer REFERENCES shop.customers (id),
    stars       integer NOT NULL,
    body        text NOT NULL,
    CONSTRAINT reviews_stars_range CHECK (stars BETWEEN 1 AND 5)
);

CREATE TABLE shop.tickets (
    id          integer PRIMARY KEY,
    assignee_id integer NOT NULL,
    state       text NOT NULL,
    subject     text NOT NULL,
    CONSTRAINT tickets_state_known CHECK (state IN ('open', 'closed'))
);

CREATE TABLE shop.ticket_events (
    id        integer PRIMARY KEY,
    ticket_id integer NOT NULL REFERENCES shop.tickets (id),
    kind      text NOT NULL,
    body      text NOT NULL,
    CONSTRAINT ticket_events_kind_known CHECK (kind IN ('note', 'status'))
);

CREATE TABLE shop.workload (
    name      text PRIMARY KEY,
    weight    integer NOT NULL,
    statement text NOT NULL,
    CONSTRAINT workload_weight_pos CHECK (weight > 0)
);

INSERT INTO shop.customers (id, email, city, created_at)
SELECT
    g,
    'user' || g || '@shop.example',
    CASE WHEN g % 40 = 0 THEN 'Hamburg' ELSE 'City-' || (g % 40)::text END,
    TIMESTAMP '2025-06-01 00:00:00+00' + (g || ' minutes')::interval
FROM generate_series(1, 2000) AS g;

INSERT INTO shop.orders (id, customer_id, status, total_cents, created_at)
SELECT
    g,
    1 + ((g * 7) % 2000),
    (ARRAY['new', 'paid', 'shipped', 'cancelled'])[1 + (g % 4)],
    (g * 37) % 50000,
    TIMESTAMP '2025-06-01 00:00:00+00' + ((g * 3) || ' minutes')::interval
FROM generate_series(1, 5000) AS g;

INSERT INTO shop.order_items (id, order_id, sku, qty, unit_cents)
SELECT
    g,
    1 + ((g * 3) % 5000),
    'SKU-' || lpad((g % 200)::text, 4, '0'),
    1 + (g % 5),
    100 + (g % 8000)
FROM generate_series(1, 8000) AS g;

INSERT INTO shop.reviews (id, customer_id, stars, body)
SELECT
    g,
    CASE WHEN g % 20 = 0 THEN NULL ELSE 1 + (g % 2000) END,
    1 + (g % 5),
    'review ' || g
FROM generate_series(1, 2500) AS g;

INSERT INTO shop.tickets (id, assignee_id, state, subject)
SELECT
    g,
    1 + (g % 80),
    CASE WHEN g % 3 = 0 THEN 'open' ELSE 'closed' END,
    'ticket ' || g
FROM generate_series(1, 3000) AS g;

INSERT INTO shop.ticket_events (id, ticket_id, kind, body)
SELECT
    g,
    1 + (g % 3000),
    CASE WHEN g % 10 = 0 THEN 'status' ELSE 'note' END,
    'event ' || g
FROM generate_series(1, 2000) AS g;

INSERT INTO shop.workload (name, weight, statement) VALUES
(
    'q_missing_sku',
    4,
    $q$SELECT /* shop workload: q_missing_sku */
    o.id
FROM shop.orders o
WHERE o.status = 'paid'
  AND (
        SELECT count(*)
        FROM shop.order_items i
        WHERE i.order_id = o.id
          AND i.sku = 'SKU-0042'
      ) = 0
ORDER BY o.id$q$
),
(
    'q_hamburg_orders',
    4,
    $q$SELECT /* shop workload: q_hamburg_orders */
    c.id,
    (
        SELECT coalesce(sum(o.total_cents), 0)
        FROM shop.orders o
        WHERE o.customer_id = c.id
    ) AS spent_cents
FROM shop.customers c
WHERE c.city = 'Hamburg'
ORDER BY c.id$q$
),
(
    'q_low_reviews',
    2,
    $q$SELECT /* shop workload: q_low_reviews */
    c.id
FROM shop.customers c
WHERE c.id NOT IN (
    SELECT r.customer_id
    FROM shop.reviews r
    WHERE r.stars <= 2
)
ORDER BY c.id$q$
),
(
    'q_paid_lines',
    2,
    $q$SELECT /* shop workload: q_paid_lines */
    o.id,
    (
        SELECT count(*)
        FROM shop.order_items i
        WHERE i.order_id = o.id
    ) AS lines
FROM shop.orders o
WHERE lower(o.status) = 'paid'
ORDER BY o.id$q$
),
(
    'q_notes_by_kind',
    4,
    $q$SELECT /* shop workload: q_notes_by_kind */
    e.id
FROM shop.ticket_events e
WHERE e.kind = 'note'
ORDER BY e.id$q$
),
(
    'q_log_notes',
    1,
    $q$INSERT /* shop workload: q_log_notes */ INTO shop.ticket_events (id, ticket_id, kind, body)
SELECT 100000 + g,
       1 + ((g * 17) % 3000),
       'note',
       'follow-up'
FROM generate_series(1, 400) AS g$q$
);

ANALYZE shop.customers;
ANALYZE shop.orders;
ANALYZE shop.order_items;
ANALYZE shop.reviews;
ANALYZE shop.tickets;
ANALYZE shop.ticket_events;
ANALYZE shop.workload;

COMMIT;
