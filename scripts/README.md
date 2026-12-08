# Script guide
Existing backup.ps1 is retained from the repository and has actual execution evidence. The new verify-backup.ps1 and restore.ps1 passed two tests in the student's environment on 4 December 2026. They expect Windows PowerShell and Docker PostgreSQL 17 with the CP4 schema. They do not manage passwords, auto-encrypt backups, or configure the scheduler. Run on synthetic data only.

Use a trusted previously recorded checksum (not a hash freshly calculated from a suspect file). Example from 4 December:

```powershell
$File = 'D:\MixueBackups\decrypt_test_v2\mixue_backup_20261204_134134.dump'
$Hash = '1D88A6353335DB5B7E0538DEB401BD6885EC1FBEDA6415B9923CF9A504F7A01F'
.\scripts\verify-backup.ps1 -BackupFile $File -ExpectedSha256 $Hash
.\scripts\restore.ps1 -BackupFile $File -ExpectedSha256 $Hash -ExpectedCountsFile .\config\sample-snapshot-counts.txt
```

The sample counts belong only to the 4 December CP4 snapshot. For new backups capture the corresponding baseline. Restore creates a unique isolated database and keeps it for inspection; do not use it as production. `--no-acl` means access grants must be reapplied before any cutover. Inspect procedure/trigger, test a sale with rollback, compare content and constraints. Record actual output; see docs/logs/final-script-recovery.txt and final-script-verification.txt for the saved second test. Delete temporary decrypted host file only after authorized verification and when no longer needed.

## 8 December final snapshot and reproducibility
For a new empty lab database only, run database/cp4_logic.sql with psql (it creates the initial objects and tests). Do not run the schema export as well. Run package_seed.sql, package_stock_logic.sql and the integrity/stock tests. Provision local mixue_admin and mixue_staff login roles and passwords separately using approved IT procedures; the repository does not include credentials or a tested from-scratch role bootstrap. Apply equivalent table and sequence permissions before role tests. package_security.sql hardens the existing roles; package_recovery_permissions.sql is guarded to allow only mixue_restore_test_ databases. Run package_role_tests.sql and package_permission_check.sql after grants. Use package_snapshot_checks.sql under a consistent UTC timezone to compare datasets. All test SQL is for synthetic data only; sequence increments need not roll back.

Final 8 December backup: mixue_backup_20261208_122953.dump, SHA256 10D7D49EF59C9C9012C8323C0ED3D8143C2E73A07376A89A8A1FB9ACA4E02610. Use config/package-snapshot-counts-20261208.txt for this snapshot; the sample-snapshot-counts file remains a historical four-product baseline. The restore helper excludes ownership and ACLs, so apply recovery permissions and verify actual roles before approval.

Scheduled deployment expects D:/MixueBackups/backup.ps1 and protect-backups.ps1, the authorized Windows task identity, 7-Zip, a DPAPI-protected passphrase and an available university OneDrive folder. Password is supplied to 7-Zip via process arguments; local privileged process inspection is a residual risk. Do not publish secrets. The protection script tests archives and copies to the local sync folder, not the remote service itself. The supplied repository script was statically inspected; byte-for-byte equality with the installed Windows script and a fresh run are not established by this archive.
