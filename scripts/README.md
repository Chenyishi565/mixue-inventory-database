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
