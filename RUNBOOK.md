# Runbook draft: add tracking codes to existing orders

**Goal:** Give all 5,000 orders a unique, required `tracking_code` while
preserving existing IDs, statuses and the old health read. Use
`order-000001` for order 1 and the same six-digit format for every order.

**Scope:** This repo starts a disposable local database. Never point these
examples at a real database. The database has no TCP listener, no container
network, no published port and no real credentials. The optional HTTP
endpoint binds only to your computer's loopback address.

## 1. Start the fixture

Open this folder in your editor. In a terminal at the repo root:

```sh
docker compose version
python3 --version
./scripts/lab.sh up
./scripts/lab.sh status
./scripts/lab.sh sql < scripts/inspect.sql
```

Expect 5,000 orders, with 2,500 in each status, and no `tracking_code` column.
If Docker is unavailable, start your container engine before retrying.
If you used this lab before, use the clean reset in step 7.

**Record:** [Paste the baseline counts, columns and indexes.]

## 2. Check the application read

In a second terminal at the repo root, run:

```sh
python3 scripts/serve.py
```

Back in the first terminal:

```sh
curl -fsS http://127.0.0.1:8765/health
```

Expect `{"status":"ok"}`. If port 8765 is in use on your machine, start
the server with `--port 8766` and use that port for every health request.
Both terminals must use the same `PG_LAB_PROJECT` if you set it.

**Record:** [Paste the first health response.]

## 3. Reproduce the bad migration

```sh
./scripts/lab.sh migrate migrations/001_tracking_code.sql
./scripts/lab.sh sql < scripts/inspect.sql
```

The migration should return an error because existing rows have no tracking
code. Check that the transaction stopped before changing the schema. Keep the
broken file as the baseline.

**Record:** [Paste the actual error and the unchanged schema.]

## 4. Author and run the repair

Write new SQL migration files, in order, in the `migrations/` folder. Update
this runbook with each filename and actual run command. Do not edit the seed
or weaken the verification script.

1. **Expand.** Introduce the new column without requiring old rows to have
   a value immediately. Record the lock timeout and what to do on timeout.
2. **Backfill.** Fill only missing codes, in bounded ID ranges. Preserve
   all original values in the other columns and verify that no codes are
   missing or duplicated.
3. **Index.** Add a unique index concurrently. PostgreSQL does not allow
   that command inside a transaction block. Verify that the resulting index
   is valid. Document inspection and safe cleanup if an attempt fails.
4. **Enforce.** Validate non-null data before making the column required.
   Describe why production writers would need to supply valid codes before
   this step. The local fixture does not simulate new writes.

In a third terminal at the repo root, start health sampling:

```sh
python3 scripts/probe.py
```

In the first terminal, run each file with
`./scripts/lab.sh migrate path/to/file.sql`. Leave the sampler running until the
last check, then stop it with Ctrl-C. Use `--port 8766` in the sampler if you
changed the health server's port. A successful sample
is not a proof that there was no brief interruption between samples.

**Record:** [Expand file and result.] [Backfill ranges and counts.]
[Index validity.] [Final nullability.] [Timed health samples or failures.]

## 5. Verify the result

```sh
./scripts/lab.sh sql < scripts/inspect.sql
./scripts/lab.sh sql < scripts/verify.sql
curl -fsS http://127.0.0.1:8765/health
```

Expect the verification script to pass only when all original rows are
retained, codes are correct, `NOT NULL` is enforced and the unique index is
valid. A health response alone does not prove the schema is right.

**Record:** [Paste the final verifier line and health result.]

## 6. Record the failure plan

Write what you would do if a phase times out, if duplicate values are found,
or if a concurrent build leaves an invalid index. In a real deployment, do
not drop a column that another application version might depend on; decide
how to roll forward or back with the owner first.

**Record:** [Add phase-specific stop conditions and recovery actions.]

## 7. Stop or reset your fixture

Stop the HTTP process with Ctrl-C. To stop the database while keeping its data:

```sh
./scripts/lab.sh down
```

To remove **only this lab's generated data** so you can reproduce the starter
fault again, confirm the project name, then start it again if needed:

```sh
./scripts/lab.sh reset "${PG_LAB_PROJECT:-pg-migration-lab}"
```

## Reference

See the PostgreSQL 16 documentation for [CREATE INDEX](https://www.postgresql.org/docs/16/sql-createindex.html) and [ALTER TABLE](https://www.postgresql.org/docs/16/sql-altertable.html).
