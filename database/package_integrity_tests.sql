\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    v_updated INTEGER;
    v_audit_before BIGINT;
    v_audit_after BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_audit_before
    FROM public.inventory_audit;

    UPDATE public.inventory
    SET quantity_on_hand = quantity_on_hand + 1,
        last_updated = CURRENT_TIMESTAMP;

    GET DIAGNOSTICS v_updated = ROW_COUNT;

    IF v_updated < 30 THEN
        RAISE EXCEPTION 'Fewer than 30 items updated';
    END IF;

    SELECT COUNT(*) INTO v_audit_after
    FROM public.inventory_audit;

    IF v_audit_after - v_audit_before <> v_updated THEN
        RAISE EXCEPTION 'Audit count mismatch';
    END IF;

    RAISE NOTICE 'PASS: % inventory rows updated',
        v_updated;

    RAISE NOTICE 'PASS: Automatic audit verified';
END;
$$;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM public.products
        WHERE product_id = -1
    ) THEN
        RAISE EXCEPTION 'Invalid test ID is already used';
    END IF;

    BEGIN
        INSERT INTO public.inventory_transactions
        (product_id, transaction_type, quantity, note)
        VALUES (-1, 'IN', 1, 'Invalid foreign key test');

        RAISE EXCEPTION 'Foreign key test failed';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE
                'PASS: Invalid transaction reference rejected';
    END;

    BEGIN
        INSERT INTO public.inventory
        (product_id, quantity_on_hand, reorder_level)
        VALUES (-1, 10, 5);

        RAISE EXCEPTION 'Inventory foreign key test failed';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE
                'PASS: Invalid inventory reference rejected';
    END;
END;
$$;

ROLLBACK;

\echo === FINAL VERIFICATION ===

SELECT COUNT(*) AS total_products
FROM public.products;

SELECT COUNT(*) AS total_inventory
FROM public.inventory;

SELECT COUNT(*) AS total_audit_records
FROM public.inventory_audit;

\echo PACKAGE INTEGRITY TESTS PASSED
