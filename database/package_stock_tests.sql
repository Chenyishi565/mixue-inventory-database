\set ON_ERROR_STOP on
SET search_path TO public;

BEGIN;

DO $$
DECLARE
    v_id BIGINT;
    v_initial INTEGER;
    v_transactions BIGINT;
    v_audits BIGINT;
BEGIN
    SELECT p.product_id, i.quantity_on_hand
    INTO STRICT v_id, v_initial
    FROM public.products p
    JOIN public.inventory i
        ON p.product_id = i.product_id
    WHERE p.product_code = 'MX-PKG-005';

    SELECT count(*) INTO v_transactions
    FROM public.inventory_transactions
    WHERE product_id = v_id;

    SELECT count(*) INTO v_audits
    FROM public.inventory_audit
    WHERE product_id = v_id;

    -- IN: receipt
    CALL public.record_receipt(v_id, 10);

    IF (SELECT quantity_on_hand
        FROM public.inventory
        WHERE product_id = v_id)
        IS DISTINCT FROM (v_initial + 10)
    THEN
        RAISE EXCEPTION 'Receipt test failed';
    END IF;

    -- OUT: sale
    CALL public.record_sale(v_id, 3);

    IF (SELECT quantity_on_hand
        FROM public.inventory
        WHERE product_id = v_id)
        IS DISTINCT FROM (v_initial + 7)
    THEN
        RAISE EXCEPTION 'Sale test failed';
    END IF;

    -- ADJUST: stocktaking
    CALL public.adjust_stock(
        v_id,
        v_initial + 2,
        'Synthetic stocktaking test'
    );

    IF (SELECT quantity_on_hand
        FROM public.inventory
        WHERE product_id = v_id)
        IS DISTINCT FROM (v_initial + 2)
    THEN
        RAISE EXCEPTION 'Adjustment test failed';
    END IF;

    -- Verify transaction and audit counts
    IF (SELECT count(*)
        FROM public.inventory_transactions
        WHERE product_id = v_id)
        <> v_transactions + 3
    THEN
        RAISE EXCEPTION 'Transaction count mismatch';
    END IF;

    IF (SELECT count(*)
        FROM public.inventory_audit
        WHERE product_id = v_id)
        <> v_audits + 3
    THEN
        RAISE EXCEPTION 'Audit count mismatch';
    END IF;

    -- Verify invalid receipt is rejected
    BEGIN
        CALL public.record_receipt(v_id, -5);
        RAISE EXCEPTION 'Negative receipt was accepted';
    EXCEPTION
        WHEN invalid_parameter_value THEN
            NULL;
    END;

    -- Verify invalid adjustment is rejected
    BEGIN
        CALL public.adjust_stock(
            v_id, -1, 'Invalid test'
        );
        RAISE EXCEPTION 'Negative stock was accepted';
    EXCEPTION
        WHEN invalid_parameter_value THEN
            NULL;
    END;

    -- Verify insufficient stock is rejected
    BEGIN
        CALL public.record_sale(
            v_id, v_initial + 1000
        );
        RAISE EXCEPTION 'Unexpected sale success'
            USING ERRCODE = 'XX000';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM NOT LIKE 'Insufficient stock%' THEN
                RAISE;
            END IF;
    END;

    IF (SELECT quantity_on_hand
        FROM public.inventory
        WHERE product_id = v_id)
        IS DISTINCT FROM (v_initial + 2)
    THEN
        RAISE EXCEPTION 'Rejected operation changed stock';
    END IF;
END;
$$;

\echo PASS: Stock receipt
\echo PASS: Product sale
\echo PASS: Stock adjustment
\echo PASS: Three transaction records
\echo PASS: Three automatic audit records
\echo PASS: Negative receipt rejected
\echo PASS: Negative stock rejected
\echo PASS: Insufficient stock rejected
\echo PASS: Stock unchanged after rejected operations

SELECT transaction_id,
       transaction_type,
       quantity,
       note,
       recorded_by,
       transaction_time
FROM public.inventory_transactions
WHERE product_id = (
    SELECT product_id
    FROM public.products
    WHERE product_code = 'MX-PKG-005'
)
ORDER BY transaction_id DESC
LIMIT 3;

SELECT product_id,
       old_quantity,
       new_quantity,
       changed_by,
       changed_at
FROM public.inventory_audit
WHERE product_id = (
    SELECT product_id
    FROM public.products
    WHERE product_code = 'MX-PKG-005'
)
ORDER BY audit_id DESC
LIMIT 3;

ROLLBACK;

\echo ALL STOCK LOGIC TESTS PASSED
