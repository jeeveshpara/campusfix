# CampusFix Database Migration, Backup, and Recovery Guide

This guide documents safe migration execution, backup scheduling, backup verification, and restore procedures for PostgreSQL in local development and production environments.

> **Core Safety Policy:** Never reset, drop, truncate, or wipe an active staging or production database (`never run scloud db wipe` in production). Always take and verify a backup before applying any schema migration.

---

## 1. Schema & Migration Baseline

Migrations live under `hello_serverpod_server/migrations/`:
1. `20261219112425389` — Initial Serverpod schema
2. `20261220235258397-campusfix-issues` — `campus_issue` table
3. `20261221202159079-campusfix-auth-fk-and-audit` — Serverpod Auth Core + Email IDP tables, foreign keys (`campus_issue.studentId`, `campus_issue.assignedAdminId` -> `serverpod_auth_core_user(id)` with `ON DELETE SET NULL`), soft-delete `deletedAt` support, `complaint_status_history` audit trail (`ON DELETE RESTRICT`), and RFC-compliant `gen_random_uuid_v7()`

Migration order is tracked in `hello_serverpod_server/migrations/migration_registry.txt` and recorded in PostgreSQL in `serverpod_migrations`.

---

## 2. Production & Staging Migration Procedure

### Serverpod Cloud (`scloud deploy`)
1. Take a manual snapshot before deploying schema changes (Growth plan):
   ```powershell
   scloud db backup create --project <your-unique-project-id>
   scloud db backup list --project <your-unique-project-id>
   ```
2. Deploy (`scloud deploy` automatically applies pending committed migrations during rollout).
3. Inspect deployment status and logs immediately:
   ```powershell
   scloud status
   scloud log
   ```

### Self-Hosted / Containerized PostgreSQL
1. Run `pg_dump` (see Section 4) and verify checksums before starting.
2. Review the exact pending `migrations/<tag>/migration.sql` for destructive statements (`DROP TABLE`, `DROP COLUMN`, `TRUNCATE`).
3. Apply migrations cleanly via Serverpod CLI/server binary (`--apply-migrations`) with `runmode=production` or `runmode=staging` rather than ad-hoc edits.
4. Confirm the new row appears in `serverpod_migrations`.

---

## 3. Automated Backups in Production

### Serverpod Cloud (Growth Plan Required)
Note that Serverpod Cloud **Starter** does not include automated backups. On the **Growth** plan, configure daily automated snapshots and a 30–35 day retention policy:
```powershell
# Schedule daily automated backup at 02:00 UTC, retained for 35 days (max supported)
scloud db schedule set `
  --project <your-unique-project-id> `
  --frequency daily `
  --hour 2 `
  --retention 35d

# Verify active schedule
scloud db schedule show --project <your-unique-project-id>
```

### Self-Hosted PostgreSQL
Configure an encrypted off-host scheduled job (cron, Cloud SQL automated backups, or AWS RDS automated snapshots) with:
- Daily full physical/logical backups retained >= 30 days.
- Point-in-time recovery (WAL archiving) enabled for production databases.
- Backup storage encrypted at rest in a separate bucket/account from the database host.

---

## 4. Manual Local & Self-Hosted Backup (`pg_dump`)

Create a non-committed backup directory (ignored by `.gitignore` when named `backups/*.dump` or stored outside the repo):

```powershell
New-Item -ItemType Directory -Force -Path "backups"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$dumpPath = "backups\campusfix-$stamp.dump"

# Custom compressed archive (preserves schema, data, constraints, and migration history)
pg_dump `
  --host=localhost `
  --port=8090 `
  --username=postgres `
  --dbname=hello_serverpod `
  --format=custom `
  --no-owner `
  --no-acl `
  --file="$dumpPath"

# Record SHA-256 integrity checksum
Get-FileHash -Algorithm SHA256 "$dumpPath" | Format-List
```

Verify archive readability without modifying any database:
```powershell
pg_restore --list "$dumpPath" | Select-Object -First 40
```

---

## 5. Restore & Disaster Recovery Procedure

### Option A: Serverpod Cloud Snapshot Restore
List available snapshots and restore to a verified snapshot ID:
```powershell
scloud db backup list --project <your-unique-project-id>
scloud db backup restore <snapshot-id> --project <your-unique-project-id>
```
After restoration, verify `scloud status`, `scloud log`, `campus_issue` row counts, and `complaint_status_history` integrity.

### Option B: Self-Hosted / Local `pg_restore` (Safe Staging Rehearsal First)
Always test restoration into a **scratch or staging database** before touching production:

```powershell
# 1. Re-verify archive integrity and SHA-256 first
Get-FileHash -Algorithm SHA256 "$dumpPath"
pg_restore --list "$dumpPath" > $null

# 2. Restore into a fresh verification database (never overwrite an active DB blindly)
createdb --host=localhost --port=8090 --username=postgres campusfix_restore_verify
pg_restore `
  --host=localhost `
  --port=8090 `
  --username=postgres `
  --dbname=campusfix_restore_verify `
  --no-owner `
  --no-acl `
  "$dumpPath"
```
Validate expected counts on `campus_issue`, `complaint_status_history`, `serverpod_auth_core_user`, and `serverpod_migrations` inside `campusfix_restore_verify` before cutting over or promoting.

---

## 6. Database Access Security & Monitoring

- Require TLS (`sslmode=verify-full` / `require`) for all non-local PostgreSQL connections.
- Never expose PostgreSQL port `5432`/`8090` to the public internet without IP allowlists or private VPC/tunnel access.
- Use least-privilege runtime database credentials where managed hosting permits, and rotate database & JWT secrets immediately on suspected compromise.
- Monitor disk utilization, active connections, slow queries, failed authentication spikes, and backup job completion alerts daily.
