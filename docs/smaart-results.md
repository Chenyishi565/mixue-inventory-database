# SMAART results - original S1 reconciliation
Updated 8 December 2026. Original requirement wording reconciled from the previous project record referencing 202100275_S1_Requirements.pdf.

| Requirement | Evidence and result | Assessment |
|---|---|---|
| REQ-01: Create, view and update at least 30 synthetic inventory items | 30 products and 30 inventory records; update and rollback tested | Demonstrated |
| REQ-02: Trace received, used and adjusted stock with date, quantity and user | IN, OUT, ADJUST procedures tested; transaction and audit records verified | Demonstrated in prototype |
| REQ-03: Primary and foreign keys; reject invalid references | Constraints restored; invalid inventory and transaction references rejected | Demonstrated |
| REQ-04: At least two roles; deny staff administrative actions | Admin executes all three procedures; staff denied writes, private user data and procedure execution; SET LOCAL ROLE tests passed locally and after isolated restore | Local authorization demonstrated |
| REQ-05: Authentication, no public database port, synthetic passwords | Cloud TLS verify-full; SCRAM host rule; Windows inbound block on wired/wireless TCP 5433; local access tested. Docker still binds all interfaces; independent external denial not verified; peer authenticated successfully as mixue_staff on the local recovery database | Partial |
| REQ-06: One valid backup per 24 hours; retain 30 days | Actual scheduled script uses AddDays(-30); backups on 6-8 December failed because Docker was unavailable; manually triggered workflow recovered on 8 December | Partial |
| REQ-07: RPO at most 24 hours | Backup completion gap 66 h 6 min 35 s between 5 Dec 18:05:31 and first recovery on 8 Dec 12:12:06. No actual loss confirmed | Not consistently met |
| REQ-08: RTO within two hours | CP3 full drill 154.7829343 s; latest pg_restore 0.1354956 s; helper workflow 0.9733859 s | Demonstrated in tested lab scenario only |
| REQ-09: 100% row-count and checksum match | Backup SHA256 matched; all six row counts and content hashes matched source, isolated restore and cloud; tests rolled back without changing compared data | Demonstrated for selected snapshot |

Evidence: docs/logs/package-seed-20261208.txt, package-integrity-tests-20261208.txt, package-stock-tests-20261208.txt, package-role-tests-20261208.txt, package-final-checksum-20261208.txt, package-final-restore-20261208.txt, package-source-content-20261208.txt, package-recovered-content-20261208.txt, package-cloud-after-tests-20261208.txt, package-network-security-20261208.txt and backup-recovery-20261208.txt.

This is a synthetic academic prototype, not a production certification. Cloud business tests used avnadmin; cloud ordinary-role authorization is not demonstrated by those tests. The Aiven database is a point-in-time copy, not live replication.
