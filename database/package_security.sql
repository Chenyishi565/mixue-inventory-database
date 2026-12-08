\set ON_ERROR_STOP on

BEGIN;

REVOKE INSERT, UPDATE, DELETE, TRUNCATE
ON public.inventory_transactions
FROM mixue_staff;

REVOKE EXECUTE ON PROCEDURE
public.record_sale(BIGINT, INTEGER)
FROM PUBLIC, mixue_staff;

REVOKE EXECUTE ON PROCEDURE
public.record_receipt(BIGINT, INTEGER)
FROM PUBLIC, mixue_staff;

REVOKE EXECUTE ON PROCEDURE
public.adjust_stock(BIGINT, INTEGER, TEXT)
FROM PUBLIC, mixue_staff;

GRANT EXECUTE ON PROCEDURE
public.record_sale(BIGINT, INTEGER)
TO mixue_admin;

GRANT EXECUTE ON PROCEDURE
public.record_receipt(BIGINT, INTEGER)
TO mixue_admin;

GRANT EXECUTE ON PROCEDURE
public.adjust_stock(BIGINT, INTEGER, TEXT)
TO mixue_admin;

GRANT USAGE, SELECT ON SEQUENCE
public.inventory_transactions_transaction_id_seq,
public.inventory_audit_audit_id_seq
TO mixue_admin;

DO $$
BEGIN
    IF has_table_privilege(
        'mixue_staff',
        'public.inventory_transactions',
        'INSERT'
    ) THEN
        RAISE EXCEPTION 'Staff still has INSERT permission';
    END IF;

    IF has_function_privilege(
        'mixue_staff',
        'public.record_sale(bigint,integer)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'Staff still has sale permission';
    END IF;
END;
$$;

COMMIT;

\echo PACKAGE PERMISSION HARDENING PASSED
