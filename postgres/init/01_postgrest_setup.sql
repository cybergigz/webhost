-- ============================================================
-- PostgREST setup: schema, anonymous role, sample table
-- Runs once on first container start (postgres-entrypoint).
-- ============================================================

CREATE SCHEMA IF NOT EXISTS api;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'web_anon') THEN
    CREATE ROLE web_anon NOLOGIN;
  END IF;
END $$;

GRANT USAGE ON SCHEMA api TO web_anon;

-- ---------- Sample table: items ----------
CREATE TABLE IF NOT EXISTS api.items (
    id          SERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    description TEXT,
    price       NUMERIC(10, 2) DEFAULT 0,
    created_at  TIMESTAMPTZ DEFAULT now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON api.items TO web_anon;
GRANT USAGE, SELECT ON SEQUENCE api.items_id_seq TO web_anon;

INSERT INTO api.items (name, description, price) VALUES
    ('Sample Item 1', 'First sample item from PostgREST', 19.99),
    ('Sample Item 2', 'Second sample item', 49.50),
    ('Sample Item 3', 'Third sample item', 5.00)
ON CONFLICT DO NOTHING;
