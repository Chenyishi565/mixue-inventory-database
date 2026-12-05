# Final Disaster Recovery Plan
**Mixue Muak Lek inventory database | ROOTED Testify & Exchange | 4 December 2026**

Status: tested academic prototype using synthetic data. Proposed operational targets and responsibilities require store approval. This plan does not certify the store's production system.

## 1. Scope
Local PostgreSQL 17 in Docker (`dba-postgres`, `school_db`), products, inventory, inventory_transactions, inventory_audit, app_users and low_stock_items view; keys, indexes, stored procedure, trigger and access rules. Aiven PostgreSQL 18 is the off-site copy. CloudBeaver is the management interface. Real customer records, payment systems and production credentials are excluded.

## 2. Recovery objectives
Proposed RPO: 24 hours (maximum tolerable loss of inventory changes). Proposed RTO: 30 minutes from recognition of a database outage to verified availability. These are proposed targets, not a reconstruction of the missing original SMAART mission.

## 3. Rationale
Daily stock reconciliation and replenishment need recent quantities; a one-day gap may be reconciled from authorized paper records. A 30-minute recovery target limits disruption during a shift. The store manager must approve these assumptions. Full host loss and cloud cutover have not been timed.

## 4. Backup design
A custom-format full pg_dump is scheduled at 02:00 Thailand time each day. The existing script checks nonzero size, archive listing and source/destination SHA256; it removes local dumps older than seven days after successful backup. The gap between successful backups on 30 November 02:00:02 and 4 December 13:41:35 was about 107 hours 42 minutes, so a continuous 24-hour RPO was not achieved. Docker restart policy and scheduler catch-up/retry were configured on 4 December; manually triggered task succeeded. Unattended success remains to be observed. An off-site refresh at least daily is proposed, not automated or demonstrated.

## 5. Locations
Local: D:/MixueBackups. Off-site: Aiven service in Singapore, database mixue_cp4_cloud, imported and validated on 4 December. Independent cloud restore target mixue_cp4_restore. The cloud dump itself was saved locally; the remote database is a point-in-time copy, not continuous replication or an independent immutable archive. Proposed: encrypted daily export to a separately controlled off-site location plus offline copy; confirm budget and provider expiry first.

## 6. Protection
Cloud TLS verify-full with provider CA, TLS 1.3, restricted IP allowlist, rejected wrong password, read-only staff SELECT permitted and DELETE denied. No passwords, CA files, dumps or private records in Git. D: BitLocker reported 0% encrypted. One AES-256 7z archive with encrypted headers was decrypted successfully and SHA256 matched. Other raw dumps remain unencrypted; automatic encryption and off-site key custody are open controls. Restrict filesystem access, keep archive passphrase separately in an approved password manager, and use a protected volume before handling real data. Do not claim TLS protects data at rest.

## 7. Tested recovery
1. Stop application writes and alert the manager; do not overwrite the original.
2. Choose the latest known-good backup and trusted checksum. If encrypted, decrypt into an authorized temporary location.
3. Verify SHA256 and archive list. Restore into a new test database using pg_restore with exit-on-error and single transaction.
4. Compare saved snapshot counts and content; check keys, procedure and trigger. Test sale inside BEGIN/ROLLBACK. Reapply privileges when using --no-acl, and verify staff access.
5. Manager approves cutover only after verification; reconcile newer paper transactions, then reopen service. Clean temporary plaintext under approved policy.

Measured 30 November: pg_restore 0.2579662 s; full recovery workflow 154.7829343 s (2.58 min), checks passed. On 4 December encrypted restore exit 0, six matching counts and functional sale 15 -> 14 -> 15 after rollback. Recorded timer 113.4140842 s includes manual gaps and is not pure command duration. Two further automated restore tests on 4 December recorded command durations of 0.210765 and 0.1496971 seconds, and helper workflow durations of 1.124812 and 0.9563493 seconds, respectively. Both passed SHA256, snapshot counts and procedure/trigger presence checks. The second test is preserved in docs/logs/final-script-recovery.txt. These laboratory drills do not prove full business RTO under host loss. Cloud restore exit 0; counts, keys and logic recovered.

## 8. Roles and contacts
Store manager: incident owner and cutover approval; contact via approved store contact list. Shift leader: record outage and paper stock changes; inform manager. Assigned IT custodian: backups, hashes, restore and access checks. Alternate IT contact: nominated by manager; Aiven support through authorized console. Actual names/contact details and acceptance are pending; keep private contact list outside Git.

## 9. Scenarios
| Scenario | Response | Acceptance |
|---|---|---|
| Accidental deletion | Stop writes; restore known-good snapshot to separate DB; recover missing records with approval | Counts/content verified; reconcile later changes |
| Docker/host failure | Check power and Docker; start service; if host lost rebuild on clean host or assess cloud copy | Verify backup age, keys, logic and staff access |
| Ransomware or stolen laptop | Isolate affected machine; preserve evidence; use clean host and independently protected copy; rotate compromised credentials | Clean restore, security review, manager sign-off |
| Cloud/network outage | Continue local system if safe; record paper changes; do not expose service by disabling TLS | Connection restored and data reconciled |

## 10. Testing and review
Daily: verify success log and newest backup age. Weekly: verify archive and hash, review missed tasks. Monthly: timed isolated restore including access and functional checks. Quarterly and after major changes: rehearse host loss, review targets, cloud expiry, encryption and contacts. These are proposed operational frequencies. Record owner, date, result and corrective action.

Evidence: docs/logs/cp3/recovery_summary.txt, restore_timing.txt, checksum_verification.txt, integrity_verification.txt; docs/logs/final-backup.log, scheduler-settings.txt, encryption-verification.txt, encrypted-restore-timing.txt and matching counts; docs/cp4-evidence.md. Open issues: unattended backup follow-up, encrypted storage for all copies, independent off-site schedule, original SMAART targets, and classmate runbook test.
