# Mixue Inventory Database — ROOTED Package
Mixue Muak Lek | Synthetic academic prototype | 8 December 2026

## Start here
- [Final defense report](Mixue_Final_Defense_Report.pdf)
- [Submission and evidence map](docs/submission-status.md)
- [Ten-point disaster recovery plan](docs/final-dr-plan.md)
- [Backup schedule](config/backup-schedule.md) and [retention](config/retention-policy.md)
- [Staff runbook](docs/staff-runbook.md) and [peer test record](docs/runbook-test-feedback.md)
- [Script guide](scripts/README.md), [technical acceptance](docs/package-final-acceptance.md), [SMAART results](docs/smaart-results.md)
- [Decision log](docs/decision-log.md), [AI ledger](docs/ai-use-ledger.md), [weekly progress](docs/weekly-progress-log.md)
- [Organisation summary](docs/organisation-summary.md), [Exchange](docs/exchange.md), [Decide](docs/decide-reflection.md), [CP4 historical evidence](docs/cp4-evidence.md)

## Current status
The local PostgreSQL 17.11 prototype contains 30 products, 30 inventory rows, 2 synthetic users, 1 stock transaction, 1 audit row and 4 low-stock rows. Three stock procedures and an audit trigger passed local, isolated recovery and cloud business tests. Local role authorization and actual staff login to the recovered database were verified. The selected backup was verified and restored; all six content hashes and counts matched the local, recovered and Aiven snapshots. Peer test passed with minor assistance (10 minutes); 11 cropped exhibits are included.

## Limitations
Historical RPO failures; the next unattended integrated backup is pending. Local 30-day retention is configured, not 30 proven daily copies. Remote folder sync for the final snapshot, external-port denial and cloud ordinary-role authorization remain unverified. OneDrive download/restore was tested for the older 5 December snapshot. Raw dumps are not filesystem-encrypted. The eight-distinct-date Git requirement was not met in the previously supplied history; actual final history/push must be checked. Separate version-2 runbook retest not reported. No production deployment is claimed.

Repository: https://github.com/Chenyishi565/mixue-inventory-database
This is a reviewed staged-tree archive, not proof of a new commit or submission. Do not publish raw dumps, secrets or identifiable peer information. The named peer PDF is for the instructor only and is deliberately not part of the public repository update.
