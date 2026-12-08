# Peer runbook usability test

**Project:** Mixue Muak Lek synthetic inventory database / ROOTED Package (Testify & Exchange)
**Test date:** 8 December 2026 (Thailand time)
**Participant:** P01 (classmate; full name recorded in the separate teacher copy)
**Duration:** 10 minutes, as reported by the student
**Outcome:** PASS with minor assistance (not fully independent)

## Objective and test conditions
The classmate used the staff runbook to inspect the backup workflow, query the local inventory, explain the simulated outage procedure and verify an isolated recovered database. The prototype uses synthetic data. No destructive restore into school_db was required. The student reported the Docker and oral scenario checks as passed.

| Task | Actual result | Evidence |
|---|---|---|
| 1. Check Docker | PASS; cloudbeaver and dba-postgres running | Fig. 1; student report |
| 2. Locate latest backup | PASS; mixue_backup_20261208_122953.dump, 25,891 bytes | Fig. 2 |
| 3. Interpret backup status | PASS; final workflow completed at 12:29:56; earlier FAILED records retained | Fig. 3 |
| 4. Query local inventory | PASS; 30 products, 30 inventory rows, 4 low-stock items | Figs. 4-6 |
| 5. Explain incident response and safe recovery | PASS, student-reported oral check; answers were not transcribed | Student report |
| 6. Verify isolated recovery | PASS after assistance; mixue_staff authenticated, 30 products, 30 inventory rows, 4 low-stock items; joined details returned | Figs. 7-11 |

Individual assistance levels for tasks 1-5 were not separately recorded. The overall session was reported as requiring minor assistance.

## Observed issue and correction
During recovery connection setup, CloudBeaver displayed `FATAL: password authentication failed for user "mixue_staff"`. The student received troubleshooting instructions to reset the local PostgreSQL role password securely and update the saved CloudBeaver connection. The precise remediation performed was not logged, but the subsequent photograph of `SELECT current_database(), current_user;` confirms successful authentication as `mixue_staff` on `mixue_restore_test_20261208_123019_22e91f`. Follow-up queries returned the expected counts. No password is included here.

## Actual participant feedback
> Everything went very smoothly.

## Improvement and follow-up
Based on the observed login issue, a version 2 runbook clarification has been prepared with an authentication troubleshooting step and an explicit recovery-database identity/count check. The revision is present in staff-runbook.md in this package; have the participant review or repeat the affected step if possible. The successful post-error recovery queries are evidenced; a separate full runbook-v2 retest has not been reported. Do not claim an independent second session.

## Evidence index
Photos are cropped to relevant application areas to reduce unrelated personal information. Source files are retained by the student. Photographs show results; they do not independently prove who operated the computer or the duration of the session.

- Figure 1: [01-docker-running.jpg](screenshots/peer-test/01-docker-running.jpg) — Docker Desktop: cloudbeaver and dba-postgres running. (source 15975.jpg)
- Figure 2: [02-backup-file.jpg](screenshots/peer-test/02-backup-file.jpg) — Backup properties: mixue_backup_20261208_122953.dump; 25,891 bytes; 12:29:54. (source 15976.jpg)
- Figure 3: [03-backup-log.jpg](screenshots/peer-test/03-backup-log.jpg) — Backup log: December 6-8 failures, then successful December 8 recovery and final backup. (source 15977.jpg)
- Figure 4: [04-local-products.jpg](screenshots/peer-test/04-local-products.jpg) — Local school_db: product listing, 30 returned rows. (source 15979.jpg)
- Figure 5: [05-local-inventory.jpg](screenshots/peer-test/05-local-inventory.jpg) — Local school_db: inventory listing, 30 returned rows. (source 15980.jpg)
- Figure 6: [06-local-low-stock.jpg](screenshots/peer-test/06-local-low-stock.jpg) — Local low-stock view: four products below the threshold of five. (source 15981.jpg)
- Figure 7: [07-recovery-authentication.jpg](screenshots/peer-test/07-recovery-authentication.jpg) — Independent recovery database: current_user = mixue_staff. (source 15982.jpg)
- Figure 8: [08-recovery-products.jpg](screenshots/peer-test/08-recovery-products.jpg) — Recovery database: product COUNT(*) = 30. (source 15983.jpg)
- Figure 9: [09-recovery-inventory.jpg](screenshots/peer-test/09-recovery-inventory.jpg) — Recovery database: inventory COUNT(*) = 30. (source 15984.jpg)
- Figure 10: [10-recovery-low-stock.jpg](screenshots/peer-test/10-recovery-low-stock.jpg) — Recovery database: four low-stock records. (source 15985.jpg)
- Figure 11: [11-recovery-details.jpg](screenshots/peer-test/11-recovery-details.jpg) — Recovery database: joined product and inventory details, 30 returned rows. (source 15986.jpg)
