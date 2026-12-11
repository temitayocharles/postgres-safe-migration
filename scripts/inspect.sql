-- Read-only evidence. A healthy result preserves 5,000 rows and their statuses.
SELECT count(*) AS orders,
       count(*) FILTER (WHERE status = 'queued') AS queued,
       count(*) FILTER (WHERE status = 'packed') AS packed
FROM orders;

SELECT column_name, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'orders'
ORDER BY ordinal_position;

SELECT index_class.relname AS index_name,
       idx.indisunique AS is_unique,
       idx.indisvalid AS is_valid,
       pg_get_indexdef(idx.indexrelid) AS definition
FROM pg_index AS idx
JOIN pg_class AS index_class ON index_class.oid = idx.indexrelid
WHERE idx.indrelid = 'public.orders'::regclass
ORDER BY index_name;
