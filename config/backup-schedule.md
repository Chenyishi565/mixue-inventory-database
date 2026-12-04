# Backup schedule
- Existing Windows task: Mixue PostgreSQL Daily Backup; daily 02:00 ICT (UTC+7).
- Existing script: D:/MixueBackups/backup.ps1. Docker Desktop and database must be available.
- 4 December settings: StartWhenAvailable=True, RestartCount=3, RestartInterval=PT5M. Docker restart policy unless-stopped. Script exits 1 on caught failure.
- Manual task run at 13:41 on 4 December: exit 0, 21,132-byte backup, SHA256 verified. Next scheduled run: 5 December 02:00; unattended result pending.
- Proposed daily owner check: review log and file age after opening; escalate if older than 24 hours or failure. Do not wait for next scheduled task if a failure is found.
- Proposed daily encrypted off-site refresh; no automated transfer has been tested. Review cloud service cost/expiry and verify restoration before depending on it.
- Configuration evidence: docs/logs/scheduler-settings.txt and scheduler-result.txt. Task identity and permissions must be checked on a replacement computer.
