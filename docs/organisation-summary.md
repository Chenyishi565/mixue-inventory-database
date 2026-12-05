# Mixue Muak Lek — inventory resilience handover
**One-page organisation summary | Academic prototype, 4 December 2026**

Purpose: protect the store's inventory information so staff can find stock quantities and recover from accidental loss. The prototype uses synthetic products and users; it is not a live store deployment.

What is available: a PostgreSQL inventory database, low-stock view, sale procedure that checks quantities, transaction history and automatic audit record. A successful sale updates stock and records the movement together; invalid sales are refused. A separate cloud copy was tested with secure connections and restricted staff access.

What was proven: the 30 November recovery workflow completed in approximately 2.58 minutes in a small test environment. On 4 December, an encrypted archive was unlocked, its checksum matched and the database was restored with matching counts and working stock logic. A cloud backup also restored successfully to a separate database. Two automated helper tests passed, with the second restore command taking 0.150 seconds and its script workflow 0.956 seconds (excluding outage recognition and business cutover).

Daily routine: check the backup log after opening, tell IT if the latest copy is over 24 hours old, and keep a paper record of changes during downtime. Staff should not use the administrator login or overwrite the database. Manager approval is required before switching to recovered data.

Important limitations: missed backups occurred when Docker was unavailable. Catch-up and retry settings were changed; automatic success still needs observation. Only one archive was tested for encryption; raw local copies remain unencrypted. The cloud copy is not automatically synchronized and service availability/cost must be reviewed. Proposed targets are 24-hour data-loss window and 30-minute restoration; manager approval and realistic outage drills are needed.

Handover: nominate a primary and alternate IT custodian; keep private contact and password records separately. Use the staff runbook and review recovery monthly. The repository contains synthetic demonstration scripts and sanitized evidence, not production data.
