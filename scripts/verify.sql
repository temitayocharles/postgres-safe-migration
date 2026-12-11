-- Read-only end-state gate for this exact, disposable exercise.
DO $check$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'orders'
      AND column_name = 'tracking_code' AND is_nullable = 'NO'
  ) THEN
    RAISE EXCEPTION 'tracking_code needs enforced NOT NULL';
  END IF;

  IF (SELECT count(*) FROM public.orders) <> 5000
     OR EXISTS (
       SELECT 1 FROM public.orders
       WHERE tracking_code IS DISTINCT FROM ('order-' || lpad(id::text, 6, '0'))
          OR status IS DISTINCT FROM CASE WHEN id % 2 = 0 THEN 'packed' ELSE 'queued' END
     )
     OR (SELECT min(id) FROM public.orders) <> 1
     OR (SELECT max(id) FROM public.orders) <> 5000
  THEN
    RAISE EXCEPTION 'expected 5,000 original rows with stable, deterministic tracking codes';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_index idx
    JOIN pg_attribute attr ON attr.attrelid = idx.indrelid AND attr.attnum = idx.indkey[0]
    WHERE idx.indrelid = 'public.orders'::regclass
      AND attr.attname = 'tracking_code'
      AND idx.indisunique AND idx.indisvalid AND idx.indisready
      AND idx.indnkeyatts = 1 AND idx.indpred IS NULL AND idx.indexprs IS NULL
  ) THEN
    RAISE EXCEPTION 'tracking_code needs a valid, non-partial single-column unique index';
  END IF;
END
$check$;

SELECT 'PASS: 5,000 original rows, enforced NOT NULL, valid unique index' AS result;
