# Docker Availability Incident and Recovery

## Incident date
2026-12-06 to 2026-12-08

## Root cause
Following a Windows system update, Docker Desktop
was unavailable during the scheduled backup window.

## Impact
Scheduled backups failed on December 6, 7 and 8.
The backup completion gap exceeded 66 hours.
The 24-hour RPO target was not consistently met.
No actual data loss was confirmed.

## Corrective actions
- Restarted Docker Desktop.
- Verified PostgreSQL connectivity.
- Configured the container restart policy to always.
- Manually triggered the scheduled backup task.
- Verified backup integrity and encryption.

## Recovery results
- PostgreSQL readiness: PASS
- Scheduled task exit code: 0
- Backup size: 21132 bytes
- SHA256 verification: PASS
- AES-256 encryption: PASS
- Offsite folder copy: PASS
- Recovery completed: 2026-12-08 12:12:06

## Preventive actions
- Enable Docker Desktop startup at Windows sign-in.
- Check backup freshness after operating system updates.
- Verify the next unattended scheduled backup.
- Investigate independent backup hosting.

## Evidence
- docs/logs/backup-recovery-20261208.txt
- docs/logs/scheduler-recovery-20261208.txt
- docs/logs/encryption-recovery-20261208.txt
- docs/logs/docker-restart-policy-20261208.txt
