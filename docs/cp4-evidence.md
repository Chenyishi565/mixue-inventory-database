# CP4 - Procedures, Triggers and the Cloud Copy

**IT321–IT352 Database Administration and Applications | Mixue | 4 December 2026**

Student ID: 202100275
Repository: https://github.com/Chenyishi565/mixue-inventory-database

Source snapshot: a02448a2ea315fc1a842c09d45da3eae2d7bf5ae

## 1. Scope and environment

The Mixue inventory database uses local PostgreSQL 17.11 (school_db) and Aiven PostgreSQL 18.7 (mixue_cp4_cloud). The original local database was retained. A separate Aiven database, mixue_cp4_restore, was used for recovery. Local tests were recorded on 30 November 2026; cloud tests and recovery on 4 December 2026. The SQL script database/cp4_logic.sql includes schema, synthetic seed data, routines and tests; it is intended for a new empty database only.

## 2. Stored procedure and transaction control

record_sale(bigint, integer) validates positive product ID and quantity, checks active product and available stock, and locks the inventory row with FOR UPDATE. It updates inventory and inserts an OUT record into inventory_transactions. Local CALL record_sale(1,3) committed stock 18 to 15 and created one transaction and one audit row. A second transaction called record_sale(1,1), then attempted 999 units; RAISE EXCEPTION reported available stock 14. ROLLBACK restored stock to 15 and both counts to 1. The supplied local test log ends with CP4 local SQL tests passed.

## 3. Trigger and audit

trg_inventory_audit is an AFTER UPDATE OF quantity_on_hand row trigger with an OLD/NEW difference condition. audit_inventory_change() records product ID, old and new quantity, CURRENT_USER and timestamp. The local committed sale generated an audit entry 18 to 15. The cloud test generated 15 to 13 with avnadmin; rollback removed the temporary transaction and audit row.

## 4. Cloud migration and validation

The local database was exported with pg_dump --no-owner --no-acl and imported using psql with ON_ERROR_STOP and a single transaction. Import created all five tables, the low-stock view, procedure, trigger and constraints. CloudBeaver screenshots show both local and cloud connections returning the same four inventory quantities. Cloud catalog queries returned five primary keys and three foreign keys; the local schema export defines the same keys. The cloud CALL record_sale(1,2) changed stock to 13, and rollback restored 15. CALL record_sale(1,999) raised Insufficient stock and rollback left the three relevant values unchanged (15, 1, 1).

| Object | Local | Cloud | Restored |

|---|---:|---:|---:|

| products | 4 | 4 | 4 |

| inventory | 4 | 4 | 4 |

| app_users | 2 | 2 | 2 |

| inventory_transactions | 1 | 1 | 1 |

| inventory_audit | 1 | 1 | 1 |

| low_stock_items (view) | 1 | 1 | 1 |

## 5. Security

The cloud connection used the provider CA with sslmode=verify-full. pg_stat_ssl reported ssl=true, TLSv1.3, TLS_AES_256_GCM_SHA384, 256 bits. A wrong administrator password was refused. The separate mixue_cloud_staff login could SELECT inventory (four rows) but DELETE and SELECT app_users were denied. The Aiven UI shows the inbound IP filter was updated and access became Restricted. No password, certificate, connection string or raw backup is included in this submission. The IP rule is service-wide; a changing campus public IP may require an allowlist update.

## 6. Backup and restore

PostgreSQL 18 pg_dump created a custom-format cloud backup (17,131 bytes). SHA-256 was independently recalculated from the supplied backup archive and matched the recorded hash: bf03f47880b6192f4e296a74d52c6e1385c0e62734494ea467460e059ce64fef. pg_restore used a single transaction and exit-on-error against mixue_cp4_restore, returning exit code 0. All six row counts, five PKs, three FKs, both routines and the trigger were verified. A restored CALL record_sale(1,1) changed stock 15 to 14 and produced an audit entry; rollback restored 15. The backup excluded ACLs/ownership, so restored privileges were not asserted to match.

## 7. Short answers (review in your own words)

Why should an application not connect with the administrator account?
An administrator can change or delete far more than an application needs. I use a restricted account so a mistake or compromised application has less impact.

If the local database is switched off, can people still use the cloud copy? Why?
Yes, if the Aiven service is running, reachable and the user is authorized. It is a separate database, not a live replica, so later local changes do not automatically appear in the cloud.

What did not move across cleanly, and how did you find out?
The database objects and tested data migrated successfully. Ownership and grants were deliberately excluded by --no-owner --no-acl, so I configured the cloud staff permissions separately and tested them. Initially the CA file was missing in the container, which caused the connection to fail; copying the correct certificate resolved it. The PostgreSQL 17 client warned about the 18 server, so I used PostgreSQL 18 tools for the cloud backup and restore.

## 8. Submission and limitations

The technical evidence is based on supplied logs and selected screenshots, not a fresh execution by the report author. The local schema was inspected, but a new full local catalog comparison was not captured here. The cloud restore did not test restored staff privileges. The live five-minute explanation and teacher-requested change remain to be completed without AI. Confirm student ID and the final pushed commit before submission.

## Evidence index

- [Local SQL test](logs/cp4_logic_test.log)
- [Local row counts](logs/local_row_counts.txt)
- [Cloud tests (sanitized)](logs/cloud-tests.txt)
- [Cloud recovery (sanitized)](logs/cloud-restore.txt)

**CloudBeaver cloud connection: inventory quantities 15, 4, 25, 9.**

![CloudBeaver cloud connection: inventory quantities 15, 4, 25, 9.](screenshots/01-cloudbeaver-cloud.png)

**CloudBeaver local connection: matching inventory quantities.**

![CloudBeaver local connection: matching inventory quantities.](screenshots/02-cloudbeaver-local.png)

**Aiven confirms updated IP filters and Restricted access.**

![Aiven confirms updated IP filters and Restricted access.](screenshots/03-network-restricted.png)

**Staff SELECT succeeds; DELETE and app_users SELECT are denied.**

![Staff SELECT succeeds; DELETE and app_users SELECT are denied.](screenshots/04-staff-permissions.png)

**Cloud backup file: 17,131 bytes.**

![Cloud backup file: 17,131 bytes.](screenshots/05-backup-file.png)

**Restore command exit code: 0.**

![Restore command exit code: 0.](screenshots/06-restore-exit.png)

**Restored audit trigger records 15 to 14; rollback returns stock to 15.**

![Restored audit trigger records 15 to 14; rollback returns stock to 15.](screenshots/07-restored-audit.png)
