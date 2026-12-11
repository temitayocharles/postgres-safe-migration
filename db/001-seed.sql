BEGIN;

CREATE TABLE orders (
  id bigint PRIMARY KEY,
  status text NOT NULL CHECK (status IN ('queued', 'packed'))
);

INSERT INTO orders (id, status)
SELECT id, CASE WHEN id % 2 = 0 THEN 'packed' ELSE 'queued' END
FROM generate_series(1, 5000) AS id;

COMMIT;
