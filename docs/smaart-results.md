# SMAART results — original S1 reconciliation
Source: 202100275_S1_Requirements.pdf, saved 3 November 2026, requirements REQ-01–09. Evidence through 4 December 2026.

| Original requirement | Observed outcome | Assessment |
|---|---|---|
| REQ-01: Create, view and update at least 30 synthetic inventory items | Four products and inventory rows in verified snapshot | Not met |
| REQ-02: Trace received, used and adjusted stock with date, quantity and user | Sale and quantity audit demonstrated; other movement types not fully tested | Partial |
| REQ-03: Primary and foreign keys; reject invalid references | Keys restored; invalid-reference test evidence must be retained | Implemented; negative test to confirm |
| REQ-04: At least two roles; deny staff administrative actions | Admin and staff, tested staff restrictions | Demonstrated |
| REQ-05: Authentication, no public database port, synthetic passwords | Authentication and restricted cloud access tested; local port exposure not independently confirmed | Partial |
| REQ-06: One valid backup per 24 hours; retain 30 days | Missed backups; original script retains seven days | Not met; revised policy proposed |
| REQ-07: RPO at most 24 hours | Over four days between verified backups 30 Nov–4 Dec | Not consistently met |
| REQ-08: RTO within two hours | CP3 full drill approximately 155 seconds; automated restore workflow 0.9563493 seconds | Met in tested prototype scenario only |
| REQ-09: 100% row-count and checksum match | Six count checks matched; backup SHA256 matched after decryption | Demonstrated for tested snapshot |

This separate synthetic prototype protects inventory items, balances and stock movement history, not Mixue's live system. The student is accountable for testing and reporting results; branch staff responsibilities remain proposed. No untested target is claimed as achieved. The original 30-day retention and two-hour RTO replace the incorrect provisional figures in earlier drafts.
