\set ON_ERROR_STOP on
SET search_path TO public;

BEGIN;

SET LOCAL ROLE mixue_admin;

SELECT current_user AS tested_role;

DO $$
DECLARE
    v_id BIGINT;
    v_stock INTEGER;
BEGIN
    SELECT p.product_id, i.quantity_on_hand
    INTO STRICT v_id, v_stock
    FROM public.products p
    JOIN public.inventory i
        ON p.product_id = i.product_id
    WHERE p.product_code = 'MX-PKG-005';

    CALL public.record_receipt(v_id, 10);
    CALL public.record_sale(v_id, 3);
    CALL public.adjust_stock(v_id, v_stock, 'Admin role test');

    IF (SELECT quantity_on_hand
        FROM public.inventory
        WHERE product_id = v_id)
        IS DISTINCT FROM v_stock THEN
        RAISE EXCEPTION 'Admin stock test failed';
    END IF;
END;
$$;

\echo PASS: Admin can execute all three procedures

RESET ROLE;

SET LOCAL ROLE mixue_staff;

SELECT current_user AS tested_role;

SELECT COUNT(*) AS visible_products
FROM public.products;

SELECT COUNT(*) AS visible_inventory
FROM public.inventory;

DO $$
BEGIN
    BEGIN
        PERFORM 1 FROM public.app_users;
        RAISE EXCEPTION 'Staff can read private user data';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;

    BEGIN
        UPDATE public.inventory
        SET quantity_on_hand = 999
        WHERE product_id = 1;

        RAISE EXCEPTION 'Staff can update inventory';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;

    BEGIN
        INSERT INTO public.inventory_transactions
        (product_id, transaction_type, quantity, note)
        VALUES (1, 'IN', 1, 'Unauthorized test');

        RAISE EXCEPTION 'Staff can insert transactions';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;

    BEGIN
        CALL public.record_sale(1, 1);
        RAISE EXCEPTION 'Staff can execute sale procedure';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;

    BEGIN
        CALL public.record_receipt(1, 1);
        RAISE EXCEPTION 'Staff can execute receipt procedure';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;

    BEGIN
        CALL public.adjust_stock(1, 10, 'Unauthorized');
        RAISE EXCEPTION 'Staff can execute adjustment';
    EXCEPTION
        WHEN insufficient_privilege THEN
            NULL;
    END;
END;
$$;

\echo PASS: Staff cannot read private user records
\echo PASS: Staff cannot modify inventory
\echo PASS: Staff cannot insert transactions
\echo PASS: Staff cannot execute stock procedures

RESET ROLE;

ROLLBACK;

\echo ALL ROLE SECURITY TESTS PASSED
