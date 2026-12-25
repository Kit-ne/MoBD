-- Страница 1 (товары 1–10)
SELECT
    product_id,
    product_name,
    article,
    product_price
FROM public.products
ORDER BY product_id
LIMIT 10 OFFSET 0;

-- -- Страница 2 (товары 11–20)
-- SELECT
--     product_id,
--     product_name,
--     article,
--     product_price
-- FROM public.products
-- ORDER BY product_id
-- LIMIT 10 OFFSET 10;