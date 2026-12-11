-- Intentionally broken in this starter repository. Use the lab database only.
-- Works on an empty orders table but fails on orders that already exist.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '2s';
ALTER TABLE orders ADD COLUMN tracking_code text NOT NULL;
CREATE UNIQUE INDEX orders_tracking_code_unique ON orders (tracking_code);
COMMIT;
