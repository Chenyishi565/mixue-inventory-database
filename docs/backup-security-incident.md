# Backup Access Control Incident

Date: 2026-12-05

## Incident
At 18:00, PostgreSQL backup creation and SHA256
verification succeeded, but the encryption workflow
failed after NTFS access permissions were tightened.

## Root Cause
The backup operator could not access the protection
script and could not write to protection.log.

## Corrective Action
Explicit file-level permissions were granted to
the authorized backup operator without restoring
access for general Windows user groups.

## Verification
- Protection script exit code: 0.
- Scheduled task result: 0.
- PostgreSQL backup: PASS.
- SHA256 verification: PASS.
- AES-256 encryption: PASS.
- Offsite folder copy: PASS.
- Latest successful backup: 18:05:31.

## Lessons Learned
Security changes must be followed by functional
regression testing under the actual scheduled-task
user account.

NTFS access control does not replace encryption.
Cloud synchronization must be verified separately.
