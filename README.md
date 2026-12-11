# PostgreSQL safe migration lab

A fictional order service needs a required, unique tracking code. The starter SQL
adds a `NOT NULL` column before assigning values to 5,000 existing orders. It
fails on the seeded database even though the same change would pass on an empty
table. Your job is to stage the change and prove that the old health read still works.

Start with [RUNBOOK.md](RUNBOOK.md). Use Docker with Compose v2, Python 3 and curl.
No cloud account, host database port or real records are required.

| Path | Purpose |
| --- | --- |
| `compose.yaml` | Disposable PostgreSQL 16 database with no network |
| `db/001-seed.sql` | 5,000 generated orders |
| `migrations/001_tracking_code.sql` | Intentionally broken starting migration |
| `scripts/lab.sh` | Start, inspect and stop the named sandbox |
| `scripts/serve.py` | Local HTTP health route that reads an existing order |
| `scripts/probe.py` | Timestamped local health samples during the migration |
| `scripts/inspect.sql` | Read-only inspection before and after the change |
| `scripts/verify.sql` | Checks counts, values, nullability and index validity after repair |

The starter contains no completed migration. This is a learning exercise, not a
production migration or a claim that zero downtime is guaranteed.

[MIT license](LICENSE)
