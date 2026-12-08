# Decision log
Reconstructed from project work and observed outcomes; alternatives below are retrospective rationale, not claimed contemporaneous meeting records.

| Stage/date | Decision and reason | Alternative not selected / trade-off |
|---|---|---|
| CP1 / November | PostgreSQL relational tables and constraints support consistent inventory | Spreadsheet alone lacks database-enforced integrity; a paper fallback still helps during outages |
| CP2 / November | Custom-format pg_dump, daily task, SHA256 and archive listing | Manual-only backup is easy to forget; physical replication exceeds prototype scope |
| CP3 / 30 Nov | Restore to separate test database and compare content | Restoring over original risks loss; row counts alone miss changed values |
| CP4 / 30 Nov–4 Dec | record_sale plus audit trigger and explicit transactions | Manual updates to two tables can diverge; direct edits lack automatic audit |
| CP4 / 4 Dec | Aiven remote copy with TLS CA verification and restricted staff | Public unrestricted access and admin-only application login increase exposure; cloud cost and staleness remain risks |
| 4 Dec | Configure restart and missed-task recovery after real failures | Ignoring failed scheduled runs would misrepresent RPO; settings still require unattended validation |
| 4 Dec | Test AES-256 archive, hash and isolated restore | Encrypting entire personal D: drive without planning is disruptive; one archive is not comprehensive encryption |
| Final package | Keep only synthetic documentation and sanitized logs in Git | Publishing dumps, passwords or certificates creates unnecessary exposure |

## Package decisions - 8 December 2026

- Extend with 26 synthetic items rather than replace the original four-item dataset.
- Keep separate SQL scripts for reproducible additions; retain CP4 historical evidence.
- Use row-level locking for inventory operations and rollback for nonpersistent tests.
- Make staff read-only and restrict stock procedures to the administrator role.
- Recover into a unique test database; reapply role permissions after no-ACL restore.
- Configure host firewall restrictions rather than recreate the database container before submission; external validation remains pending.
- Create a separate Aiven database rather than overwrite the earlier cloud snapshot.
- Record failed backups and the unmet continuous RPO rather than conceal them.
