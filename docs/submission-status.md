# Submission status and evidence map
**Prepared 4 December 2026 | Academic prototype | Review before submission**

The source Git archive identifies commit `a02448a2ea315fc1a842c09d45da3eae2d7bf5ae`. The student reported 13 commits before the final evidence commit and a successful push of that additional commit (14 total). The ZIP does not include Git history; the reported single date must be checked with `git log --all --format="%ad" --date=short`. This revised package is not itself a pushed Git commit.

| Requirement | Status | Evidence location |
|---|---|---|
| Ten-point DR plan (6 marks) | Draft complete; approval and controls pending | docs/final-dr-plan.md |
| Backup strategy and evidence (4 marks) | Lab tests passed; recurring protection incomplete | config/, scripts/, docs/logs/ |
| Staff runbook (3 marks) | Version 1 ready for peer test | docs/staff-runbook.md |
| Peer test (2 marks) | Not yet performed | docs/runbook-test-feedback.md |
| Decision and AI ledger (2 marks) | Drafts; student review required | docs/decision-log.md; docs/ai-use-ledger.md |
| Summary, SMAART, Exchange, Decide (3 marks) | Drafts; original mission and personal reflection need review | docs/organisation-summary.md; docs/smaart-results.md; docs/exchange.md; docs/decide-reflection.md |

## Outstanding actions
- Run the 5 December 02:00 task unattended and capture the real result; investigate failure if any.
- Obtain original S1/S2 targets and compare verbatim. RPO 24 h and RTO 30 min are proposed, not approved originals.
- Observe one real classmate using the runbook, record confusion, revise and retest. No feedback is fabricated.
- Protect all retained backups and arrange a separately controlled recurring off-site copy. One encrypted archive and a point-in-time cloud database do not prove these controls.
- Confirm original assignment deadlines and live defense requirements; seek teacher guidance for the eight-date requirement. Do not backdate commits.
- Review all content and evidence for credentials or private data before uploading. The archive deliberately excludes raw dumps. No full privacy audit or new database execution was performed by the report compiler.

## Measured evidence
| Test | Result |
|---|---|
| CP3 restore command / complete drill | 0.2579662 s / 154.7829343 s |
| Encrypted restore manual timer | 113.4140842 s, includes manual gaps |
| Automated helper test 1 | restore 0.210765 s; workflow 1.124812 s |
| Automated helper test 2 | restore 0.1496971 s; workflow 0.9563493 s |
| Snapshot counts (products, inventory, app_users, transactions, audit, low stock view) | 4, 4, 2, 1, 1, 1 |
| Functional encrypted restore | sale 15 to 14; audit entry; rollback to 15 |
| Backup schedule | 02:00 daily; manual run successful 4 Dec; unattended follow-up pending |

The recovery times are measured on a small synthetic database, not proof of production recovery time. The independent encrypted restore and script tests did not overwrite school_db.
