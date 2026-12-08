# Final Disaster Recovery Plan
**Mixue Muak Lek inventory database | ROOTED Testify & Exchange | Updated 8 December 2026**

Status: tested academic prototype using synthetic data. Proposed operational targets and responsibilities require store approval. This plan does not certify the store's production system.

## 1. Scope
Local PostgreSQL 17 in Docker (`dba-postgres`, `school_db`), products, inventory, inventory_transactions, inventory_audit, app_users and low_stock_items view; keys, indexes, three stock procedures, trigger and access rules. Aiven PostgreSQL 18 is the off-site snapshot. CloudBeaver is the management interface. Real customer records, payment systems and production credentials are excluded.

## 2. Recovery objectives
Original S1 RPO target: 24 hours (maximum tolerable loss of inventory changes). Original S1 RTO target: two hours from recognition of a database outage to verified availability. These targets are reconciled with the original S1 requirements.

## 3. Rationale
Daily stock reconciliation and replenishment need recent quantities; a one-day gap may be reconciled from authorized paper records. A two-hour recovery target limits disruption during a shift. The store manager must approve these assumptions. Full host loss and cloud cutover have not been timed.

## 4. Backup design
A custom-format full pg_dump is scheduled at 02:00 Thailand time each day. The existing script checks nonzero size, archive listing and source/destination SHA256; it removes matching local raw dumps older than 30 days after successful protection. The age-based cleanup does not explicitly preserve the last known-good copy; a separate approved safeguard is recommended. The gap between successful backups on 30 November 02:00:02 and 4 December 13:41:35 was about 107 hours 42 minutes, so a continuous 24-hour RPO was not achieved. Docker restart policy and scheduler catch-up/retry were configured on 4 December; manually triggered task succeeded. An unattended run succeeded on 5 December before the integrated protection workflow was finalized. Runs on 6-8 December failed. The integrated workflow was manually triggered successfully on 8 December; the next unattended run and remote synchronization require verification.

## 5. Locations
Local: D:/MixueBackups. Off-site: Aiven service in Singapore, database mixue_cp4_cloud, imported and validated on 4 December. Independent cloud restore target mixue_cp4_restore. The latest 8 December snapshot is in mixue_package_final. The cloud dump itself was saved locally; the remote database is a point-in-time copy, not continuous replication or an independent immutable archive. Proposed: encrypted daily export to a separately controlled off-site location plus offline copy; confirm budget and provider expiry first.

## 6. Protection
Cloud TLS verify-full with provider CA, TLS 1.3, restricted IP allowlist, rejected wrong password, read-only staff SELECT permitted and DELETE denied. No passwords, CA files, dumps or private records in Git. D: BitLocker reported 0% encrypted. One AES-256 7z archive with encrypted headers was decrypted successfully and SHA256 matched. Raw dumps remain unencrypted at filesystem level. Automated AES-256 archive creation and local offsite folder copying were demonstrated on 5 and 8 December. A 5 December OneDrive download and restore matched archive and dump hashes (docs/logs/offsite-cloud-integrity.txt and offsite-cloud-recovery.txt). Independent remote synchronization of the final 8 December copy and offsite key custody remain separate controls. Restrict filesystem access, keep archive passphrase separately in an approved password manager, and use a protected volume before handling real data. Do not claim TLS protects data at rest.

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

Evidence: docs/logs/cp3/recovery_summary.txt, restore_timing.txt, checksum_verification.txt, integrity_verification.txt; docs/logs/final-backup.log, scheduler-settings.txt, encryption-verification.txt, encrypted-restore-timing.txt and matching counts; docs/cp4-evidence.md. Open issues: integrated unattended backup follow-up, protected raw storage, independently verified remote synchronization, continuous RPO, and separate peer runbook-v2 retest (not reported).


## Operational update - 8 December 2026

- The backup retention policy was revised to 30 days.
- Automated encryption and offsite folder copying were
  successfully demonstrated on December 5 and 8.
- Docker unavailability caused three scheduled backup failures.
- The December 8 recovery task completed successfully.
- Container restart policy: always.
- Continuous 24-hour RPO remains unachieved.
- The next unattended backup requires verification.
- Offsite folder copying does not by itself prove remote
  cloud synchronization.
- See docs/docker-availability-incident.md.

## Final snapshot and cloud verification - 8 December 2026

The selected backup is mixue_backup_20261208_122953.dump (25891 bytes). SHA256 matched the protection record. The backup was restored into a separate local database with exit code 0; pg_restore took 0.1354956 seconds and the helper workflow took 0.9733859 seconds. Six dataset counts and content hashes matched. Role permissions were reapplied because the restore used --no-acl; integrity, stock procedures and role tests passed.
Aiven PostgreSQL 18.7 database mixue_package_final was restored from the same snapshot with verify-full/TLS 1.3. All six content comparisons matched before and after rollback tests. Cloud tests ran as avnadmin; local role authorization is not evidence of cloud ordinary-role authorization.
Windows firewall blocks wired/wireless inbound TCP 5433; local loopback works. External-device denial is untested. Docker port publication is still on all interfaces.
The RPO target remains unmet historically; backup failures on 6-8 December were resolved on 8 December. The next unattended run must be checked. Thirty-day retention is a configured raw-file age window, not proof of 30 successful backups.
