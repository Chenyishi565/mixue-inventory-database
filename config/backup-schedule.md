# Backup schedule — 8 December 2026
- Windows task: Mixue PostgreSQL Daily Backup, daily 02:00 ICT (UTC+7).
- Actual task invokes D:/MixueBackups/backup.ps1. Repository script includes 30-day raw dump retention and calls protect-backups.ps1 for AES-256 archives and the OneDrive folder copy. Deployment paths, task identity, DPAPI secret and 7-Zip are prerequisites; no secret included.
- 4 December: catch-up/retry settings recorded (StartWhenAvailable, three retries, five-minute interval). 5 December 02:00 unattended backup succeeded before integrated protection was finalized.
- 6–8 December 02:00: failed because Docker was unavailable after the reported Windows update. On 8 December, restart policy changed to always; Docker Desktop must be available (automatic sign-in startup alone is not an unattended boot guarantee).
- 8 December 12:29:53 manually triggered task returned 0; final backup completed 12:29:56 with checksum, archive test and folder-copy verification. Next scheduled run: 9 December 02:00, not yet observed at report cutoff.
- Check backup age and full workflow status every morning; escalate failures or copies older than 24 hours. Verify remote sync separately and periodically test download/restore. Keep the last known-good copy under an approved policy; current raw-file cleanup is age-based and does not itself guarantee a last-good exception.
- Evidence: docs/logs/scheduler-settings.txt, scheduler-followup-20261205.txt, backup-recovery-20261208.txt, package-final-backup-followup-20261208.txt, package-final-checksum-20261208.txt.
