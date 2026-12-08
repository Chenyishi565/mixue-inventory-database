SELECT 'products', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY product_id)::text,'[]'))
FROM public.products t

UNION ALL

SELECT 'inventory', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY inventory_id)::text,'[]'))
FROM public.inventory t

UNION ALL

SELECT 'app_users', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY app_user_id)::text,'[]'))
FROM public.app_users t

UNION ALL

SELECT 'inventory_transactions', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY transaction_id)::text,'[]'))
FROM public.inventory_transactions t

UNION ALL

SELECT 'inventory_audit', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY audit_id)::text,'[]'))
FROM public.inventory_audit t

UNION ALL

SELECT 'low_stock_items', count(*),
    md5(coalesce(jsonb_agg(to_jsonb(t) ORDER BY product_code)::text,'[]'))
FROM public.low_stock_items t

ORDER BY 1;
