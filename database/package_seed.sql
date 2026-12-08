\set ON_ERROR_STOP on

BEGIN;

INSERT INTO public.products
(product_code, product_name, category, unit_price)
VALUES
('MX-PKG-005','Original Milk Tea','Beverage',25),
('MX-PKG-006','Brown Sugar Milk Tea','Beverage',35),
('MX-PKG-007','Strawberry Milk Tea','Beverage',30),
('MX-PKG-008','Mango Milk Tea','Beverage',30),
('MX-PKG-009','Matcha Milk Tea','Beverage',35),
('MX-PKG-010','Coconut Milk Tea','Beverage',30),
('MX-PKG-011','Peach Fruit Tea','Beverage',30),
('MX-PKG-012','Passion Fruit Tea','Beverage',30),
('MX-PKG-013','Orange Fruit Tea','Beverage',25),
('MX-PKG-014','Honey Lemon Tea','Beverage',25),
('MX-PKG-015','Jasmine Green Tea','Beverage',20),
('MX-PKG-016','Black Tea','Beverage',20),
('MX-PKG-017','Iced Coffee','Beverage',30),
('MX-PKG-018','Chocolate Drink','Beverage',30),
('MX-PKG-019','Strawberry Sundae','Dessert',35),
('MX-PKG-020','Chocolate Sundae','Dessert',35),
('MX-PKG-021','Mango Sundae','Dessert',35),
('MX-PKG-022','Vanilla Sundae','Dessert',30),
('MX-PKG-023','Chocolate Ice Cream','Dessert',20),
('MX-PKG-024','Strawberry Ice Cream','Dessert',20),
('MX-PKG-025','Tapioca Pearls','Topping',5),
('MX-PKG-026','Coconut Jelly','Topping',5),
('MX-PKG-027','Grass Jelly','Topping',5),
('MX-PKG-028','Pudding','Topping',10),
('MX-PKG-029','Red Bean Topping','Topping',10),
('MX-PKG-030','Fruit Jelly','Topping',5)
ON CONFLICT (product_code) DO NOTHING;

INSERT INTO public.inventory
(product_id, quantity_on_hand, reorder_level)
SELECT
    product_id,
    CASE
        WHEN product_code IN
        ('MX-PKG-010','MX-PKG-020','MX-PKG-030')
        THEN 3
        ELSE 20
    END,
    5
FROM public.products
WHERE product_code LIKE 'MX-PKG-%'
ON CONFLICT (product_id) DO NOTHING;

DO $$
BEGIN
    IF (
        SELECT COUNT(*)
        FROM public.products p
        JOIN public.inventory i
        ON p.product_id = i.product_id
    ) < 30 THEN
        RAISE EXCEPTION '30-item requirement not met';
    END IF;

    RAISE NOTICE 'PASS: At least 30 inventory items';
END;
$$;

COMMIT;

\echo === PRODUCT INVENTORY ===

SELECT p.product_code,
       p.product_name,
       p.category,
       p.unit_price,
       i.quantity_on_hand,
       i.reorder_level
FROM public.products p
JOIN public.inventory i
ON p.product_id = i.product_id
ORDER BY p.product_code;

\echo === FINAL ROW COUNTS ===

SELECT 'products' AS table_name, COUNT(*) AS row_count
FROM public.products
UNION ALL
SELECT 'inventory', COUNT(*) FROM public.inventory
UNION ALL
SELECT 'inventory_transactions', COUNT(*)
FROM public.inventory_transactions
UNION ALL
SELECT 'inventory_audit', COUNT(*)
FROM public.inventory_audit
UNION ALL
SELECT 'app_users', COUNT(*) FROM public.app_users
UNION ALL
SELECT 'low_stock_items', COUNT(*)
FROM public.low_stock_items;

\echo PACKAGE SEED COMPLETED
