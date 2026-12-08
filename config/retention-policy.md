# Backup Retention Policy

Updated: 2026-12-08

## Local retention

The local PostgreSQL backup script uses a 30-day
retention window for matching raw database backups.

## Protected backups

- AES-256 encrypted archives.
- SHA256 integrity verification.
- Offsite folder copying.
- Restricted filesystem access.
- Passwords stored separately from backup archives.

## Recovery safeguards

Never remove the last verified good backup during
an outage. Verify backup integrity before restoration.

Encrypted archives and remote copies require separate
retention management and periodic review.

## Known limitations

A 30-day retention window does not guarantee 30
successful daily backups.

Docker unavailability caused scheduled backup
failures on December 6, 7 and 8.

Backup operations recovered successfully on
December 8, 2026.

Continuous 24-hour RPO has not yet been demonstrated.

Remote cloud synchronization must be independently
verified. Raw dumps are not automatically encrypted
at the filesystem level.

Never publish database backups, passwords or keys
in the GitHub repository.
