\set ON_ERROR_STOP on

BEGIN;

CREATE OR REPLACE PROCEDURE public.record_receipt(
    IN p_product_id BIGINT,
    IN p_quantity INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION 'Receipt quantity must be positive'
            USING ERRCODE = '22023';
    END IF;

    SELECT i.quantity_on_hand
    INTO v_stock
    FROM public.inventory i
    JOIN public.products p
        ON p.product_id = i.product_id
    WHERE i.product_id = p_product_id
      AND p.is_active = TRUE
    FOR UPDATE OF i;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Active inventory not found';
    END IF;

    UPDATE public.inventory
    SET quantity_on_hand = v_stock + p_quantity,
        last_updated = CURRENT_TIMESTAMP
    WHERE product_id = p_product_id;

    INSERT INTO public.inventory_transactions
    (product_id, transaction_type, quantity, note)
    VALUES
    (p_product_id, 'IN', p_quantity, 'Stock receipt');
END;
$$;


CREATE OR REPLACE PROCEDURE public.adjust_stock(
    IN p_product_id BIGINT,
    IN p_new_quantity INTEGER,
    IN p_reason TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_old_quantity INTEGER;
BEGIN
    IF p_new_quantity IS NULL OR p_new_quantity < 0 THEN
        RAISE EXCEPTION 'Stock cannot be negative'
            USING ERRCODE = '22023';
    END IF;

    IF p_reason IS NULL
       OR btrim(p_reason) = ''
       OR length(p_reason) > 150 THEN
        RAISE EXCEPTION 'Adjustment reason must contain 1-150 characters'
            USING ERRCODE = '22023';
    END IF;

    SELECT i.quantity_on_hand
    INTO v_old_quantity
    FROM public.inventory i
    JOIN public.products p
        ON p.product_id = i.product_id
    WHERE i.product_id = p_product_id
      AND p.is_active = TRUE
    FOR UPDATE OF i;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Active inventory not found';
    END IF;

    IF v_old_quantity = p_new_quantity THEN
        RAISE EXCEPTION 'No stock adjustment required'
            USING ERRCODE = '22023';
    END IF;

    UPDATE public.inventory
    SET quantity_on_hand = p_new_quantity,
        last_updated = CURRENT_TIMESTAMP
    WHERE product_id = p_product_id;

    INSERT INTO public.inventory_transactions
    (product_id, transaction_type, quantity, note)
    VALUES (
        p_product_id,
        'ADJUST',
        abs(p_new_quantity - v_old_quantity),
        format(
            'Adjustment %s -> %s: %s',
            v_old_quantity,
            p_new_quantity,
            p_reason
        )
    );
END;
$$;

REVOKE EXECUTE ON PROCEDURE
    public.record_receipt(BIGINT, INTEGER)
FROM PUBLIC;

REVOKE EXECUTE ON PROCEDURE
    public.adjust_stock(BIGINT, INTEGER, TEXT)
FROM PUBLIC;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'mixue_admin'
    ) THEN
        GRANT EXECUTE ON PROCEDURE
            public.record_receipt(BIGINT, INTEGER)
        TO mixue_admin;

        GRANT EXECUTE ON PROCEDURE
            public.adjust_stock(BIGINT, INTEGER, TEXT)
        TO mixue_admin;
    END IF;
END;
$$;

COMMIT;

SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

\echo PACKAGE STOCK PROCEDURES INSTALLED
