# Staff runbook — keeping inventory safe
Audience: shift leader or store manager. No database experience assumed. Version 2. Peer test on 8 December 2026 passed with minor assistance; see runbook-test-feedback.md.

## Every morning: check your safety copy
1. Open the backup computer and make sure Docker Desktop is running. Ask IT if it is not.
2. Open File Explorer, enter D:/MixueBackups, and open backup.log in Notepad. Look at the last dated lines.
3. Look for SUCCESS and today's date. Check that a new .dump file exists. If the newest successful copy is older than one day or the log says FAILED, tell the manager and IT immediately.
4. Keep stock changes on the approved paper sheet while the system is down. Do not write passwords on the sheet.

## Make an extra safety copy (authorized staff only)
1. Open Windows Task Scheduler from the Start menu. Find Mixue PostgreSQL Daily Backup.
2. Right-click it and choose Run. Do not change settings or run the unrelated backup task.
3. When the task is Ready, refresh the folder and check the newest file and SUCCESS line. A Ready status alone does not prove success.
4. Ask IT to protect the copy and send it to the approved off-site location. Do not email the file or upload it to GitHub.

## When inventory cannot be opened
1. Note the time and what you saw. Inform the shift leader and IT. If suspicious activity is present, disconnect the affected computer from the network and do not delete evidence.
2. Ask the manager to pause database changes. Use the paper record for stock movements.
3. Tell IT the last known time when the data was correct. IT will choose a verified safety copy, unlock it if needed, and restore it to a separate test database. Never replace the original yourself.
4. With IT, open the restored inventory list in CloudBeaver (see docs/screenshots/02-cloudbeaver-local.png). Compare a few product quantities with the saved list and paper records. IT checks all counts and rules.
5. Manager decides when to reopen the system. Enter missing paper changes once only, with approval. Record the time service resumed.

## IT handoff
Use scripts/verify-backup.ps1 and scripts/restore.ps1; see scripts/README.md. Reapply restricted roles before any production cutover. If the cloud copy is older than the needed recovery point, explain the gap; do not assume it is synchronized.

Example: on 4 December, a verified backup contained 4 products, 4 inventory rows, 2 application users, 1 stock movement and 1 audit entry. These are sample counts, not universal expected values. In a later backup use the counts recorded for that backup.

## Recovery login and verification - version 2

If CloudBeaver reports a password authentication failure, do not repeatedly guess or share passwords. Ask IT to check the connection and PostgreSQL staff account. CloudBeaver's web login and the database login are different. IT can securely reset the database role password and update the saved connection if authorized.
Use the isolated recovery connection with the read-only mixue_staff account. Run SELECT current_database(), current_user; before checking stock. For the 8 December snapshot, the expected database is mixue_restore_test_20261208_123019_22e91f. Check SELECT COUNT(*) FROM public.products; and SELECT COUNT(*) FROM public.inventory; (30 each), and SELECT * FROM public.low_stock_items; (4 rows). Compare against the baseline for the selected backup, not these counts for every future backup.
The scheduled workflow includes encryption and an offsite folder copy; IT must independently verify remote synchronization. Check Docker and backup freshness after Windows updates. Escalate a failed backup or a last good copy older than 24 hours. Never overwrite school_db.
This clarification was prepared following the observed login issue. Successful queries after the error were evidenced; a separate version-2 retest has not been reported.
