\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
    IF current_database() NOT LIKE 'mixue_restore_test_%' THEN
        RAISE EXCEPTION 'Only recovery test databases are allowed';
    END IF;
END;
$$;

GRANT USAGE ON SCHEMA public
TO mixue_admin, mixue_staff;

GRANT SELECT, INSERT, UPDATE, DELETE
ON public.products,
   public.inventory,
   public.inventory_transactions,
   public.inventory_audit,
   public.app_users
TO mixue_admin;

GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA public
TO mixue_admin;

REVOKE ALL PRIVILEGES
ON public.products,
   public.inventory,
   public.inventory_transactions,
   public.inventory_audit,
   public.app_users,
   public.low_stock_items
FROM PUBLIC, mixue_staff;

GRANT SELECT
ON public.products,
   public.inventory,
   public.inventory_transactions,
   public.inventory_audit,
   public.low_stock_items
TO mixue_staff;

GRANT SELECT ON public.low_stock_items
TO mixue_admin;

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
public.record_sale(BIGINT, INTEGER),
public.record_receipt(BIGINT, INTEGER),
public.adjust_stock(BIGINT, INTEGER, TEXT)
TO mixue_admin;

COMMIT;

\echo RECOVERY ROLE PERMISSIONS APPLIED
