# Mixue Muak Lek — inventory resilience handover
**One-page organisation summary | Academic prototype | 8 December 2026**

Purpose: protect inventory information and support replenishment and recovery. The prototype uses synthetic products and users; it does not connect to the store's production system.

Available: 30 products and inventory records, low-stock view (4 items), IN/OUT/ADJUST procedures with input checks, transaction history and automatic audit. Staff can inspect stock, while the administrator executes stock procedures. A peer successfully queried the isolated restored database using the staff account.

Proven in the lab: CP3 full drill 154.7829343 seconds; latest local restore command 0.1354956 seconds, helper workflow 0.9733859 seconds. Six dataset counts and hashes matched the original, local recovery and Aiven snapshot. Local/restore role tests and cloud business tests passed. The 5 December OneDrive download/restore test matched archive and dump hashes; 8 December encrypted folder-copy protection passed. Peer runbook test: PASS with minor assistance, 10 minutes.

Daily routine: verify Docker, latest successful backup and full protection completion, report failures or a copy older than 24 hours, and keep authorized paper stock records during downtime. Staff should not use admin credentials or overwrite the original database. Manager approves reopening after IT verifies the recovery.

Original S1 objectives as reconciled in the project record: RPO 24 hours; RTO two hours; 30-day retention. Lab RTO demonstrated; historical RPO not consistently met. Three 02:00 runs failed on 6–8 December. Raw dumps remain unencrypted at filesystem level; final remote synchronization, external-port denial and cloud ordinary-role permissions need validation. Cloud snapshot is not live replication. Nominate primary and alternate IT custodians and review service cost/expiry, key custody and recovery drills before any real deployment.
